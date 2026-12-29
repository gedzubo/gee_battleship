require "application_system_test_case"

class LogInSystemTest < ApplicationSystemTestCase
  test "logs in on the way to a Vue page, and logs out from it" do
    visit root_path
    click_on "Log in"
    assert_selector "h1", text: "Log in"

    visit root_path
    click_on "Try real time"
    assert_selector "h1", text: "Log in"

    fill_in "Username", with: "alice"
    fill_in "Password", with: "wrong password"
    click_on "Log in"
    assert_text "Wrong username or password."
    assert_field "Username", with: "alice"

    fill_in "Password", with: "foggy-lighthouse-58"
    click_on "Log in"
    assert_selector "h1", text: "Real time"
    assert_selector "header", text: "Alice"
    assert_equal "undefined", evaluate_script("typeof window.Turbo")

    click_on "Log out"
    assert_text "You have logged out."
  end
end
