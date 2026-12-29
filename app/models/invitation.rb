# Exists only while it is pending. Declining or cancelling deletes it.
class Invitation < ApplicationRecord
  belongs_to :inviter, class_name: "User"
  belongs_to :invitee, class_name: "User"

  scope :involving, ->(user) { where(inviter: user).or(where(invitee: user)) }

  validate :invitee_can_be_invited, on: :create, if: -> { inviter && invitee }

  after_create_commit -> { LobbyMessage.remove_from inviter, declined_message_id }
  after_commit :refresh_lobbies, on: %i[ create destroy ]

  def decline
    destroy
    LobbyMessage.show_to inviter, "#{invitee.username} declined your invitation.", id: declined_message_id
  end

  private
    def invitee_can_be_invited
      if inviter == invitee
        errors.add(:base, "You can't invite yourself.")
      elsif Invitation.exists?(inviter:, invitee:)
        errors.add(:base, "You have already invited #{invitee.username}.")
      elsif Invitation.exists?(inviter: invitee, invitee: inviter)
        errors.add(:base, "#{invitee.username} has already invited you.")
      elsif !invitee.online?
        errors.add(:base, "#{invitee.username} is offline.")
      end
    end

    def refresh_lobbies
      [ inviter, invitee ].each { |user| Turbo::StreamsChannel.broadcast_refresh_to(user) }
    end

    def declined_message_id = "declined_by_#{invitee_id}"
end
