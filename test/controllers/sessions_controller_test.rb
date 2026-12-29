require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup { @user = users(:alice) }

  test "logs in whatever the case of the username" do
    assert_difference -> { @user.sessions.count } do
      log_in username: "aLICE"
    end

    assert_redirected_to root_path
    follow_redirect!
    assert_select "header", /Alice/
    assert_select "header button", "Log out"
    assert_select "header a", text: "Log in", count: 0
  end

  test "the header links visitors to login and sign-up, except on those pages" do
    get root_path
    assert_select "header a[href='#{new_session_path}']", "Log in"
    assert_select "header a[href='#{new_user_path}']", "Sign up"

    get new_session_path
    assert_select "header a", 1
    assert_select "main a[href='#{new_user_path}']", "Sign up"

    get new_user_path
    assert_select "header a", 1
    assert_select "main a[href='#{new_session_path}']", "Log in"

    log_in password: "wrong"
    assert_select "header a", 1
  end

  test "sends logged-in users home from the login page" do
    log_in

    get new_session_path
    assert_redirected_to root_path
  end

  test "doesn't say whether the username or the password was wrong" do
    [ { password: "wrong" }, { username: "nobody" } ].each do |details|
      assert_no_difference("Session.count") { log_in(**details) }

      assert_response :unprocessable_content
      assert_select "[role=alert]", "Wrong username or password."
    end
  end

  test "keeps the username after a failed login" do
    log_in password: "wrong"

    assert_select "input[name=username][value=Alice]"
  end

  test "refuses the 11th attempt, even with the right password" do
    10.times { log_in password: "wrong" }
    assert_response :unprocessable_content

    log_in
    assert_response :too_many_requests
    assert_select "[role=alert]", /Too many attempts/
  end

  test "logs out of this browser only" do
    other_session = @user.sessions.create!
    log_in

    delete session_path
    assert_redirected_to new_session_path
    assert_equal [ other_session ], @user.sessions.to_a

    follow_redirect!
    assert_select "[role=status]", "You have logged out."
    assert_select "header button", false
  end

  test "sends visitors to login and then back to the page they wanted" do
    [ match_path(Match.start(users(:alice), users(:bob))), real_time_example_path ].each do |path|
      get path
      assert_redirected_to new_session_path

      log_in
      assert_redirected_to path
      follow_redirect!
      assert_select "header", /Alice/

      delete session_path
    end
  end

  test "goes home after login if the refused request wasn't for a page" do
    post real_time_example_path, params: { text: "Hello" }
    assert_redirected_to new_session_path

    log_in
    assert_redirected_to root_path
  end

  test "an open Vue page loads the login page from scratch" do
    get real_time_example_path, headers: { "X-Inertia" => "true", "X-Inertia-Version" => ViteRuby.digest }

    assert_response :conflict
    assert_equal new_session_path, response.headers["X-Inertia-Location"]
  end

  private
    def log_in(username: "Alice", password: "foggy-lighthouse-58")
      post session_path, params: { username:, password: }
    end
end
