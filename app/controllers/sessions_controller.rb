class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[ new create ]
  before_action :redirect_logged_in_users, only: %i[ new create ]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { reject_login "Too many attempts. Try again in a few minutes.", :too_many_requests }

  def new
  end

  def create
    if user = User.authenticate_by(params.permit(:username, :password))
      start_new_session_for user
      redirect_to after_authentication_url
    else
      reject_login "Wrong username or password.", :unprocessable_content
    end
  end

  def destroy
    terminate_session
    redirect_to new_session_path, notice: "You have logged out.", status: :see_other
  end

  private
    def reject_login(message, status)
      flash.now[:alert] = message
      render :new, status:
    end
end
