class CreateIngredientAliases < ActiveRecord::Migration[8.0]
  def change
    create_table :ingredient_aliases do |t|
      t.string :name
      t.references :ingredient, null: false, foreign_key: true

      t.timestamps
    end
    add_index :ingredient_aliases, :name
  end
end
