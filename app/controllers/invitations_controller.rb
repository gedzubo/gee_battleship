class InvitationsController < ApplicationController
  def create
    invitation = Current.user.sent_invitations.new(invitee: User.find_by(id: params[:user_id]))

    if save(invitation)
      redirect_to root_path
    elsif invitation_from_them = Current.user.received_invitations.find_by(inviter: invitation.invitee)
      accept invitation_from_them
    else
      explain invitation.errors.full_messages.first
    end
  end

  # The invited user accepts.
  def update
    accept Current.user.received_invitations.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    explain "That invitation is no longer there."
  end

  # The inviter cancels, and the invited user declines.
  def destroy
    invitation = Invitation.involving(Current.user).find_by(id: params[:id])
    return explain("That invitation is no longer there.") unless invitation

    invitation.invitee == Current.user ? invitation.decline : invitation.destroy
    redirect_to root_path, status: :see_other
  end

  private
    def accept(invitation)
      redirect_to match_path(invitation.accept), status: :see_other
    rescue ActiveRecord::RecordNotUnique
      explain "One of you is already in a match."
    end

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
        turbo_stream.append(Lobby::MESSAGES, partial: "home/message", locals: { id: "problem", text: }),
        turbo_stream.refresh(request_id: nil)
      ]
    end
end
