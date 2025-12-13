class Admin::IngredientsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin
  before_action :set_ingredient, only: [ :edit, :update, :destroy ]

  def index
    # ベースのクエリ
    @ingredients = Ingredient.all

    # 1. ステータスで絞り込み
    if params[ :status ].present?
      @ingredients = @ingredients.where(status: params[ :status ])
    else
      @ingredients = @ingredients.order(status: :asc, created_at: :desc)
    end

    # 2. キーワード検索
    if params[ :search ].present?
      search_term = "%#{params[ :search ]}%"
      @ingredients = @ingredients.where("name LIKE ? OR category LIKE ?", search_term, search_term)
    end

    # 【修正】limit(50) を削除し、ページネーションを適用 (1ページあたり20件表示)
    # .per(20) の数字を変えれば1ページの表示件数を変更できます
    @ingredients = @ingredients.page(params[ :page ]).per(20)
  end
  
  def edit
  end

  def update
    if @ingredient.update(ingredient_params)
      redirect_to admin_ingredients_path(status: @ingredient.status), notice: "食材「#{@ingredient.name}」を更新しました。"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @ingredient.destroy
    redirect_to admin_ingredients_path, notice: "食材を削除しました。", status: :see_other
  end

  private

  def set_ingredient
    @ingredient = Ingredient.find(params[ :id ])
  end

  def require_admin
    unless current_user&.admin?
      redirect_to root_path, alert: "管理者権限が必要です。"
    end
  end

  def ingredient_params
    params.require(:ingredient).permit(
      :name,
      :category,
      :calories_per_100g,
      :protein_per_100g,
      :fat_per_100g,
      :carbs_per_100g,
      :unit_g,
      :status
    )
  end
end