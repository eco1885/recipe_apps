class Fridge < ApplicationRecord
  belongs_to :user
  has_many :fridge_ingredients, dependent: :destroy
end