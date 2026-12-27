require "application_system_test_case"

class HomeSystemTest < ApplicationSystemTestCase
  test "loads Turbo" do
    visit root_path

    assert_selector "h1", text: "Sink the other fleet"
    assert_equal "object", evaluate_script("typeof window.Turbo")
  end

  test "opens and closes the rules" do
    visit root_path
    assert_no_selector "dialog"

    click_on "How to play"
    assert_selector "dialog", text: "Place your five ships on the grid."

    click_on "Close"
    assert_no_selector "dialog"
  end

  test "applies the theme and icons" do
    visit root_path

    button = find_link("Log in")
    icon = find_button("How to play").find("span", visible: :all)

    assert_not_equal "rgba(0, 0, 0, 0)", button.style("background-color")["background-color"]
    assert_match "data:image/svg+xml", icon.style("mask-image")["mask-image"]
  end
end
