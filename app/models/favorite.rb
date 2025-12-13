class Favorite < ApplicationRecord
  belongs_to :user
  belongs_to :recipe

  # 【★追加】user_idとrecipe_idの組み合わせをユニークにする（二重のお気に入り登録を防ぐ）
  validates :user_id, uniqueness: { scope: :recipe_id }
end
