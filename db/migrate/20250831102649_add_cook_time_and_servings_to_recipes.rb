class AddCookTimeAndServingsToRecipes < ActiveRecord::Migration[8.0]
  def change
    add_column :recipes, :cook_time, :integer
    add_column :recipes, :servings, :integer
  end
end
