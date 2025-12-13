class AddBasicColumnsToRecipes < ActiveRecord::Migration[8.0]
  def change
    add_column :recipes, :name, :string
    add_column :recipes, :description, :text
    add_column :recipes, :genre, :string
    add_column :recipes, :meal_type, :string
  end
end
