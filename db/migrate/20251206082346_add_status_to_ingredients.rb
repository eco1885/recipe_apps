class AddStatusToIngredients < ActiveRecord::Migration[7.0]
  def change
    # default: 1 (active) に設定し、既存データはすべて承認済み扱いにします
    # 0: pending, 1: active, 2: rejected
    add_column :ingredients, :status, :integer, default: 1, null: false
  end
end