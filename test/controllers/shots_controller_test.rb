require "test_helper"
require "inertia_rails/minitest"

class ShotsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @match = Match.start(users(:alice), users(:bob))
    fleets = JSON.parse(file_fixture("fleets.json").read).select { |fleet| fleet["valid"] }.pluck("ships")
    Player.where(match: @match).zip(fleets) { |player, ships| player.get_ready(ships) }
    @first, @second = Player.where(match: @match).sort_by { |player| player.shoots_first? ? 0 : 1 }
    @ship_cell = @second.ships.first.cells.first
    taken = @second.ships.flat_map(&:cells)
    @empty_cell = (1..10).to_a.product((1..10).to_a).find { |cell| taken.exclude?(cell) }
  end

  test "shows a hit to both players, without naming the ship or sending the fleet" do
    sign_in_as @first.user
    shoot(*@ship_cell)
    assert_redirected_to match_path(@match)
    follow_redirect!

    result = { number: 1, row: @ship_cell[0], column: @ship_cell[1], hit: true }
    assert_equal({ yourTurn: false, yourShots: [ result ], opponentShots: [], sunkByYou: [], sunkByOpponent: [] }, shooting)
    assert_equal @first.ships.as_json(only: %i[ type row column direction ]), inertia.props[:placement].to_h.deep_stringify_keys["ships"]
    # Only the player's own five ships have a direction.
    assert_equal 5, inertia.props.to_json.scan(/"(?:horizontal|vertical)"/).size

    sign_in_as @second.user
    get match_path(@match)
    assert_equal({ yourTurn: true, yourShots: [], opponentShots: [ result ], sunkByYou: [], sunkByOpponent: [] }, shooting)
  end

  test "names a ship and shows its position only once it is sunk" do
    destroyer = @second.ships.find_by!(type: "destroyer")
    sign_in_as @first.user

    shoot(*destroyer.cells.first)
    get match_path(@match)
    assert_empty shooting[:sunkByYou]

    Player.find(@second.id).shoot(row: 1, column: 1)
    shoot(*destroyer.cells.last)
    get match_path(@match)
    position = destroyer.as_json(only: %i[ type row column direction ]).symbolize_keys
    assert_equal [ position ], shooting[:sunkByYou]
    assert_empty shooting[:sunkByOpponent]
    # The player's own five ships, and the sunk one.
    assert_equal 6, inertia.props.to_json.scan(/"(?:horizontal|vertical)"/).size

    sign_in_as @second.user
    get match_path(@match)
    assert_equal [ position ], shooting[:sunkByOpponent]
    assert_empty shooting[:sunkByYou]
  end

  test "shows a miss" do
    sign_in_as @first.user
    shoot(*@empty_cell)
    follow_redirect!

    assert_equal [ false ], shooting[:yourShots].pluck(:hit)
  end

  test "sends back an error for a shot that isn't allowed" do
    sign_in_as @second.user
    shoot(1, 1)
    follow_redirect!

    assert_match "wasn't your turn", inertia.props[:errors].to_h.symbolize_keys[:shot]
  end

  test "refuses a request without a cell" do
    sign_in_as @first.user
    post match_shots_path(@match), params: { shot: "A1" }, as: :json

    assert_response :bad_request
  end

  test "refuses everyone but the two players" do
    sign_in_as User.create!(username: "Carol", password: "foggy-lighthouse-58")
    shoot(1, 1)

    assert_response :not_found
    assert_equal 0, Shot.count
  end

  private
    def shoot(row, column) = post(match_shots_path(@match), params: { shot: { row:, column: } }, as: :json)
    def shooting = inertia.props[:shooting].to_h.deep_symbolize_keys
end
