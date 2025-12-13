class ExcludedIngredient < ApplicationRecord
  # --- 関連付け ---
  belongs_to :user
  belongs_to :ingredient

  # --- 定数とバリデーション ---
  REASONS = ['嫌い', 'アレルギー'].freeze
  
  # ユーザーが同じ食材を重複登録するのを防ぐ
  validates :user_id, uniqueness: { scope: :ingredient_id, message: "は既に除外リストに登録されています" }
  validates :reason, presence: true, inclusion: { in: REASONS }
end