class CreateShoppingListItems < ActiveRecord::Migration[7.0]
  def change
    create_table :shopping_list_items do |t|
      t.references :shopping_list, null: false, foreign_key: true
      t.string :ingredient_name
      t.float :quantity
      t.string :unit
      t.boolean :is_checked, default: false # <- ここを修正

      t.timestamps
    end
  end
end