class AddNutritionAndUnitToIngredients < ActiveRecord::Migration[8.0]
  def change
    add_column :ingredients, :calories_per_100g, :float
    add_column :ingredients, :protein_per_100g, :float
    add_column :ingredients, :fat_per_100g, :float
    add_column :ingredients, :carbs_per_100g, :float
    add_column :ingredients, :unit_g, :float
  end
end
