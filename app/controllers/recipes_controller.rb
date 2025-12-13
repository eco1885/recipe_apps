class RecipesController < ApplicationController
  before_action :authenticate_user!, only: [:new, :create, :edit, :update, :destroy]
  before_action :set_recipe, only: [:show, :edit, :update, :destroy]
  before_action :correct_user, only: [:edit, :update, :destroy]

  ALWAYS_HAVE_INGREDIENTS = ['水'].freeze
  ALWAYS_HAVE_SEASONINGS = ['塩', 'こしょう', '醤油', 'みりん', '酒', '砂糖', 'サラダ油'].freeze
  
  MISSING_INGREDIENTS_LIMIT = 3 

  def index
    if user_signed_in?
      # 冷蔵庫の食材名を取得
      @fridge_ingredients = current_user.fridge.fridge_ingredients.pluck(:ingredient_name)
    else
      @fridge_ingredients = []
    end
    
    @always_have_seasonings = ALWAYS_HAVE_SEASONINGS
    @recipes = Recipe.all.order(created_at: :desc).limit(20) 

    # --- 食材データJSON化 ---
    if defined?(Ingredient)
      ingredients = Ingredient.where(status: :active)
      grouped_data = ingredients.group_by { |i| i.category.presence || 'その他' }
      
      json_data = grouped_data.transform_values do |items|
        items.map do |item|
          name_text = item.name.slice(0, 2)
          {
            name: item.name,
            image: "https://placehold.co/100x100/FEECE8/F472B6?text=#{name_text}"
          }
        end
      end
      @ingredient_data_json = json_data.present? ? json_data.to_json : '{}'
    else
      @ingredient_data_json = '{}'
    end
  end

  def show
    @servings = params[:servings]&.to_i || @recipe.servings 
    parsed_ingredients = parse_ingredient_params(params[:ingredients])

    user_ingredients = {}
    parsed_ingredients.each do |key, details|
        user_ingredients[key] = details[:quantity]
    end
    
    (ALWAYS_HAVE_INGREDIENTS + ALWAYS_HAVE_SEASONINGS).each do |name|
      user_ingredients[name.downcase] = 9999.0
    end
    
    @missing_ingredients = []
    @is_full_match = true
    
    @recipe.recipe_ingredients.each do |ri|
      recipe_required_name = ri.ingredient.name.downcase
      required_quantity = ri.quantity * (@servings.to_f / @recipe.servings)
      user_quantity = user_ingredients[recipe_required_name] || 0.0
      
      if user_quantity < required_quantity
        @is_full_match = false
        if ALWAYS_HAVE_SEASONINGS.map(&:downcase).include?(recipe_required_name)
          @missing_ingredients << { name: ri.ingredient.name, type: 'seasoning' }
        else
          @missing_ingredients << { 
            name: ri.ingredient.name, 
            missing_quantity: required_quantity - user_quantity, 
            unit: ri.unit,
            type: 'general'
          }
        end
      end
    end
    
    @shopping_list_data = @missing_ingredients.map do |item|
      next unless item[:missing_quantity] && item[:missing_quantity] > 0
      { 
        ingredient_name: item[:name], 
        quantity: item[:missing_quantity]&.round(1), 
        unit: item[:unit], 
        type: item[:type] 
      }
    end.compact.to_json
  end
  
  # --- 検索ロジック (修正版) ---
  def results
    @perfect_match_recipes = []
    @partial_match_recipes = []
    @search_mode = :keyword_only

    @servings = params[:servings].present? ? params[:servings].to_i : 1
    
    recipes_scope = Recipe.includes(recipe_ingredients: :ingredient)

    # 1. 除外食材ロジック（エラー修正箇所）
    if user_signed_in? && current_user.respond_to?(:excluded_ingredients)
      # 【修正】テーブルを結合してingredientsテーブルのnameを取得する
      excluded_names = current_user.excluded_ingredients.joins(:ingredient).pluck('ingredients.name')
      
      if excluded_names.any?
        # 除外食材を使っているレシピIDを除外
        excluded_ids = Recipe.joins(:ingredients)
                             .where(ingredients: { name: excluded_names })
                             .select(:id)
        recipes_scope = recipes_scope.where.not(id: excluded_ids)
      end
    end

    # 2. フィルタリング
    if params[:cuisine_type].present? && params[:cuisine_type] != "すべて"
      recipes_scope = recipes_scope.where(genre: params[:cuisine_type])
    end

    if params[:search_word].present?
      recipes_scope = recipes_scope.where("title LIKE ?", "%#{params[:search_word]}%")
    end

    # 3. ユーザー食材の解析
    user_ingredients_map = {}
    input_ingredients_list = params[:ingredients].presence || []
    
    input_names = []

    input_ingredients_list.each do |ingredient_str|
      name, qty, _ = ingredient_str.split(':')
      if name.present?
        user_ingredients_map[name.downcase] = qty.to_f 
        input_names << name
      end
    end
    
    (ALWAYS_HAVE_INGREDIENTS + ALWAYS_HAVE_SEASONINGS).each do |name|
      user_ingredients_map[name.downcase] = 9999.0
    end

    # 4. 検索実行
    if input_names.empty?
      # 食材指定なし（キーワード検索など）
      @search_mode = :keyword_only
      @perfect_match_recipes = recipes_scope.limit(50).to_a

    else
      # 食材指定あり
      @search_mode = :ingredients
      
      # 高速化: 指定した食材を少なくとも1つ含むレシピに絞り込み
      recipes_scope = recipes_scope.joins(:ingredients)
                                   .where(ingredients: { name: input_names })
                                   .distinct

      recipes_scope.each do |recipe|
        missing_ingredients = []
        is_perfect_match = true
        
        recipe.recipe_ingredients.each do |ri|
          next unless ri.ingredient # データ整合性チェック

          required_quantity = ri.quantity * (@servings.to_f / recipe.servings)
          required_name = ri.ingredient.name.downcase
          
          user_qty = user_ingredients_map[required_name] || 0.0
          
          if user_qty < required_quantity
            is_perfect_match = false
            unless ALWAYS_HAVE_SEASONINGS.map(&:downcase).include?(required_name)
              missing_ingredients << { 
                name: ri.ingredient.name, 
                missing_quantity: required_quantity - user_qty, 
                unit: ri.unit
              }
            end
          end
        end
        
        if is_perfect_match
          @perfect_match_recipes << recipe
        elsif missing_ingredients.count <= MISSING_INGREDIENTS_LIMIT
          @partial_match_recipes << { recipe: recipe, missing_ingredients: missing_ingredients }
        end
      end
      
      @partial_match_recipes.sort_by! { |m| m[:missing_ingredients].count }
    end
    
    partial_recipes_list = @partial_match_recipes.map { |r| r[:recipe] }
    @recipes_to_display = @perfect_match_recipes + partial_recipes_list
  end
  
  def new
    @recipe = Recipe.new
    3.times { @recipe.recipe_ingredients.build }
  end

  def create
    @recipe = current_user.recipes.build(recipe_params)

    if @recipe.save
      redirect_to @recipe, notice: 'レシピが正常に投稿されました。'
    else
      if @recipe.recipe_ingredients.empty?
        3.times { @recipe.recipe_ingredients.build }
      end
      flash.now[:alert] = 'レシピの投稿に失敗しました。'
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    if @recipe.recipe_ingredients.empty?
      3.times { @recipe.recipe_ingredients.build }
    end
  end

  def update
    if @recipe.update(recipe_params)
      redirect_to @recipe, notice: 'レシピが正常に更新されました。'
    else
      flash.now[:alert] = 'レシピの更新に失敗しました。'
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @recipe.destroy
    redirect_to recipes_path, notice: 'レシピを削除しました。', status: :see_other
  end
  
  private

  def set_recipe
    @recipe = Recipe.find(params[:id])
  end

  def correct_user
    unless @recipe.user == current_user
      redirect_to recipes_path, alert: '権限がありません。'
    end
  end

  def recipe_params
    params.require(:recipe).permit(
      :title, 
      :description, 
      :cook_time, 
      :servings, 
      :instructions,
      :recipe_image,
      recipe_ingredients_attributes: [:id, :ingredient_name, :quantity, :unit, :_destroy]
    )
  end
  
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
end