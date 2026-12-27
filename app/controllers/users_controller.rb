class UsersController < ApplicationController
  allow_unauthenticated_access
  before_action :redirect_logged_in_users
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { reject_too_many_attempts }

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)

    if save_user
      start_new_session_for @user
      redirect_to after_authentication_url
    else
      render :new, status: :unprocessable_content
    end
  end

  private
    def user_params
      params.expect(user: %i[ username password password_confirmation ])
    end

    # Someone else can take the username between the model's check and the save.
    def save_user
      @user.save
    rescue ActiveRecord::RecordNotUnique
      @user.errors.add(:username, :taken)
      false
    end

    def reject_too_many_attempts
      @user = User.new(user_params)
      flash.now[:alert] = "Too many attempts. Try again in a few minutes."
      render :new, status: :too_many_requests
    end
end
