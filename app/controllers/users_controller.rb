class UsersController < ApplicationController
  # ログインしているユーザーのみアクセス可能
  before_action :authenticate_user! 

  def show
    # 現在ログインしているユーザーの情報を取得
    @user = current_user
    
    # ユーザーのお気に入りのレシピを取得 (favoritesテーブルの関連を使用)
    @favorite_recipes = @user.favorites.includes(:recipe).map(&:recipe).take(5)

    # ユーザーの冷蔵庫の食材を取得 (FridgeIngredientを使用)
    # 既存のfridge.fridge_ingredientsから取得することを想定
    @fridge_ingredients = @user.fridge.fridge_ingredients.take(5)
  end
end