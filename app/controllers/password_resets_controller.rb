class PasswordResetsController < ApplicationController
  def new
  end

  def create
    user = User.find_by(email: params[:email].downcase)

    if user
      user.generate_password_reset_token!
      UserMailer.password_reset_email(user).deliver_later
    end

    redirect_to root_path, notice: "If an account with that email exists, you will receive password reset instructions."
  end

  def edit
    @user = User.find_by(password_reset_token: params[:token])

    unless @user&.password_reset_token_valid?
      redirect_to new_password_reset_path, alert: "Invalid or expired password reset token."
    end
  end

  def update
    @user = User.find_by(password_reset_token: params[:token])

    if @user&.password_reset_token_valid? && @user.reset_password!(params[:user][:password])
      redirect_to login_path, notice: "Your password has been reset. Please log in."
    else
      flash.now[:alert] = "Unable to reset password."
      render :edit, status: :unprocessable_entity
    end
  end
end
