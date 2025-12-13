class CreateFridgeIngredients < ActiveRecord::Migration[8.0]
  def change
    create_table :fridge_ingredients do |t|
      t.references :fridge, null: false, foreign_key: true
      t.string :ingredient_name
      t.float :quantity
      t.string :unit

      t.timestamps
    end
  end
end
