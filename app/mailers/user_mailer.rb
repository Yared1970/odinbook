
class UserMailer < ApplicationMailer
  default from: "Odinbook <no-reply@example.com>"

  def welcome_email
    @user = params[:user]

    mail(
      to: @user.email,
      subject: "Welcome to Odinbook!"
    )
  end
end
