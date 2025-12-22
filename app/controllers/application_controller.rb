class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  include Pundit::Authorization

  before_action :set_current_user

  helper_method :current_user, :user_signed_in?

  private

  def set_current_user
    Current.user = session[:user_id].present? ? User.find_by(id: session[:user_id]) : nil
  end

  def current_user
    Current.user
  end

  def user_signed_in?
    current_user.present?
  end

  def authenticate_user!
    unless user_signed_in?
      redirect_to login_path, alert: "You must be logged in to access this page."
    end
  end
end
