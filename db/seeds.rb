# db/seeds.rb

require 'roo'
require 'json'
require 'active_support/core_ext/object/blank'

# ==================================================
# 1. 設定・マッピング定義
# ==================================================

INGREDIENT_MAPPINGS = {
  # --- 穀類 ---
  '白米' => { file_pattern: '1穀類', search_word: 'こめ　［水稲穀粒］　精白米　うるち米', aliases: ['米', 'ご飯', 'ライス'], category: '穀物' },
  '玄米' => { file_pattern: '1穀類', search_word: 'こめ　［水稲穀粒］　玄米', aliases: ['げんまい'], category: '穀物' },
  '食パン' => { file_pattern: '1穀類', search_word: 'パン　食パン', aliases: ['パン', 'トースト'], category: '穀物' },
  'うどん' => { file_pattern: '1穀類', search_word: 'うどん　ゆで', aliases: ['饂飩'], category: '穀物' },
  'スパゲッティ' => { file_pattern: '1穀類', search_word: 'スパゲッティ　乾', aliases: ['パスタ', 'スパゲティ'], category: '穀物' },
  '中華麺' => { file_pattern: '1穀類', search_word: '中華めん　ゆで', aliases: ['ラーメン', '焼きそば麺'], category: '穀物' },

  # --- いも類 ---
  'じゃがいも' => { file_pattern: '2いも', search_word: 'じゃがいも　塊茎　皮つき　生', aliases: ['ジャガイモ', 'ポテト'], category: '野菜' },
  'さつまいも' => { file_pattern: '2いも', search_word: 'さつまいも　塊根　皮つき　生', aliases: ['サツマイモ'], category: '野菜' },
  '里芋' => { file_pattern: '2いも', search_word: 'さといも　球茎　生', aliases: ['サトイモ'], category: '野菜' },

  # --- 豆類 ---
  '木綿豆腐' => { file_pattern: '4豆類', search_word: '木綿豆腐', aliases: ['豆腐', 'とうふ'], category: 'その他' },
  '絹ごし豆腐' => { file_pattern: '4豆類', search_word: '絹ごし豆腐', aliases: ['絹豆腐'], category: 'その他' },
  '納豆' => { file_pattern: '4豆類', search_word: '糸引き納豆', aliases: ['なっとう'], category: 'その他' },
  '油揚げ' => { file_pattern: '4豆類', search_word: '油揚げ　生', aliases: ['あぶらあげ'], category: 'その他' },
  '豆乳' => { file_pattern: '4豆類', search_word: '豆乳　調製豆乳', aliases: [], category: '乳製品' },

  # --- 野菜類 ---
  'にんじん' => { file_pattern: '6野菜', search_word: 'にんじん　根　皮つき　生', aliases: ['人参', 'ニンジン'], category: '野菜' },
  'たまねぎ' => { file_pattern: '6野菜', search_word: 'たまねぎ　りん茎　生', aliases: ['玉ねぎ', 'タマネギ'], category: '野菜' },
  'キャベツ' => { file_pattern: '6野菜', search_word: 'キャベツ　結球葉　生', aliases: ['きゃべつ'], category: '野菜' },
  'レタス' => { file_pattern: '6野菜', search_word: 'レタス　土耕栽培　結球葉　生', aliases: ['サラダ菜'], category: '野菜' },
  'ほうれん草' => { file_pattern: '6野菜', search_word: 'ほうれんそう　葉　通年平均　生', aliases: ['ホウレンソウ'], category: '野菜' },
  'きゅうり' => { file_pattern: '6野菜', search_word: 'きゅうり　果実　生', aliases: ['胡瓜'], category: '野菜' },
  'トマト' => { file_pattern: '6野菜', search_word: '赤色トマト　果実　生', aliases: ['とまと'], category: '野菜' },
  'ピーマン' => { file_pattern: '6野菜', search_word: '青ピーマン　果実　生', aliases: [], category: '野菜' },
  'ブロッコリー' => { file_pattern: '6野菜', search_word: 'ブロッコリー　花序　生', aliases: [], category: '野菜' },
  '大根' => { file_pattern: '6野菜', search_word: 'だいこん　根　皮つき　生', aliases: ['ダイコン'], category: '野菜' },
  '長ねぎ' => { file_pattern: '6野菜', search_word: 'ねぎ　根深ねぎ　葉　軟白　生', aliases: ['ネギ', 'ねぎ', '白ネギ'], category: '野菜' },
  'もやし' => { file_pattern: '6野菜', search_word: 'りょくとうもやし　生', aliases: ['モヤシ'], category: '野菜' },
  'なす' => { file_pattern: '6野菜', search_word: 'なす　果実　生', aliases: ['ナス'], category: '野菜' },
  '白菜' => { file_pattern: '6野菜', search_word: 'はくさい　結球葉　生', aliases: ['ハクサイ'], category: '野菜' },
  'かぼちゃ' => { file_pattern: '6野菜', search_word: '西洋かぼちゃ　果実　生', aliases: ['カボチャ', '南瓜'], category: '野菜' },
  'ごぼう' => { file_pattern: '6野菜', search_word: 'ごぼう　根　生', aliases: ['ゴボウ'], category: '野菜' },
  'しょうが' => { file_pattern: '6野菜', search_word: 'しょうが　根茎　皮なし　生', aliases: ['生姜'], category: '野菜' },
  'にんにく' => { file_pattern: '6野菜', search_word: 'にんにく　ガーリックパウダー　食塩無添加', aliases: ['ニンニク'], category: 'スパイス' },

  # --- きのこ類 ---
  'しいたけ' => { file_pattern: '8きのこ', search_word: '生しいたけ　菌床栽培　生', aliases: ['椎茸'], category: '野菜' },
  'えのき' => { file_pattern: '8きのこ', search_word: 'えのきたけ　生', aliases: ['エノキ'], category: '野菜' },
  'しめじ' => { file_pattern: '8きのこ', search_word: 'ぶなしめじ　生', aliases: ['シメジ'], category: '野菜' },
  'まいたけ' => { file_pattern: '8きのこ', search_word: 'まいたけ　生', aliases: ['舞茸'], category: '野菜' },

  # --- 魚介類 ---
  '鮭' => { file_pattern: '10魚介', search_word: 'しろさけ　生', aliases: ['サーモン', 'サケ', 'しゃけ'], category: '魚介' },
  'まぐろ' => { file_pattern: '10魚介', search_word: 'きはだ　生', aliases: ['マグロ', '鮪'], category: '魚介' },
  'さば' => { file_pattern: '10魚介', search_word: 'まさば　生', aliases: ['サバ', '鯖'], category: '魚介' },
  'ぶり' => { file_pattern: '10魚介', search_word: 'ぶり　成魚　生', aliases: ['ブリ', '鰤'], category: '魚介' },
  'えび' => { file_pattern: '10魚介', search_word: 'ブラックタイガー　養殖　生', aliases: ['エビ', '海老'], category: '魚介' },
  'いか' => { file_pattern: '10魚介', search_word: 'するめいか　生', aliases: ['イカ', '烏賊'], category: '魚介' },

  # --- 肉類 ---
  '豚肉（バラ）' => { file_pattern: '11肉類', search_word: 'ぶた　［大型種肉］　ばら　脂身つき　生', aliases: ['豚バラ', '豚ばら肉'], category: '肉' },
  '豚肉（ロース）' => { file_pattern: '11肉類', search_word: 'ぶた　［大型種肉］　ロース　脂身つき　生', aliases: ['豚ロース'], category: '肉' },
  '豚肉（もも）' => { file_pattern: '11肉類', search_word: 'ぶた　［大型種肉］　もも　皮下脂肪なし　生', aliases: ['豚もも', '豚こま', '豚肉'], category: '肉' },
  '豚ひき肉' => { file_pattern: '11肉類', search_word: 'ぶた　［ひき肉］　生', aliases: ['豚ミンチ'], category: '肉' },

  '牛肉（バラ）' => { file_pattern: '11肉類', search_word: 'うし　［和牛肉］　ばら　脂身つき　生', aliases: ['牛バラ', 'カルビ'], category: '肉' },
  '牛肉（もも）' => { file_pattern: '11肉類', search_word: 'うし　［和牛肉］　もも　皮下脂肪なし　生', aliases: ['牛もも', '牛肉', 'ビーフ'], category: '肉' },
  '牛ひき肉' => { file_pattern: '11肉類', search_word: 'うし　［ひき肉］　生', aliases: ['牛ミンチ', '合い挽き肉'], category: '肉' },

  '鶏肉（もも）' => { file_pattern: '11肉類', search_word: 'にわとり　［若どり・主品目］　もも　皮つき　生', aliases: ['鶏もも', '鶏肉', 'チキン'], category: '肉' },
  '鶏肉（むね）' => { file_pattern: '11肉類', search_word: 'にわとり　［若どり・主品目］　むね　皮なし　生', aliases: ['鶏むね'], category: '肉' },
  'ささみ' => { file_pattern: '11肉類', search_word: 'にわとり　［若どり・副品目］　ささみ　生', aliases: [], category: '肉' },
  '鶏ひき肉' => { file_pattern: '11肉類', search_word: 'にわとり　［二次品目］　ひき肉　生', aliases: ['鶏ミンチ'], category: '肉' },

  'ハム' => { file_pattern: '11肉類', search_word: 'ロースハム', aliases: [], category: '肉' },
  'ソーセージ' => { file_pattern: '11肉類', search_word: 'ウインナーソーセージ', aliases: ['ウインナー'], category: '肉' },
  'ベーコン' => { file_pattern: '11肉類', search_word: 'ぶた　［ベーコン類］　ばらベーコン', aliases: [], category: '肉' },

  # --- 卵類 ---
  '卵' => { file_pattern: '12卵類', search_word: '鶏卵　全卵　生', aliases: ['たまご', '玉子', 'egg', 'ゆで卵', '生卵'], category: '卵' },

  # --- 乳類 ---
  '牛乳' => { file_pattern: '13乳類', search_word: '普通牛乳', aliases: ['ミルク'], category: '乳製品' },
  'ヨーグルト' => { file_pattern: '13乳類', search_word: 'ヨーグルト　全脂無糖', aliases: [], category: '乳製品' },
  'チーズ' => { file_pattern: '13乳類', search_word: 'プロセスチーズ', aliases: ['とろけるチーズ'], category: '乳製品' },
  'バター' => { file_pattern: '13乳類', search_word: '有塩バター', aliases: [], category: '乳製品' },

  # --- 調味料 ---
  '醤油' => { file_pattern: '17調味料', search_word: 'こいくちしょうゆ', aliases: ['しょうゆ', '正油'], category: '調味料' },
  '味噌' => { file_pattern: '17調味料', search_word: '米みそ　淡色辛みそ', aliases: ['みそ'], category: '調味料' },
  'マヨネーズ' => { file_pattern: '17調味料', search_word: 'マヨネーズ　全卵型', aliases: [], category: '調味料' },
  'ケチャップ' => { file_pattern: '17調味料', search_word: 'トマトケチャップ', aliases: [], category: '調味料' },
  '砂糖' => { file_pattern: '3砂糖', search_word: '車糖　上白糖', aliases: ['さとう', 'シュガー'], category: '調味料' },
  '塩' => { file_pattern: '17調味料', search_word: '食塩', aliases: ['しお'], category: '調味料' },
  'こしょう' => { file_pattern: '17調味料', search_word: 'こしょう　黒　粉', aliases: ['コショウ', '胡椒'], category: 'スパイス' },
  'サラダ油' => { file_pattern: '14油脂', search_word: 'なたね油', aliases: ['油', 'オイル'], category: '調味料' },
  'ごま油' => { file_pattern: '14油脂', search_word: 'ごま油', aliases: [], category: '調味料' },
  'オリーブオイル' => { file_pattern: '14油脂', search_word: 'オリーブ油', aliases: ['オリーブ油'], category: '調味料' },
}

