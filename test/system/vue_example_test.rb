require "application_system_test_case"

class VueExampleSystemTest < ApplicationSystemTestCase
  test "moves from a Hotwire page to a Vue page and back" do
    visit root_path
    click_on "Try the grid"
    fill_in "Username", with: "alice"
    fill_in "Password", with: "foggy-lighthouse-58"
    click_on "Log in"

    assert_selector "h1", text: "The grid"
    assert_title "The grid - Gee Battleship"
    assert_selector "[role=group] button", count: 100
    assert_equal "undefined", evaluate_script("typeof window.Turbo")

    click_on "B7"
    assert_text "You selected B7."

    click_on "Gee Battleship"
    assert_selector "h1", text: "Lobby"
    assert_equal "object", evaluate_script("typeof window.Turbo")
  end
end
