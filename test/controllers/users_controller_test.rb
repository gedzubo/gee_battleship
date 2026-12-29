require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  test "signs up and logs in straight away" do
    assert_difference [ "User.count", "Session.count" ] do
      sign_up
    end

    assert_redirected_to root_path
    follow_redirect!
    assert_select "header", /Sea_Wolf/
  end

  test "goes on to the page the visitor first asked for" do
    get real_time_example_path
    assert_redirected_to new_session_path

    sign_up
    assert_redirected_to real_time_example_path
  end

  test "shows each mistake next to its field and keeps the username" do
    assert_no_difference([ "User.count", "Session.count" ]) do
      sign_up username: "sea wolf", password: "short", password_confirmation: "different"
    end

    assert_response :unprocessable_content
    assert_select "input[name='user[username]'][value='sea wolf']"
    assert_select "#user_username_mistakes", /can only use/
    assert_select "#user_password_mistakes", /too short/
    assert_select "#user_password_confirmation_mistakes", /doesn.t match/
    assert_select "input[type=password][value]", false
  end

  test "requires the password twice" do
    assert_no_difference("User.count") { sign_up password_confirmation: "" }

    assert_select "#user_password_confirmation_mistakes"
  end

  test "rejects a username that is taken" do
    assert_no_difference("User.count") { sign_up username: "aLICE" }

    assert_response :unprocessable_content
    assert_select "#user_username_mistakes", "Username has already been taken"
  end

  test "shows the same message when someone else takes the username at the same moment" do
    take_username = -> { User.insert!({ username: "SEA_WOLF", password_digest: "x" }) }
    User.set_callback :create, :before, take_username

    sign_up
    assert_response :unprocessable_content
    assert_select "#user_username_mistakes", "Username has already been taken"
  ensure
    User.skip_callback :create, :before, take_username
  end

  test "refuses the 11th attempt" do
    10.times { sign_up password: "short" }
    assert_response :unprocessable_content

    assert_no_difference("User.count") { sign_up }
    assert_response :too_many_requests
    assert_select "[role=alert]", /Too many attempts/
    assert_select "input[name='user[username]'][value=Sea_Wolf]"
  end

  test "sends logged-in users home" do
    sign_in_as users(:alice)

    get new_user_path
    assert_redirected_to root_path

    assert_no_difference("User.count") { sign_up }
    assert_redirected_to root_path
  end

  private
    def sign_up(username: "Sea_Wolf", password: "foggy-lighthouse-58", password_confirmation: password)
      post users_path, params: { user: { username:, password:, password_confirmation: } }
    end
end
