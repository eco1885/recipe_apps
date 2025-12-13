class AddAdminToUsers < ActiveRecord::Migration[7.0]
  def change
    # デフォルトはfalse（一般ユーザー）にする
    add_column :users, :admin, :boolean, default: false, null: false
  end
end