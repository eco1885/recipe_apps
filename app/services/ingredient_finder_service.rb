class IngredientFinderService
  def self.find_or_create(input_name)
    return nil if input_name.blank?

    # 1. 名前の正規化 (全角英数→半角、前後の空白削除、小文字化など)
    normalized_name = normalize(input_name)

    # 2. 既存の食材テーブルから検索 (完全一致)
    ingredient = Ingredient.find_by(name: normalized_name)
    return ingredient if ingredient

    # 3. Aliasテーブルから検索
    # 例: "たまご" で検索 -> "卵" のIngredientが返る
    alia = IngredientAlias.find_by(name: normalized_name)
    return alia.ingredient if alia

    # 4. 見つからない場合は「承認待ち(pending)」として新規作成
    create_pending_ingredient(normalized_name)
  end

  private

  # 名前の正規化ロジック
  def self.normalize(name)
    # 全角英数字を半角に、全角スペースを半角スペースに変換し、前後の空白を除去
    name.to_s.tr('０-９ａ-ｚＡ-Ｚ　', '0-9a-zA-Z ').strip
  end

  # 新規食材の作成 (将来の拡張ポイント)
  def self.create_pending_ingredient(name)
    # 栄養素は一旦0またはNULLで登録し、ステータスをpendingにする
    ingredient = Ingredient.create(
      name: name,
      status: :pending,
      calories_per_100g: 0,
      protein_per_100g: 0,
      fat_per_100g: 0,
      carbs_per_100g: 0,
      unit_g: 100.0 # デフォルト単位重量
    )

    # =================================================
    # 【将来の拡張用エリア: 案A】
    # お金に余裕ができたら、ここでGemini APIを呼ぶジョブを発火させます。
    # NutrientCalculationJob.perform_later(ingredient.id)
    # =================================================

    ingredient
  end
end