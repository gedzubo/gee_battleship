require "test_helper"

class MatchTest < ActiveSupport::TestCase
  include ActionCable::TestHelper

  setup do
    @alice, @bob = users(:alice), users(:bob)
    @carol, @dave = %w[ Carol Dave ].map { |username| User.create!(username:, password: "foggy-lighthouse-58") }
    [ @alice, @bob, @carol, @dave ].each { |user| LiveConnection.open(user.sessions.create!) }
  end

  test "accepting starts a match between the two users" do
    match = invite(@alice, @bob).accept

    assert_equal [ @alice, @bob ], match.players.map(&:user).sort_by(&:username)
    assert @alice.in_match?
    assert @bob.in_match?
  end

  test "accepting cancels both users' other invitations, and nobody else's" do
    invite(@alice, @carol)
    invite(@dave, @bob)
    unrelated = invite(@carol, @dave)

    invite(@alice, @bob).accept
    assert_equal [ unrelated ], Invitation.all.to_a
  end

  test "accepting works while the inviter is offline" do
    invitation = invite(@alice, @bob)
    @alice.sessions.destroy_all

    invitation.accept
    assert @alice.in_match?
  end

  test "an invitation that has just gone can't be accepted" do
    invitation = invite(@alice, @bob)
    Invitation.find(invitation.id).destroy

    assert_raises(ActiveRecord::RecordNotFound) { invitation.accept }
    assert_not @alice.in_match?
  end

  test "the second of two simultaneous acceptances fails and changes nothing" do
    first, second = invite(@alice, @bob), invite(@alice, @carol)
    first.accept

    assert_raises(ActiveRecord::RecordNotFound) { second.accept }
    assert_not @carol.in_match?
  end

  test "the database refuses a second open match" do
    Match.start(@alice, @bob)

    assert_raises(ActiveRecord::RecordNotUnique) { Match.start(@alice, @carol) }
    assert_not @carol.in_match?
    assert_equal 1, Match.count
  end

  test "users in a match can't invite or be invited" do
    Match.start(@alice, @bob)

    assert_equal [ "You are already in a match." ], Invitation.create(inviter: @alice, invitee: @carol).errors.full_messages
    assert_equal [ "Alice is in a match." ], Invitation.create(inviter: @carol, invitee: @alice).errors.full_messages
  end

  test "resigning gives the opponent the win, and frees both to play again" do
    match = Match.start(@alice, @bob)
    freeze_time
    player(match, @alice).resign

    assert player(match, @alice).lost?
    assert player(match, @bob).won?
    assert_equal Time.current, match.reload.finished_at
    assert match.ended_by_resignation?
    assert_not @alice.in_match?
    assert_not @bob.in_match?
    assert Match.start(@alice, @bob)
  end

  test "only the first of two resignations counts" do
    match = Match.start(@alice, @bob)
    alice, bob = player(match, @alice), player(match, @bob)
    alice.resign
    bob.resign

    assert player(match, @alice).lost?
    assert player(match, @bob).won?
  end

  test "resigning tells the match page and the lobbies" do
    match = Match.start(@alice, @bob)

    assert_broadcasts("inertia:#{match.to_gid_param}:result", 1) do
      assert_broadcasts("lobbies", 1) { player(match, @alice).resign }
    end
  end

  test "deleting a user deletes their matches, so that no match has only one player" do
    match = Match.start(@alice, @bob)
    player(match, @alice).resign
    @bob.destroy!

    assert_empty @alice.players
    assert_equal 0, Match.count
  end

  private
    def invite(inviter, invitee) = Invitation.create!(inviter:, invitee:)
    def player(match, user) = Player.find_by!(match:, user:)
end
