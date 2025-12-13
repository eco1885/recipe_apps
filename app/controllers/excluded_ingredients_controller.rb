# excluded_ingredients_controller.rb

class ExcludedIngredientsController < ApplicationController
  before_action :authenticate_user! # ログイン必須

  # GET /users/:user_id/excluded_ingredients
  def index
    # ルートパラメータからuser_idを取得し、ユーザー認証
    @user = User.find(params[:user_id]) 
    
    # ログインユーザー以外のアクセスを禁止するチェック
    unless @user == current_user
      redirect_to root_path, alert: "他人の除外リストにはアクセスできません。"
      return
    end

    # ユーザーが登録した除外食材を一覧表示
    @excluded_ingredients = @user.excluded_ingredients.includes(:ingredient)
    
    # 新規登録フォーム用
    @excluded_ingredient = @user.excluded_ingredients.new
  end

  # POST /users/:user_id/excluded_ingredients
  def create
    @user = User.find(params[:user_id])
    
    unless @user == current_user
      redirect_to root_path, alert: "不正な操作です。"
      return
    end
    
    # フォームから送られた食材名でIngredientモデルを検索または作成
    # stripで前後の空白を除去
    ingredient = Ingredient.find_or_create_by!(name: params[:excluded_ingredient][:ingredient_name].to_s.strip)
    
    # ExcludedIngredientを作成
    @excluded_ingredient = @user.excluded_ingredients.new(
      ingredient_id: ingredient.id,
      reason: params[:excluded_ingredient][:reason] # paramsから直接reasonを取得
    )

    if @excluded_ingredient.save
      # リダイレクト先をネストされた一覧ページに修正
      redirect_to user_excluded_ingredients_path(@user), notice: "#{ingredient.name} を除外リストに登録しました。"
    else
      redirect_to user_excluded_ingredients_path(@user), alert: @excluded_ingredient.errors.full_messages.join(", ")
    end
  end

  # DELETE /excluded_ingredients/:id (ネストなし)
  def destroy
    @excluded_ingredient = current_user.excluded_ingredients.find(params[:id])
    ingredient_name = @excluded_ingredient.ingredient.name
    @excluded_ingredient.destroy
    
    # 削除後、直前のページ（除外リスト一覧）に戻る
    # user_excluded_ingredients_path(current_user) は、/users/:user_id/excluded_ingredients を指します
    redirect_back fallback_location: user_excluded_ingredients_path(current_user), notice: "#{ingredient_name} を除外リストから削除しました。"
  end

end