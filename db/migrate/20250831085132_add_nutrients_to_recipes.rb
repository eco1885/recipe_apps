class AddNutrientsToRecipes < ActiveRecord::Migration[8.0]
  def change
    add_column :recipes, :protein, :integer
    add_column :recipes, :fat, :integer
    add_column :recipes, :carbohydrate, :integer
    add_column :recipes, :calories, :integer
  end
end
