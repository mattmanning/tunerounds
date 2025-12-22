class VerificationsController < ApplicationController
  def show
    user = User.find_by(verification_token: params[:token])

    if user
      user.verify_email!
      redirect_to root_path, notice: "Your email has been verified!"
    else
      redirect_to root_path, alert: "Invalid verification token."
    end
  end

  def create
    if current_user&.verified?
      redirect_to root_path, alert: "Your email is already verified."
    else
      UserMailer.verification_email(current_user).deliver_later
      redirect_to root_path, notice: "Verification email sent! Please check your inbox."
    end
  end
end
