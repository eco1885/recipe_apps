require 'net/http'
require 'uri'
require 'json'

namespace :ingredients do
  desc "Pending状態の食材をGeminiで埋める（成功時のみ承認、失敗時はPending維持）"
  task auto_fill: :environment do
    
    # APIキーの確認
    api_key = ENV['GEMINI_API_KEY']
    unless api_key
      puts "【エラー】環境変数 GEMINI_API_KEY が設定されていません。"
      exit
    end

    # 未承認の食材を取得
    pending_ingredients = Ingredient.pending.order(created_at: :desc)
    total = pending_ingredients.count
    
    if total == 0
      puts "未承認(pending)の食材はありません。処理を終了します。"
      exit
    end

    puts "=== 対象: #{total}件 ==="

    # モデルリスト（2.5系 -> 2.0系 -> 1.5系の順）
    models_to_try = [
      'gemini-2.5-flash',
      'gemini-2.0-flash',
      'gemini-1.5-flash'
    ]

    pending_ingredients.each_with_index do |ingredient, index|
      api_success = false # API成功フラグ
      data = nil
      
      puts "[#{index + 1}/#{total}] #{ingredient.name} を問い合わせ中..."

      # --- モデル試行ループ ---
      models_to_try.each do |model_name|
        break if api_success # 成功していたらループを抜ける

        # 429エラー用のリトライループ（最大3回）
        retry_count = 0
        max_retries = 3

        begin
          uri = URI.parse("https://generativelanguage.googleapis.com/v1beta/models/#{model_name}:generateContent?key=#{api_key}")
          
          prompt_text = <<~TEXT
            食材「#{ingredient.name}」の可食部100gあたりの栄養素と、適切なカテゴリをJSON形式で返してください。
            
            JSONフォーマット:
            {
              "calories": 0.0,
              "protein": 0.0,
              "fat": 0.0,
              "carbs": 0.0,
              "category": "野菜" 
            }
            
            ■カテゴリ選択肢:
            1. 野菜, 2. 肉, 3. 魚介, 4. 卵・大豆製品, 5. 乳製品, 6. 果物, 
            7. 穀物, 8. 調味料, 9. スパイス, 10. 海藻・乾物, 11. 加工食品, 12. その他
            
            ※JSONのみ出力、解説不要。数値は必ず半角数字。
          TEXT

          request = Net::HTTP::Post.new(uri)
          request.content_type = "application/json"
          request.body = JSON.dump({
            contents: [{ parts: [{ text: prompt_text }] }],
            generationConfig: { responseMimeType: "application/json" }
          })

          # タイムアウト設定（念のため）
          req_options = { use_ssl: uri.scheme == "https", read_timeout: 30 }

          response = Net::HTTP.start(uri.hostname, uri.port, req_options) do |http|
            http.request(request)
          end

          # --- レスポンス判定 ---
          if response.code == '200'
            json_response = JSON.parse(response.body)
            content_text = json_response.dig('candidates', 0, 'content', 'parts', 0, 'text')
            
            if content_text
              cleaned_text = content_text.gsub(/^```json\s*/, '').gsub(/^```\s*/, '').gsub(/\s*```$/, '')
              data = JSON.parse(cleaned_text) rescue nil
              
              if data && data['calories'] # データが正しく取れているか簡易チェック
                api_success = true
                # puts "  -> [API成功] モデル: #{model_name}"
              end
            end

          elsif response.code == '429'
            # 429エラー時は例外を投げてrescueで拾う
            raise "RateLimitHit"
          
          elsif response.code == '404'
            # モデルがない場合は次のモデルへ（リトライしない）
            # puts "  -> [スキップ] モデル #{model_name} 未対応"
          else
            puts "  -> [APIエラー] #{response.code}"
          end

        rescue RuntimeError => e
          if e.message == "RateLimitHit"
            if retry_count < max_retries
              puts "  -> [429エラー] レート制限です。60秒待機して再試行します...(#{retry_count + 1}/#{max_retries})"
              sleep 60 # ★60秒待機
              retry_count += 1
              retry # beginからやり直し
            else
              puts "  -> [失敗] リトライ回数を超えました。"
            end
          else
            puts "  -> [エラー] #{e.message}"
          end
        rescue => e
          puts "  -> [通信エラー] #{e.message}"
        end
      end

      # --- 結果による分岐 ---
      
      if api_success && data
        # 【成功ルート】栄養素を登録し、Activeにする
        ingredient.update!(
          calories_per_100g: data['calories'] || 0,
          protein_per_100g: data['protein'] || 0,
          fat_per_100g: data['fat'] || 0,
          carbs_per_100g: data['carbs'] || 0,
          category: data['category'] || 'その他', 
          status: :active  # ★ここで承認済みにする
        )
        puts "  -> [完了] #{ingredient.name}: #{data['category']} (Status: Active)"
      
      else
        # 【失敗ルート】カテゴリだけ推測し、Pendingのままにする
        puts "  -> [推測] API失敗のためカテゴリのみ推測します（未承認のまま）。"
        guessed_data = guess_category_expanded(ingredient.name)
        
        ingredient.update!(
          calories_per_100g: 0, # 栄養素は0
          protein_per_100g: 0,
          fat_per_100g: 0,
          carbs_per_100g: 0,
          category: guessed_data[:category],
          status: :pending # ★Pendingを維持！
        )
        puts "  -> [仮保存] #{ingredient.name}: #{guessed_data[:category]} (Status: Pending)"
      end

      # 通常のレート制限対策（API負荷軽減）
      # 429が頻発しているので長めに取る
      sleep 10 
    end
    
    puts "=== 処理完了 ==="
  end

  # カテゴリ推測ロジック
  def guess_category_expanded(name)
    name = name.to_s
    cat = "その他"
    
    if name.match?(/(ハム|ベーコン|ソーセージ|ウインナー|ちくわ|かまぼこ|ナゲット|ミートボール|缶|インスタント|レトルト|ラーメン|カップ|餃子|シュウマイ|ハンバーグ|カレー|シチュー)/)
      cat = "加工食品"
    elsif name.match?(/(卵|たまご|豆腐|納豆|厚揚げ|油揚げ|豆乳|おから|ゆば|大豆)/)
      cat = "卵・大豆製品"
    elsif name.match?(/(わかめ|海苔|のり|昆布|ひじき|寒天|かつお節|煮干し|干し)/)
      cat = "海藻・乾物"
    elsif name.match?(/(肉|豚|牛|鶏|ミンチ|レバー|砂肝|ラム|マトン|ホルモン)/)
      cat = "肉"
    elsif name.match?(/(魚|鮭|鮪|鯖|エビ|イカ|タコ|貝|アジ|ブリ|サーモン|カニ|あさり|しじみ)/)
      cat = "魚介"
    elsif name.match?(/(野菜|菜|キャベツ|レタス|玉ねぎ|人参|芋|きのこ|トマト|きゅうり|ナス|大根|ねぎ|ピーマン|ブロッコリー|もやし|かぼちゃ|ごぼう|にんにく|生姜|アボカド|アスパラ)/)
      cat = "野菜"
    elsif name.match?(/(乳|チーズ|バター|ヨーグルト|牛乳|クリーム)/)
      cat = "乳製品"
    elsif name.match?(/(米|パン|麺|粉|うどん|スパゲッティ|パスタ|餅|マカロニ|オートミール)/)
      cat = "穀物"
    elsif name.match?(/(醤油|味噌|塩|砂糖|みりん|酢|マヨネーズ|ケチャップ|ソース|だし|油|コンソメ|つゆ|ドレッシング|ポン酢)/)
      cat = "調味料"
    elsif name.match?(/(こしょう|スパイス|唐辛子|バジル|カレー|ハーブ|わさび|しょうが)/)
      cat = "スパイス"
    elsif name.match?(/(果物|りんご|バナナ|いちご|オレンジ|レモン|グレープフルーツ|キウイ|ぶどう|桃|梨)/)
      cat = "果物"
    end
    
    { category: cat }
  end
end