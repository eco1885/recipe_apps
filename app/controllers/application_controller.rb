class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Deviseの処理が走る前に、カスタムパラメータを許可する
  before_action :configure_permitted_parameters, if: :devise_controller?

  protected

  def configure_permitted_parameters
    # サインアップ時にニックネームを許可
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :nickname, :icon ])

    # アカウント編集時にニックネームとアイコンを許可
    devise_parameter_sanitizer.permit(:account_update, keys: [ :nickname, :icon ])
  end
end