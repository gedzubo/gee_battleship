require "application_system_test_case"

class MatchSystemTest < ApplicationSystemTestCase
  setup do
    log_in_as users(:alice)
    using_session("bob") { log_in_as users(:bob) }
  end

  test "starting a match and resigning" do
    using_session("bob") { assert_button "Invite Alice" }
    click_on "Invite Bob"
    using_session "bob" do
      click_on "Accept Alice's invitation"
      assert_selector "h1", text: "Match against Alice"
    end

    # Alice's lobby takes her there by itself.
    assert_selector "h1", text: "Match against Bob"
    assert_selector "[aria-label=Opponent] [aria-label=Online]"
    assert_equal "undefined", evaluate_script("typeof window.Turbo")

    using_session("bob") { visit "about:blank" }
    # Lobbies and match pages both closed. The model tests cover how long this takes.
    LiveConnection.where(session: users(:bob).sessions).update_all(expires_at: Time.current)
    assert_selector "[aria-label=Opponent] [aria-label=Offline]", wait: 5
    using_session "bob" do
      visit root_path
      assert_selector "section", text: "Your match"
      click_on "Go to match"
      assert_selector "h1", text: "Match against Alice"
    end
    assert_selector "[aria-label=Opponent] [aria-label=Online]"

    click_on "Resign"
    within("dialog") { click_on "Keep playing" }
    assert_no_selector "dialog"
    click_on "Resign"
    within("dialog") { click_on "Resign" }
    assert_text "You resigned. Bob won."

    using_session "bob" do
      assert_text "Alice resigned. You won."
      click_on "Back to lobby"
      assert_selector "[aria-labelledby=finished-matches] li", text: "Alice"
      assert_button "Invite Alice"
      click_on "View"
      assert_text "Alice resigned. You won."
    end
  end

  test "an inviter who was offline finds the match in the lobby" do
    click_on "Invite Bob"
    assert_text "You invited them"
    click_on "Log out"

    using_session "bob" do
      click_on "Accept Alice's invitation"
      assert_selector "h1", text: "Match against Alice"
    end

    log_in_as users(:alice)
    click_on "Go to match"
    assert_selector "h1", text: "Match against Bob"
  end

  test "placing ships with the mouse and with the keyboard" do
    match = Match.start(users(:alice), users(:bob))
    visit match_path(match)

    click_on "Carrier"
    find("[aria-label=J7]").click
    assert_text "The Carrier doesn't fit there."
    find("[aria-label=J6]").click
    assert_selector "[aria-label='J10, Carrier']"

    find_button("Destroyer").send_keys(:enter)
    find("[aria-label=A1]").send_keys("r", :down, :right, :enter)
    assert_selector "[aria-label='B2, Destroyer']"
    assert_selector "[aria-label='C2, Destroyer']"
    assert_text "Placed", count: 2
  end

  test "dragging ships" do
    match = Match.start(users(:alice), users(:bob))
    visit match_path(match)

    # From the tray, grabbed by the middle of its five cells.
    drag(find("[data-test=pick-carrier] svg"), cell("B4"))
    assert_ship "Carrier", %w[B2 B3 B4 B5 B6]
    assert_no_selector "[aria-pressed=true]"

    # Around the grid, by its second cell, rotating on the way.
    drag(cell("B3"), cell("E8")) { |mouse| mouse.send_keys("r") }
    assert_ship "Carrier", %w[D8 E8 F8 G8 H8]

    # Off the edge, onto the page, and cancelled with Escape: it returns.
    drag(cell("D8"), cell("J1"))
    drag(cell("D8"), find("h1"))
    drag(cell("D8"), cell("D1")) { |mouse| mouse.send_keys(:escape) }
    assert_no_selector "[data-test=drag]"
    assert_ship "Carrier", %w[D8 E8 F8 G8 H8]

    # Clicking still works afterwards.
    cell("D8").click
    cell("A1").click
    assert_ship "Carrier", %w[A1 B1 C1 D1 E1]

    drag(cell("A1"), find("#ship-tray-title"))
    assert_ship "Carrier", []
  end

  test "getting ready, one player at random and the other by dragging and clicking" do
    match = Match.start(users(:alice), users(:bob))
    visit match_path(match)
    second_tab = open_new_window
    within_window(second_tab) { visit match_path(match) }
    using_session("bob") { visit match_path(match) }

    assert_button "Ready", disabled: true
    click_on "Place at random"
    click_on "Ready"
    assert_text "Your fleet is locked. Waiting for Bob to get ready."
    assert_no_text "Your ships"
    fleet = ship_cells
    assert_equal 17, fleet.size

    # A second tab locks too, and so does the page after a refresh.
    within_window second_tab do
      assert_text "Your fleet is locked."
      assert_equal fleet, ship_cells
    end
    visit match_path(match)
    assert_text "Your fleet is locked."
    assert_equal fleet, ship_cells

    using_session "bob" do
      assert_text "Alice is ready and waiting for you."
      assert_empty ship_cells
      drag(find("[data-test=pick-carrier] svg"), cell("A3"))
      { "Battleship" => "B1", "Cruiser" => "C1", "Submarine" => "D1", "Destroyer" => "E1" }.each do |ship, first_cell|
        click_on ship
        cell(first_cell).click
      end
      click_on "Ready"
      assert_text "Both fleets are ready."
      assert_ship "Carrier", %w[A1 A2 A3 A4 A5]
      assert_ship "Destroyer", %w[E1 E2]
    end
    assert_text "Both fleets are ready."
    assert_equal fleet, ship_cells
  end

  private
    def ship_cells = all("[data-cell][aria-label*=',']", wait: 0).map { |cell| cell["aria-label"] }

    def cell(name) = find("[aria-label='#{name}'], [aria-label^='#{name},']")

    def assert_ship(name, cells)
      assert_selector "[aria-label$=', #{name}']", count: cells.size
      cells.each { |cell| assert_selector "[aria-label='#{cell}, #{name}']" }
    end

    # The block can press keys on the way.
    def drag(from, to)
      mouse = page.driver.browser.action.move_to(from.native).pointer_down(:left).move_by(10, 10)
      yield mouse if block_given?
      mouse.move_to(to.native).pointer_up(:left).perform
    end
end
