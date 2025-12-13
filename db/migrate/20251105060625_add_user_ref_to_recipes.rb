class AddUserRefToRecipes < ActiveRecord::Migration[7.0]
  def up
    # 1. まず、NULLを許可した状態でカラムを追加
    add_reference :recipes, :user, foreign_key: true, index: true

    # 既存のレシピを紐付けるためのユーザーを検索 (最低1人は存在すると仮定)
    user = User.first

    if user.nil?
      # ユーザーが存在しない場合は例外を発生させ、マイグレーションを中断
      raise ActiveRecord::StatementInvalid, "レシピを紐付けるためのユーザーがデータベースに存在しません。最低1人ユーザーを作成してください。"
    else
      # 2. 既存のすべてのレシピに、最初のユーザーのIDを割り当て
      Recipe.where(user_id: nil).update_all(user_id: user.id)
    end
    
    # 3. カラムの制約をNULL不許可に変更
    change_column_null :recipes, :user_id, false
  end

  def down
    # ロールバック時はカラムを削除
    remove_reference :recipes, :user, foreign_key: true
  end
end