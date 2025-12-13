class ShoppingListItemsController < ApplicationController
  def create
    @shopping_list = ShoppingList.find(params[:shopping_list_id])
    item_params = shopping_list_item_params

    # 既存のアイテムを検索する
    existing_item = @shopping_list.shopping_list_items.find_by(ingredient_name: item_params[:ingredient_name])

    if existing_item
      # 既にアイテムがあれば、何もしない（quantityを更新しない）
      render json: existing_item, status: :ok
    else
      # 既存のアイテムがなければ新しく作成
      @item = @shopping_list.shopping_list_items.create(item_params)
      render json: @item, status: :created
    end
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Shopping list not found" }, status: :not_found
  end

  def update
    @item = ShoppingListItem.find(params[:id])
    @item.update!(is_checked: params[:is_checked])
    render json: @item
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Shopping list item not found" }, status: :not_found
  end

  def destroy
    @item = ShoppingListItem.find(params[:id])
    @item.destroy
    head :no_content
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Shopping list item not found" }, status: :not_found
  end

  private

  def shopping_list_item_params
    params.require(:shopping_list_item).permit(:ingredient_name, :quantity, :unit, :is_checked)
  end
end