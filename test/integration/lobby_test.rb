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

  private
    def create_user(username) = User.create!(username:, password: "foggy-lighthouse-58")
    def connect(user) = LiveConnection.open(user.sessions.create!)
end
