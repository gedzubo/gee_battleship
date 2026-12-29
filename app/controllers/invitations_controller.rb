class InvitationsController < ApplicationController
  def create
    invitation = Current.user.sent_invitations.new(invitee: User.find_by(id: params[:user_id]))

    if save(invitation)
      redirect_to root_path
    else
      explain invitation.errors.full_messages.first
    end
  end

  # The inviter cancels, and the invited user declines.
  def destroy
    invitation = Invitation.involving(Current.user).find_by(id: params[:id])
    return explain("That invitation is no longer there.") unless invitation

    invitation.invitee == Current.user ? invitation.decline : invitation.destroy
    redirect_to root_path, status: :see_other
  end

  private
    # A second click can arrive between the model's check and the save.
    def save(invitation)
      invitation.save
    rescue ActiveRecord::RecordNotUnique
      invitation.errors.add(:base, "You have already invited #{invitation.invitee.username}.")
      false
    end

    # The page was out of date, so update it as well.
    def explain(text)
      render status: :unprocessable_content, turbo_stream: [
        turbo_stream.append(LobbyMessage::TARGET, partial: "home/message", locals: { id: "problem", text: }),
        turbo_stream.refresh(request_id: nil)
      ]
    end
end
