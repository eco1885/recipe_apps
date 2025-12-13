class FridgeIngredientsController < ApplicationController
  before_action :authenticate_user!

  def create
    @fridge = current_user.fridge || current_user.create_fridge
    ingredient_params = fridge_ingredient_params

    # 既存の食材を検索
    existing_ingredient = @fridge.fridge_ingredients.find_by(ingredient_name: ingredient_params[:ingredient_name])

    if existing_ingredient
      # 存在する場合は数量を更新
      existing_ingredient.quantity += ingredient_params[:quantity].to_f
      existing_ingredient.save
      render json: existing_ingredient, status: :ok
    else
      # 存在しない場合は新規作成
      @fridge_ingredient = @fridge.fridge_ingredients.create(ingredient_params)
      render json: @fridge_ingredient, status: :created
    end
  end

  def destroy
    @fridge_ingredient = FridgeIngredient.find(params[:id])
    if @fridge_ingredient.fridge.user_id == current_user.id
      @fridge_ingredient.destroy
      head :no_content
    else
      render json: { error: "Unauthorized" }, status: :unauthorized
    end
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Fridge ingredient not found" }, status: :not_found
  end

  private

  def fridge_ingredient_params
    params.require(:fridge_ingredient).permit(:ingredient_name, :quantity, :unit)
  end
end