# ==================================================
# 2. DBクリーニング
# ==================================================
puts "Cleaning database..."
IngredientAlias.destroy_all
RecipeIngredient.destroy_all
FridgeIngredient.destroy_all
ShoppingListItem.destroy_all
ExcludedIngredient.destroy_all
Ingredient.destroy_all
Recipe.destroy_all 
User.destroy_all 

# ==================================================
# 3. MEXTデータのインポート (Excel/CSV)
# ==================================================
puts "Importing ingredients from MEXT Excel/CSV files..."

excel_dir = Rails.root.join('db', 'csv')
excel_files = Dir.glob("#{excel_dir}/*.{xlsx,csv}")

if excel_files.empty?
  puts "Error: No .xlsx or .csv files found in #{excel_dir}."
  exit
end

@excel_cache = {}

def get_excel(path)
  return @excel_cache[path] if @excel_cache[path]
  puts "Opening data file: #{File.basename(path)}..."
  extension = File.extname(path).downcase
  data_sheet = if extension == '.xlsx'
                 Roo::Excelx.new(path)
               elsif extension == '.csv'
                 Roo::CSV.new(path, csv_options: { encoding: 'Shift_JIS:UTF-8' })
               else
                 raise "Unsupported file type: #{extension}"
               end
  @excel_cache[path] = data_sheet
  data_sheet
