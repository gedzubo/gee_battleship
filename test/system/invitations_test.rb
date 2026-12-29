require "application_system_test_case"

class InvitationsSystemTest < ApplicationSystemTestCase
  setup do
    log_in_as users(:alice)
    using_session("bob") { log_in_as users(:bob) }
  end

  test "inviting, declining, inviting again and cancelling" do
    click_on "Invite Bob"
    assert_invitation "Bob", "You invited them"
    assert_no_button "Invite Bob"

    using_session "bob" do
      assert_invitation "Alice", "Invited you"
      assert_no_button "Invite Alice"
      click_on "Decline"
      assert_no_text "Invited you"
    end

    assert_no_text "You invited them"
    assert_text "Bob declined your invitation."

    # The message outlasts the lobby's updates, until it is closed or no longer true.
    carol = User.create!(username: "Carol", password: "foggy-lighthouse-58")
    LiveConnection.open(carol.sessions.create!)
    assert_button "Invite Carol"
    assert_text "Bob declined your invitation."

    click_on "Invite Bob"
    assert_invitation "Bob", "You invited them"
    assert_no_text "Bob declined your invitation."

    using_session("bob") { assert_invitation "Alice", "Invited you" }
    click_on "Cancel"
    assert_button "Invite Bob"
    using_session("bob") { assert_no_text "Invited you" }
  end

  test "an invitation stays while the inviter is offline" do
    click_on "Invite Bob"
    assert_invitation "Bob", "You invited them"
    click_on "Log out"

    using_session "bob" do
      assert_selector "[aria-labelledby=invitations] li [aria-label=Offline]"
      assert_invitation "Alice", "Invited you"
    end

    log_in_as users(:alice)
    assert_invitation "Bob", "You invited them"
    using_session("bob") { assert_selector "[aria-labelledby=invitations] li [aria-label=Online]" }
  end

  test "a button for something that has changed shows a message, which can be closed" do
    assert_button "Invite Bob"
    # Stop this page from updating, as if the click came first.
    execute_script "document.querySelectorAll('turbo-cable-stream-source').forEach((source) => source.remove())"
    users(:bob).sessions.destroy_all

    click_on "Invite Bob"
    assert_text "Bob is offline."
    assert_no_button "Invite Bob"

    click_on "Close message"
    assert_no_text "Bob is offline."
  end

  private
    def assert_invitation(username, text)
      assert_selector "[aria-labelledby=invitations] li", text: /#{username}.*#{text}/m
    end
end
