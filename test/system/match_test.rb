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
    assert_text "You resigned."

    using_session "bob" do
      assert_text "Alice resigned."
      click_on "Back to lobby"
      assert_selector "[aria-labelledby=finished-matches] li", text: "Alice"
      assert_button "Invite Alice"
      click_on "View"
      assert_text "Alice resigned."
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

  test "turning a ship and dropping it off the grid changes nothing" do
    place_carrier_at_b2
    drag(cell("B2"), find("h1")) { |mouse| mouse.send_keys("r") }

    assert_ship "Carrier", %w[B2 B3 B4 B5 B6]
  end

  test "an unsteady click in the tray selects the ship" do
    place_carrier_at_b2
    drawing = find("[data-test=pick-carrier] svg")
    drag(drawing, drawing)

    assert_selector "[data-test=pick-carrier][aria-pressed=true]"
    assert_ship "Carrier", %w[B2 B3 B4 B5 B6]
  end

  test "a ship lands under the pointer, even if the page scrolls during the drag" do
    place_carrier_at_b2
    execute_script("document.body.style.height = '4000px'")
    page.driver.browser.action.move_to(cell("B2").native).pointer_down(:left).move_to(cell("D3").native).perform
    execute_script("window.scrollBy(0, 80)")
    assert_selector "[data-cell='6-3'] [data-test=fits]"
    page.driver.browser.action.pointer_up(:left).perform

    assert_ship "Carrier", %w[F3 F4 F5 F6 F7]
  end

  test "dragging a ship with a finger on a page that can scroll" do
    place_carrier_at_b2
    execute_script("document.body.style.height = '4000px'")
    finger = Selenium::WebDriver::Interactions.pointer(:touch, name: "finger")
    touch = page.driver.browser.action(devices: [ finger ])
    touch.move_to(cell("B2").native).pointer_down(:left)
    %w[C2 D2 E2 F3].each { |name| touch.move_to(cell(name).native) }
    touch.pointer_up(:left).perform

    assert_ship "Carrier", %w[F3 F4 F5 F6 F7]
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
    assert_text "Your fleet is locked. Bob is still placing ships."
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
      assert_selector "h2", text: "Alice's grid"
      assert_ship "Carrier", %w[A1 A2 A3 A4 A5]
      assert_ship "Destroyer", %w[E1 E2]
    end
    assert_selector "h2", text: "Bob's grid"
    assert_equal fleet, ship_cells
  end

  test "taking turns shooting" do
    match, = start_shooting(first: :alice)
    visit match_path(match)
    using_session("bob") { visit match_path(match) }

    assert_selector "[data-test=status-shoot]"
    using_session("bob") { assert_text "Waiting for Alice" }
    within("[aria-label=\"Bob's grid\"]") { cell("A1").click }
    assert_selector "[aria-label=\"Bob's grid\"] [aria-label='A1, hit']"
    assert_text "Waiting for Bob"

    using_session "bob" do
      assert_selector "[aria-label='Your grid'] [aria-label='A1, Carrier, hit']"
      assert_text "Alice shot at A1 and hit your Carrier."
      assert_title "Your turn – Match against Alice"
      assert_selector "[data-test=status-shoot]"
      within("[aria-label=\"Alice's grid\"]") { cell("J10").send_keys(:enter) }
      assert_selector "[aria-label=\"Alice's grid\"] [aria-label='J10, miss']"
      assert_text "Waiting for Alice"
    end
    assert_selector "[aria-label='Your grid'] [aria-label='J10, miss']"
    assert_selector "[data-test=status-shoot]"

    # The Destroyer's first cell is already hit by the time Alice shoots at its last one.
    Player.find_by!(match:, user: users(:alice)).shoot(row: 9, column: 1)
    Player.find_by!(match:, user: users(:bob)).shoot(row: 1, column: 1)
    assert_selector "[aria-label=\"Bob's grid\"] [aria-label='I1, hit']"
    assert_selector "[data-test=status-shoot]"
    within("[aria-label=\"Bob's grid\"]") { cell("I2").click }
    assert_selector "[aria-label=\"Bob's grid\"] [aria-label='I1, Destroyer, sunk']"
    assert_text "Ships left: 4 of 5", count: 1
    assert_text "You shot at I2 and sank the Destroyer."
    using_session("bob") { assert_selector "[aria-label='Your grid'] [aria-label='I2, Destroyer, sunk']" }

    # Everything up to the last cell of Bob's fleet, without the browser.
    alice, bob = [ :alice, :bob ].map { |name| Player.find_by!(match:, user: users(name)) }
    remaining = bob.ships.flat_map(&:cells) - alice.shots.map(&:cell)
    misses = (1..10).map { |column| [ 10, column ] } + (1..10).map { |column| [ 8, column ] } - bob.shots.map(&:cell)
    remaining.zip(misses).each_with_index do |(cell, miss), index|
      Player.find(bob.id).shoot(row: miss[0], column: miss[1])
      Player.find(alice.id).shoot(row: cell[0], column: cell[1]) unless index == remaining.size - 1
    end
    last_row, last_column = remaining.last
    assert_selector "[data-test=status-shoot]"
    using_session("bob") { assert_no_selector "[aria-label=\"Alice's grid\"] [aria-label*='Carrier']" }
    within("[aria-label=\"Bob's grid\"]") { find("[data-cell='#{last_row}-#{last_column}']").click }

    assert_text "You sank Bob's fleet."
    using_session "bob" do
      assert_text "Alice sank your fleet."
      assert_selector "[aria-label=\"Alice's grid\"] [aria-label='C1, Battleship']"
    end
  end

  test "the tab's title says when it is your turn, also while another tab is open" do
    match, _, bob = start_shooting(first: :bob)
    visit match_path(match)
    assert_text "Bob shoots first."
    # A new page refreshes once after it connects. Let that finish, or it would fetch the shot as well.
    sleep 1
    execute_script(<<~JS)
      Object.defineProperty(document, "hidden", { get: () => true })
      Object.defineProperty(document, "visibilityState", { get: () => "hidden" })
      document.dispatchEvent(new Event("visibilitychange"))
    JS
    bob.shoot(row: 10, column: 10)

    assert_title "Your turn – Match against Bob"
  end

  test "the banner never covers the cell that the keyboard moves to" do
    match, = start_shooting(first: :alice)
    visit match_path(match)
    execute_script("document.body.style.height = '4000px'")
    within "[aria-label=\"Bob's grid\"]" do
      execute_script("window.scrollTo(0, document.querySelector('[data-cell=\"3-1\"]').getBoundingClientRect().top + scrollY - 92)")
      cell("C1").send_keys(:up)
    end
    banner, focused = evaluate_script("[document.querySelector('[role=status]').getBoundingClientRect().bottom, document.activeElement.getBoundingClientRect().top]")

    assert_equal "B1", evaluate_script("document.activeElement.ariaLabel")
    assert_operator focused, :>=, banner
  end

  private
    def start_shooting(first:)
      match = Match.start(users(:alice), users(:bob))
      ships = JSON.parse(file_fixture("fleets.json").read).first["ships"]
      match.players.each { |player| Player.find(player.id).get_ready(ships) }
      # Otherwise, who starts is random.
      Player.where(match:).update_all(shoots_first: false)
      Player.find_by!(match:, user: users(first)).update!(shoots_first: true)
      [ match, *%i[ alice bob ].map { |name| Player.find_by!(match:, user: users(name)) } ]
    end

    def place_carrier_at_b2
      visit match_path(Match.start(users(:alice), users(:bob)))
      click_on "Carrier"
      cell("B2").click
      assert_ship "Carrier", %w[B2 B3 B4 B5 B6]
    end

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
