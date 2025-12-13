class FridgesController < ApplicationController
  before_action :authenticate_user!

  def show
    # 現在のユーザーの冷蔵庫を取得 (なければ作成)
    @fridge = current_user.fridge || current_user.create_fridge
    @fridge_ingredients = @fridge.fridge_ingredients
    # show.html.erb をレンダリングする
  end
end