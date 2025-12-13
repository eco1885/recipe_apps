Rails.application.routes.draw do
  get "favorites/index"
  get "favorites/create"
  get "favorites/destroy"
  devise_for :users
  root 'recipes#index'

  # マイページ用のルーティング
  get 'profile', to: 'users#show', as: 'user_profile'

  # この行をresourcesより上に配置することが重要です。
  get "recipes/results", to: "recipes#results"

  # レシピ投稿に関する主要なアクション
  resources :recipes, only: [:index, :show, :new, :create, :edit, :update, :destroy] do
    # レシピに対してお気に入りを作成/削除するためのネストされたルーティング
    resource :favorite, only: [:create, :destroy]    
  end

  # 【★重要：このブロックを追加/修正★】
  # usersリソースを定義し、レシピ一覧と除外食材リストをネストさせる
  resources :users, only: [:show] do 
    # GET /users/:user_id/recipes が user_recipes_path(@user) となる
    resources :recipes, only: [:index] 
    
    # GET /users/:user_id/excluded_ingredients が user_excluded_ingredients_path(@user) となる
    resources :excluded_ingredients, only: [:index, :create]
  end

  # DELETE /excluded_ingredients/:id 
  resources :excluded_ingredients, only: [:destroy] 

  # お気に入り一覧ページ
  get 'favorites', to: 'favorites#index', as: 'favorites_list'
  resources :ingredients, only: [:index]

  resources :shopping_lists, only: [:create, :show] do
    resources :shopping_list_items, only: [:create]
  end

  resources :shopping_list_items, only: [:update, :destroy]

  # 冷蔵庫関連
  resource :fridge, only: [:show] 
  resources :fridge_ingredients, only: [:create, :destroy]

  # 管理者以外アクセスさせないための名前空間
  namespace :admin do
    resources :ingredients, only: [:index, :edit, :update]
  end
end