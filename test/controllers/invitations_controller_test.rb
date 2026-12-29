require "test_helper"
require_relative "../support/after_query"

class InvitationsControllerTest < ActionDispatch::IntegrationTest
  include AfterQuery

  setup do
    @alice, @bob = users(:alice), users(:bob)
    @carol = User.create!(username: "Carol", password: "foggy-lighthouse-58")
    [ @alice, @bob, @carol ].each { |user| LiveConnection.open(user.sessions.create!) }
    sign_in_as @alice
  end

  test "visitors are sent to login" do
    sign_out
    post invitations_path(user_id: @bob.id)
    assert_redirected_to new_session_path
  end

  test "invites a user" do
    post invitations_path(user_id: @bob.id)

    assert_redirected_to root_path
    assert_equal [ [ @alice, @bob ] ], pairs
  end

  test "explains why someone can't be invited" do
    @bob.sessions.destroy_all
    post invitations_path(user_id: @bob.id)

    assert_response :unprocessable_content
    assert_includes response.body, "Bob is offline."
    assert_includes response.body, 'action="refresh"'
  end

  test "handles a user who doesn't exist" do
    post invitations_path(user_id: 0)
    assert_response :unprocessable_content
  end

  test "the inviter cancels" do
    delete invitation_path(Invitation.create!(inviter: @alice, invitee: @bob))

    assert_redirected_to root_path
    assert_empty pairs
  end

  test "the invited user declines" do
    delete invitation_path(Invitation.create!(inviter: @bob, invitee: @alice))

    assert_redirected_to root_path
    assert_empty pairs
  end

  test "the invited user accepts" do
    patch invitation_path(Invitation.create!(inviter: @bob, invitee: @alice))

    assert_redirected_to match_path(Match.last)
    assert @alice.in_match?
    assert @bob.in_match?
  end

  test "the inviter can't accept for the other user" do
    patch invitation_path(Invitation.create!(inviter: @alice, invitee: @bob))

    assert_response :unprocessable_content
    assert_equal 0, Match.count
  end

  test "inviting someone who has already invited you starts the match" do
    Invitation.create!(inviter: @bob, invitee: @alice)
    post invitations_path(user_id: @bob.id)

    assert_redirected_to match_path(Match.last)
    assert_empty pairs
  end

  test "nobody else can touch an invitation" do
    delete invitation_path(Invitation.create!(inviter: @bob, invitee: @carol))

    assert_response :unprocessable_content
    assert_equal [ [ @bob, @carol ] ], pairs
  end

  test "says when an invitation is already gone" do
    delete invitation_path(0)

    assert_response :unprocessable_content
    assert_includes response.body, "That invitation is no longer there."
  end

  test "says when their invitation goes just as you invite them" do
    invitation = Invitation.create!(inviter: @bob, invitee: @alice)
    after_query(/SELECT "invitations"/) { Invitation.where(id: invitation.id).delete_all }
    post invitations_path(user_id: @bob.id)

    assert_response :unprocessable_content
    assert_includes response.body, "That invitation is no longer there."
  end

  private
    def pairs = Invitation.all.map { |invitation| [ invitation.inviter, invitation.invitee ] }
end
