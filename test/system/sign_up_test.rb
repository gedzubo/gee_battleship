require "application_system_test_case"

class SignUpSystemTest < ApplicationSystemTestCase
  test "corrects a mistake and signs up" do
    visit root_path
    click_on "Sign up"

    fill_in "Username", with: "alice"
    fill_in "Password", with: "foggy-lighthouse-58"
    fill_in "Password confirmation", with: "foggy-lighthouse-58"
    click_on "Sign up"
    assert_text "Username has already been taken"

    fill_in "Username", with: "Sea_Wolf"
    fill_in "Password", with: "foggy-lighthouse-58"
    fill_in "Password confirmation", with: "foggy-lighthouse-58"
    click_on "Sign up"
    assert_selector "header", text: "Sea_Wolf"
    assert_selector "h1", text: "Sink the other fleet"
  end

  test "two people sign up in separate browsers, and one logging out leaves the other logged in" do
    sign_up_as "Sea_Wolf"
    using_session("second person") { sign_up_as "Old_Salt" }

    [ [ :default, "Sea_Wolf" ], [ "second person", "Old_Salt" ] ].each do |browser, username|
      using_session browser do
        assert_selector "header", text: username
        click_on "Try the grid"
        assert_selector "h1", text: "The grid"
        assert_selector "header", text: username
      end
    end

    click_on "Log out"
    assert_text "You have logged out."
    visit vue_example_path
    assert_selector "h1", text: "Log in"

    using_session "second person" do
      visit root_path
      assert_selector "header", text: "Old_Salt"
    end
  end

  private
    def sign_up_as(username)
      visit new_user_path
      fill_in "Username", with: username
      fill_in "Password", with: "foggy-lighthouse-58"
      fill_in "Password confirmation", with: "foggy-lighthouse-58"
      click_on "Sign up"
      assert_button "Log out"
    end
end
