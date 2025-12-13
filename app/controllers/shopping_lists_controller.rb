class ShoppingListsController < ApplicationController
  def create
    session[:session_id] ||= SecureRandom.uuid
    @shopping_list = ShoppingList.find_or_create_by(session_id: session[:session_id])
    render json: { shopping_list_id: @shopping_list.id }
  end

  def show
    session[:session_id] ||= SecureRandom.uuid
    @shopping_list = ShoppingList.find_or_create_by(session_id: session[:session_id])
    @items = @shopping_list.shopping_list_items
    # ★【最重要修正点】: この行を削除またはコメントアウトします。
    # render json: @items 
  end
end