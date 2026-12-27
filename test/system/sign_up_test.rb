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
end
