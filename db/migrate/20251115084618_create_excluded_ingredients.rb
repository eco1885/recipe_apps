class CreateExcludedIngredients < ActiveRecord::Migration[8.0]
  def change
    create_table :excluded_ingredients do |t|
      t.references :user, null: false, foreign_key: true
      t.references :ingredient, null: false, foreign_key: true
      t.string :reason

      t.timestamps
    end
  end
end
