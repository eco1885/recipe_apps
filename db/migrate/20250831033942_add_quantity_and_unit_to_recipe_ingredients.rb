class AddQuantityAndUnitToRecipeIngredients < ActiveRecord::Migration[8.0]
  def change
    add_column :recipe_ingredients, :quantity, :float
    add_column :recipe_ingredients, :unit, :string
  end
end
