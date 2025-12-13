class IngredientAlias < ApplicationRecord
  belongs_to :ingredient
  
  # 名前は必須かつユニーク
  validates :name, presence: true, uniqueness: true
end