end

TO_F_SAFE = ->(val) { 
  return 0.0 unless val.present?
  val.to_s.gsub(/[()\[\]\*\-\s]/, '').strip.to_f
}

INGREDIENT_MAPPINGS.each do |common_name, config|
  target_file_path = excel_files.find { |f| File.basename(f).include?(config[:file_pattern]) }
  
  if target_file_path.nil?
    target_file_path = excel_files.first
    puts "Note: Falling back to #{File.basename(target_file_path)} for #{common_name}"
  end

  begin
    data_sheet = get_excel(target_file_path)
    header_row_index = nil
    (1..50).each do |i| 
      row = data_sheet.row(i)
      if row.compact.any? { |cell| cell.to_s.include?('食　品　名') }
        header_row_index = i
        break
      end
    end

    unless header_row_index
      puts "Warning: Header row '食　品　名' not found in #{File.basename(target_file_path)}"
      next
    end

    headers = data_sheet.row(header_row_index)
    name_col_idx = headers.index { |h| h.to_s.include?('食　品　名') }
    
    unless name_col_idx
       puts "Warning: '食　品　名' column not found."
       next
    end

    found_row = nil
    ((header_row_index + 1)..data_sheet.last_row).each do |i|
      row_name = data_sheet.cell(i, name_col_idx + 1).to_s 
      if row_name.include?(config[:search_word])
        base = name_col_idx + 1
        calories = data_sheet.cell(i, base + 3)
        protein = data_sheet.cell(i, base + 6)
        fat = data_sheet.cell(i, base + 9)
        carbs = data_sheet.cell(i, base + 17)
        found_row = { calories: calories, protein: protein, fat: fat, carbs: carbs }
        break
      end
    end

    if found_row
      ingredient = Ingredient.create!(
        name: common_name,
        calories_per_100g: TO_F_SAFE.call(found_row[:calories]),
        protein_per_100g: TO_F_SAFE.call(found_row[:protein]),
        fat_per_100g: TO_F_SAFE.call(found_row[:fat]),
        carbs_per_100g: TO_F_SAFE.call(found_row[:carbs]),
        unit_g: 100.0,
        status: :active,
        category: config[:category]
      )
      puts "Created MEXT Ingredient: #{common_name} (#{ingredient.category}, Cal: #{ingredient.calories_per_100g})"
      config[:aliases].each do |alias_name|
        IngredientAlias.create!(name: alias_name, ingredient: ingredient)
      end
    else
      puts "Warning: Nutrient data not found for #{common_name} (Search: '#{config[:search_word]}'). Creating zero."
      ingredient = Ingredient.create!(
        name: common_name, 
        unit_g: 100.0, 
        status: :active, 
        category: config[:category],
        calories_per_100g: 0, 
        protein_per_100g: 0, 
        fat_per_100g: 0, 
        carbs_per_100g: 0
      )
      config[:aliases].each do |alias_name|
        IngredientAlias.create!(name: alias_name, ingredient: ingredient)
      end
    end

  rescue => e
    puts "Error processing #{common_name}: #{e.message}"
  end
