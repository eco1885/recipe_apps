class FavoritesController < ApplicationController
  # ユーザー認証が必要な場合はここに追加
  # before_action :authenticate_user!
  
  # RecipesControllerから定数とヘルパーをコピー
  ALWAYS_HAVE_INGREDIENTS = ['水'].freeze
  ALWAYS_HAVE_SEASONINGS = ['塩', 'こしょう', '醤油', 'みりん', '酒', '砂糖', 'サラダ油'].freeze

  # RecipesControllerからparse_ingredient_paramsヘルパーをコピー
  def parse_ingredient_params(ingredient_params)
    user_ingredients_map = {}
    (ingredient_params.presence || []).each do |param|
      name, quantity_str, unit = param.split(':')
      next unless name.present?

      quantity = quantity_str.to_f
      quantity = 1.0 if quantity == 0.0 && !quantity_str.to_s.strip.empty?
      
      user_ingredients_map[name.downcase] = { quantity: quantity, unit: unit || '' }
    end
    user_ingredients_map
  end

  def index
    # -------------------------------------------------------------------
    # 【★重要★】: ユーザーのお気に入りのレシピをすべて取得
    # -------------------------------------------------------------------
    # current_user.favoritesから関連付けを通じてレシピを取得し、@favorite_recipesに格納
    @favorite_recipes = Recipe.joins(:favorites).where(favorites: { user_id: current_user.id }).includes(recipe_ingredients: :ingredient)

    # -------------------------------------------------------------------
    # ★材料判定ロジック★
    # -------------------------------------------------------------------
    @servings = 1 # お気に入りページでは一旦1人前を基準とする
    @perfect_match_recipes = []
    @partial_match_recipes = []

    # 1. ユーザーの保有食材リストを作成（FridgeIngredientから取得）
    # user_ingredients_dataの形式: ["食材名:数量:単位", ...]
    user_ingredients_data = current_user.fridge.fridge_ingredients.map do |fi|
        "#{fi.ingredient_name}:#{fi.quantity}:#{fi.unit}"
    end
    
    # 2. ユーザーが持っている食材をハッシュとして定義（数量を含む）
    parsed_ingredients = parse_ingredient_params(user_ingredients_data)

    # 3. 常に持っている食材と調味料を追加したインベントリを作成
    user_inventory = {}
    parsed_ingredients.each do |key, details|
      user_inventory[key] = details[:quantity]
    end
    (ALWAYS_HAVE_INGREDIENTS + ALWAYS_HAVE_SEASONINGS).each do |name|
      user_inventory[name.downcase] = 9999.0 # 十分な量を持っていると仮定
    end
    
    # 4. 各レシピについて、材料の過不足をチェック
    @favorite_recipes.each do |recipe|
      is_full_match = true
      missing_ingredients_details = []

      recipe.recipe_ingredients.each do |ri|
        required_quantity = ri.quantity_per_serving * @servings
        user_quantity = user_inventory[ri.ingredient.name.downcase] || 0.0

        if user_quantity < required_quantity
          is_full_match = false
          
          # 不足材料の判定
          if !ALWAYS_HAVE_SEASONINGS.map(&:downcase).include?(ri.ingredient.name.downcase)
            missing_ingredients_details << { 
              name: ri.ingredient.name, 
              missing_quantity: required_quantity - user_quantity, 
              unit: ri.unit
            }
          end
        end
      end

      if is_full_match
        @perfect_match_recipes << recipe
      else
        @partial_match_recipes << {
          recipe: recipe,
          missing_ingredients: missing_ingredients_details
        }
      end
    end

    # 詳細画面にリンクする際に必要な情報をビューに渡す
    @fridge_ingredients_for_link = user_ingredients_data
    @servings_for_link = @servings

    # RecipesControllerのresultsビューをレンダリング
    render 'recipes/results'
  end
end