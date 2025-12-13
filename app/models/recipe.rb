class Recipe < ApplicationRecord
  CUISINES = ["和食", "洋食", "中華", "イタリアン", "エスニック", "その他"].freeze
  # --- 関連付け ---
  belongs_to :user 
  has_one_attached :recipe_image 

  # --- 材料の関連付け ---
  has_many :recipe_ingredients, dependent: :destroy
  has_many :ingredients, through: :recipe_ingredients
  accepts_nested_attributes_for :recipe_ingredients, allow_destroy: true

  # --- お気に入りの関連付け ---
  has_many :favorites, dependent: :destroy
  has_many :favorited_users, through: :favorites, source: :user
  
  # --- バリデーション ---
  validates :title, presence: true, length: { maximum: 100 }
  validates :description, presence: true
  validates :cook_time, presence: true, numericality: { greater_than: 0 }
  validates :servings, presence: true, numericality: { greater_than: 0 }
  # ★【最終修正点】:instruction ではなく :instructions を参照
  validates :instructions, presence: true 
end