end

# ==================================================
# 4. JSONレシピデータのインポート (一括登録)
# ==================================================
puts "\nImporting recipes from JSON..."

# テストユーザー (管理者) の作成
admin_user = User.find_or_create_by!(email: 'admin@example.com') do |user|
  user.password = 'password'
  user.password_confirmation = 'password'
  user.nickname = '管理者ユーザー' 
  user.admin = true 
end

# 簡易的なカテゴリ推測ロジック
def guess_category(name)
  name = name.to_s
  return "肉" if name.match?(/(肉|豚|牛|鶏|ハム|ベーコン|ソーセージ|ミンチ)/)
  return "魚介" if name.match?(/(魚|鮭|鮪|鯖|海老|イカ|タコ|貝|アジ|ブリ|サーモン)/)
  return "野菜" if name.match?(/(菜|キャベツ|レタス|ほうれん草|トマト|きゅうり|ナス|大根|ねぎ|玉ねぎ|にんじん|ピーマン|ブロッコリー|もやし|芋|じゃがいも|かぼちゃ|ごぼう|にんにく|生姜|きのこ|しいたけ)/)
  return "卵" if name.match?(/(卵|たまご)/)
  return "乳製品" if name.match?(/(乳|チーズ|バター|ヨーグルト|クリーム)/)
  return "調味料" if name.match?(/(醤油|味噌|塩|砂糖|みりん|酢|マヨネーズ|ケチャップ|ソース|だし|油|コンソメ|つゆ)/)
  return "穀物" if name.match?(/(米|パン|麺|パスタ|粉|うどん|スパゲッティ)/)
  return "その他"
