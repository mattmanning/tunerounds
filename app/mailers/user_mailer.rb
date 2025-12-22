class UserMailer < ApplicationMailer
  def verification_email(user)
    @user = user
    @verification_url = verification_url(token: @user.verification_token)

    mail to: @user.email, subject: "Verify your TuneRounds email"
  end

  def password_reset_email(user)
    @user = user
    @reset_url = edit_password_reset_url(token: @user.password_reset_token)

    mail to: @user.email, subject: "Reset your TuneRounds password"
  end
end
