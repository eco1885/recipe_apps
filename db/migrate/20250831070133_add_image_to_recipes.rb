class AddImageToRecipes < ActiveRecord::Migration[8.0]
  def change
    add_column :recipes, :image, :string
  end
end