end

# ==================================================
# ヘルパーメソッド: 食材名の強力なクリーニング
# ==================================================
def normalize_name_seed(name)
  return "" if name.blank?
  
  # 1. 基本的な文字変換（全角→半角、スペース統一）
  clean_name = name.tr('０-９ａ-ｚＡ-Ｚ　', '0-9a-zA-Z ')
  
  # 2. 末尾の数値・単位を削除 (例: "100g", "1/2個")
  clean_name = clean_name.gsub(/(\s)*[0-9.\/]+[a-zA-Zぁ-んァ-ン一-龥]*$/, '')

  # 3. 括弧とその中身を削除 (例: "パセリ(乾燥)" -> "パセリ", "牛乳（または豆乳）" -> "牛乳")
  # ネストされていない括弧に対応
  clean_name = clean_name.gsub(/\(.*?\)|（.*?）/, '')

  # 4. 中黒「・」やスラッシュ「/」がある場合、それ以降を削除 (例: "醤油・みりん" -> "醤油")
  clean_name = clean_name.split(/・|\//).first

  # 5. 一般的な修飾語・加工用語の削除
  # 必要に応じてリストを追加してください
  modifiers = [
    'すりおろし', 'おろし', '刻み', 'きざみ', 'スライス', 'カット', '角切り', '薄切り', '千切り', 'みじん切り',
    '焼き', '茹で', 'ゆで', '蒸し', '乾燥', 'ドライ', '生', '新', '完熟', '冷凍', '市販の', 'お好みの'
  ]
  modifiers.each do |mod|
    clean_name = clean_name.gsub(mod, '')
  end

  # 6. "チューブ" などの容器名を削除
  clean_name = clean_name.gsub(/チューブ|缶|瓶/, '')

  # 7. 前後の空白削除
  clean_name.strip
end

# ==================================================
# 登録ヘルパー: 食材IDの特定 (ロジック強化版)
# ==================================================
def find_or_create_ingredient(name)
  # 1. まず元の名前（数値除去のみ）で検索
  # (モデル側のnormalize_nameが走るため、最低限のクリーニングでのヒットを狙う)
  simple_clean_name = name.tr('０-９ａ-ｚＡ-Ｚ　', '0-9a-zA-Z ').gsub(/(\s)*[0-9.\/]+[a-zA-Zぁ-んァ-ン一-龥]*$/, '').strip
  ingredient = Ingredient.find_by(name: simple_clean_name)
  return ingredient if ingredient

  # 2. Alias検索 (元の名前で)
  alia = IngredientAlias.find_by(name: simple_clean_name)
  return alia.ingredient if alia

  # --- ここから強力なマッチング ---

  # 3. 強力にクリーニングした名前で再検索
  # 例: "すりおろしにんにく" -> "にんにく" でヒットさせる
  deep_clean_name = normalize_name_seed(name)
  
  # クリーニング結果が空になってしまった場合はスキップ
  return nil if deep_clean_name.blank?

  # クリーニング後の名前で既存検索
  ingredient = Ingredient.find_by(name: deep_clean_name)
  return ingredient if ingredient

  # クリーニング後の名前でAlias検索
  alia = IngredientAlias.find_by(name: deep_clean_name)
  return alia.ingredient if alia

  # 4. 部分一致検索 (リスク回避のため、文字数が2文字以上の場合のみ)
  # 例: "豚バラ薄切り肉" -> "豚肉" (Aliasに '豚バラ' があればヒット)
  if deep_clean_name.length >= 2
    # Aliasの中から部分一致するものを探す (逆引き)
    # 注意: ここは重くなる可能性があるため、主要なものに絞るか、必要に応じて有効化
    matched_alias = IngredientAlias.where("? LIKE '%' || name || '%'", deep_clean_name).first
    return matched_alias.ingredient if matched_alias
  end

  # 5. それでも見つからなければ、クリーニングした名前で新規作成 (Pending)
  # カテゴリを推測して入れる
  guessed_cat = guess_category(deep_clean_name)
  
  begin
    Ingredient.find_or_create_by!(name: deep_clean_name) do |ing|
      ing.status = :pending
      ing.calories_per_100g = 0
      ing.unit_g = 100.0
      ing.category = guessed_cat
    end
  rescue ActiveRecord::RecordInvalid
    # 並列処理などで重複した場合の保険
    Ingredient.find_by(name: deep_clean_name)
  end
end

# 分数文字列 ("1/2" など) を数値に変換するヘルパー
def parse_fraction(str)
  return 0.0 if str.blank?
  if str.include?('/')
    numerator, denominator = str.split('/').map(&:to_f)
    return 0.0 if denominator.zero?
    numerator / denominator
  else
    str.to_f
  end
end

# 調理時間 ("PT30M"形式) を分(integer)に変換するヘルパー
def parse_cook_time(iso_duration)
  return 0 if iso_duration.blank?
  match = iso_duration.match(/PT(?:(\d+)H)?(?:(\d+)M)?/)
  return 0 unless match
  hours = match[1].to_i
  minutes = match[2].to_i
  (hours * 60) + minutes
end

json_path = Rails.root.join('db', 'corrected_recipes_with_fractions.json')

if File.exist?(json_path)
  json_data = JSON.parse(File.read(json_path))
  
  json_data.each do |recipe_data|
    next if Recipe.exists?(title: recipe_data['title'])

    recipe = Recipe.new(
      title: recipe_data['title'],
      description: recipe_data['description'],
      instructions: recipe_data['instructions'],
      cook_time: parse_cook_time(recipe_data['cook_time']),
      servings: recipe_data['servings'],
      user_id: admin_user.id
    )

    if recipe.save
      puts "Created Recipe: #{recipe.title}"
      
      # 材料の登録
      recipe_data['ingredients'].each do |ing_data|
        ing_name = ing_data['name']
        next if ing_name.blank?

        ingredient = find_or_create_ingredient(ing_name)
        
        # ingredientがnilの場合(正規化で消えた場合など)はスキップ
        next unless ingredient

        quantity = parse_fraction(ing_data['quantity'])

        RecipeIngredient.create!(
          recipe_id: recipe.id,
          ingredient_id: ingredient.id,
          ingredient_name: ing_name,
          quantity: quantity,
          unit: ing_data['unit']
        )
      end
    else
      puts "Failed to create recipe: #{recipe_data['title']} - #{recipe.errors.full_messages.join(', ')}"
    end
  end
else
  puts "JSON file not found at #{json_path}. Skipping JSON import."
end

puts "\nSeed import completed! 🎉"