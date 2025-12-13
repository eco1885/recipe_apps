class Ingredient < ApplicationRecord
  has_many :recipe_ingredients
  has_many :recipes, through: :recipe_ingredients
  has_many :ingredient_aliases, dependent: :destroy

  # ステータス管理
  enum :status, [ :pending, :active, :rejected ]

  validates :name, presence: true, uniqueness: true

  # 保存前に名前を強力にクリーニングする
  before_validation :apply_cleaning

  # ==================================================
  # 共通クリーニングメソッド (クラスメソッドとして定義)
  # ==================================================
  def self.clean_name(raw_name)
    return "" if raw_name.blank?
    
    # 1. 全角英数字・スペースを半角に
    name = raw_name.tr('０-９ａ-ｚＡ-Ｚ　', '0-9a-zA-Z ')
    
    # 2. 末尾の数値・単位を削除 (例: "100g", "1/2個")
    name = name.gsub(/(\s)*[0-9.\/]+[a-zA-Zぁ-んァ-ン一-龥]*$/, '')

    # 3. 括弧とその中身を削除 (例: "パセリ(乾燥)" -> "パセリ")
    name = name.gsub(/\(.*?\)|（.*?）/, '')

    # 4. 中黒「・」やスラッシュ「/」がある場合、先頭のみ採用
    name = name.split(/・|\//).first

    # 5. 一般的な修飾語・加工用語の削除リスト
    modifiers = [
      'すりおろし', 'おろし', '刻み', 'きざみ', 'スライス', 'カット', '角切り', '薄切り', '千切り', 'みじん切り', '輪切り',
      '焼き', '茹で', 'ゆで', '蒸し', '乾燥', 'ドライ', '生', '新', '完熟', '冷凍', '市販の', 'お好みの', '適量'
    ]
    modifiers.each do |mod|
      name = name.gsub(mod, '')
    end

    # 6. 容器名などの削除
    name = name.gsub(/チューブ|缶|瓶/, '')

    # 7. 前後の空白削除
    name.strip
  end

  private

  def apply_cleaning
    self.name = Ingredient.clean_name(self.name)
  end
end