class AddQuantityPerServingToRecipeIngredients < ActiveRecord::Migration[8.0]
  def change
    add_column :recipe_ingredients, :quantity_per_serving, :float
  end
end
