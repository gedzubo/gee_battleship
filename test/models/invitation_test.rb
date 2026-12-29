require "test_helper"

class InvitationTest < ActiveSupport::TestCase
  include ActionCable::TestHelper

  setup do
    @alice, @bob = users(:alice), users(:bob)
    LiveConnection.open(@bob.sessions.create!)
  end

  test "a user can have several invitations pending" do
    carol = User.create!(username: "Carol", password: "foggy-lighthouse-58")
    LiveConnection.open(carol.sessions.create!)

    assert invite(@alice, @bob).persisted?
    assert invite(@alice, carol).persisted?
  end

  test "users can't invite the same person twice" do
    invite(@alice, @bob)

    assert_equal [ "You have already invited Bob." ], invite(@alice, @bob).errors.full_messages
    assert_raises(ActiveRecord::RecordNotUnique) { Invitation.new(inviter: @alice, invitee: @bob).save(validate: false) }
  end

  test "users can't invite someone who has already invited them" do
    LiveConnection.open(@alice.sessions.create!)
    invite(@alice, @bob)

    assert_equal [ "Alice has already invited you." ], invite(@bob, @alice).errors.full_messages
  end

  test "users can't invite someone who is offline" do
    assert_equal [ "Alice is offline." ], invite(@bob, @alice).errors.full_messages
  end

  test "users can't invite themselves" do
    assert_equal [ "You can't invite yourself." ], invite(@bob, @bob).errors.full_messages
  end

  test "an invitation stays when either user goes offline" do
    invitation = invite(@alice, @bob)
    @bob.sessions.destroy_all

    assert Invitation.exists?(invitation.id)
  end

  test "both users' lobbies refresh when an invitation is sent and when it goes" do
    invitation = nil
    assert_refreshes(@alice, @bob) { invitation = invite(@alice, @bob) }
    assert_refreshes(@alice, @bob) { invitation.destroy }
  end

  private
    def invite(inviter, invitee) = Invitation.create(inviter:, invitee:)

    def assert_refreshes(*users, &block)
      streams = users.map { |user| Turbo::StreamsChannel.send(:stream_name_from, user) }
      before = streams.map { |stream| broadcasts(stream).size }
      block.call
      streams.zip(before) { |stream, count| assert broadcasts(stream).drop(count).any? { it.include?("refresh") } }
    end
end
