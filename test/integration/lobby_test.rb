require "test_helper"

class LobbyTest < ActionDispatch::IntegrationTest
  test "visitors see the welcome page instead" do
    get root_path

    assert_select "h1", "Sink the other fleet"
    assert_select "turbo-cable-stream-source", false
  end

  test "lists other online users alphabetically, whatever their case" do
    sign_in_as users(:alice)
    [ users(:alice), users(:bob), create_user("zoe"), create_user("carol"), create_user("Dave") ].each { |user| connect user }
    create_user("offline")

    get root_path

    assert_select "h1", "Lobby"
    assert_equal %w[ Bob carol Dave zoe ], css_select("[aria-labelledby=online-users] li").map { |item| item.text.split.first }
    assert_select "[aria-labelledby=online-users] li [aria-label=Online]", 4
  end

  test "says when nobody else is online" do
    sign_in_as users(:alice)
    connect users(:alice)

    get root_path

    assert_select "[aria-labelledby=online-users] li", false
    assert_select "[aria-labelledby=online-users]", /Nobody else is online/
  end

  test "lists users in a match last, without a way to invite them" do
    sign_in_as users(:alice)
    carol, dave = create_user("Carol"), create_user("Dave")
    [ users(:bob), carol, dave ].each { |user| connect user }
    Match.start(users(:bob), create_user("offline"))

    get root_path

    names = css_select("[aria-labelledby=online-users] li").map { |item| item.text.split.first }
    assert_equal %w[ Carol Dave Bob ], names
    assert_select "li", /Bob\s+In a match/
    assert_equal 2, css_select("[aria-label^=Invite]").size
  end

  test "shows the open match first, and nobody to invite during it" do
    sign_in_as users(:alice)
    connect create_user("Carol")
    match = Match.start(users(:alice), users(:bob))

    get root_path

    assert_select "h2:first-of-type", "Your match"
    assert_select "a[href='#{match_path(match)}']", "Go to match"
    assert_select "[aria-label^=Invite]", false
  end

  test "lists finished matches, newest first" do
    sign_in_as users(:alice)
    travel_to Time.zone.local(2026, 12, 1, 12)
    finish Match.start(users(:alice), users(:bob)), loser: users(:bob)
    travel_to Time.zone.local(2026, 12, 2, 12)
    finish Match.start(users(:alice), create_user("Carol")), loser: users(:alice)
    connect users(:alice)

    sign_in_as users(:alice)
    get root_path

    assert_equal [ "Carol You lost 2 December 2026 View", "Bob You won 1 December 2026 View" ],
      css_select("[aria-labelledby=finished-matches] li").map { |item| item.text.squish }
  end

  private
    def finish(match, loser:) = match.players.find_by!(user: loser).resign
    def create_user(username) = User.create!(username:, password: "foggy-lighthouse-58")
    def connect(user) = LiveConnection.open(user.sessions.create!)
end
