class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_one :fridge, dependent: :destroy

  # 【★追加】お気に入り機能の関連付け
  has_many :favorites, dependent: :destroy
  has_many :favorite_recipes, through: :favorites, source: :recipe

  after_create :create_fridge_for_user

# Active Storageの設定
  has_one_attached :icon # ユーザーは一つのアイコン画像を持つ

  # バリデーションの追加
  validates :nickname, presence: true, length: { maximum: 50 }

  has_many :recipes, dependent: :destroy # 投稿したレシピ

  # ★【追加】除外食材
  has_many :excluded_ingredients, dependent: :destroy
  # 除外食材のIngredientオブジェクトを簡単に取得するためのスルー関連付け
  has_many :excluded_ingredients_list, through: :excluded_ingredients, source: :ingredient

  private

  def create_fridge_for_user
    create_fridge
  end
end