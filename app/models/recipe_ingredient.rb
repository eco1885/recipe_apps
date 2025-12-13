class RecipeIngredient < ApplicationRecord
  belongs_to :recipe
  belongs_to :ingredient

  # フォームから送られてくる仮想属性
  attribute :ingredient_name, :string

  # 保存前の処理
  before_validation :normalize_quantity
  before_validation :set_ingredient_id

  private

  # 全角→半角変換と、分数の計算処理
  def normalize_quantity
    return if quantity.blank?

    # 文字列化して全角英数字・記号を半角に変換
    str = quantity.to_s.tr('０-９ａ-ｚＡ-Ｚ．／', '0-9a-zA-Z./').strip

    # 分数 ("1/2"など) の対応
    if str.include?('/')
      numerator, denominator = str.split('/').map(&:to_f)
      if denominator && denominator != 0
        self.quantity = (numerator / denominator).round(2)
      end
    else
      # 通常の数値変換
      self.quantity = str.to_f
    end
  end

  # 食材名からIDを特定する処理
  def set_ingredient_id
    # すでにIDが設定されている場合は何もしない
    return if ingredient_id.present?

    if ingredient_name.present?
      # 【修正】Ingredientモデルの共通ロジックを使って名前をきれいにする
      clean_name = Ingredient.clean_name(ingredient_name)
      
      # クリーニング結果が空（記号のみなど）の場合は処理中断
      return if clean_name.blank?

      # 1. 既存の食材を検索
      found_ingredient = Ingredient.find_by(name: clean_name)

      # 2. 見つからなければAlias検索
      unless found_ingredient
        alia = IngredientAlias.find_by(name: clean_name)
        found_ingredient = alia.ingredient if alia
      end

      # 3. それでもなければ新規作成 (Pending)
      unless found_ingredient
        # 競合を避けるため find_or_create_by を使用
        found_ingredient = Ingredient.find_or_create_by(name: clean_name) do |ing|
          ing.status = :pending
          ing.calories_per_100g = 0
          ing.unit_g = 100.0
          # ここでカテゴリ推測を入れるとなお良いですが、まずは登録優先
          ing.category = "その他" 
        end
      end

      self.ingredient = found_ingredient
    end
  end
end