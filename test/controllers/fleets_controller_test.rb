require "test_helper"
require "inertia_rails/minitest"

class FleetsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @alice, @bob = users(:alice), users(:bob)
    @match = Match.start(@alice, @bob)
    @ships = JSON.parse(file_fixture("fleets.json").read).first["ships"]
    sign_in_as @alice
  end

  test "locks the fleet and shows it to its player" do
    post match_fleet_path(@match), params: { ships: @ships }, as: :json
    assert_redirected_to match_path(@match)

    follow_redirect!
    assert_equal true, placement[:ready]
    assert_equal @ships, placement[:ships].map(&:stringify_keys)
  end

  test "sends the opponent's ships only once the match is over" do
    post match_fleet_path(@match), params: { ships: @ships }, as: :json

    sign_in_as @bob
    get match_path(@match)
    assert_equal({ ready: false, opponentReady: true, ships: [], opponentShips: [] }, placement)
    assert_no_match(/horizontal|vertical/, inertia.props.to_json)

    post match_resignation_path(@match)
    follow_redirect!
    assert_equal @ships, placement[:opponentShips].map(&:stringify_keys)
  end

  test "sends back an error for a fleet that breaks the rules" do
    post match_fleet_path(@match), params: { ships: @ships.drop(1) }, as: :json
    assert_redirected_to match_path(@match)

    follow_redirect!
    assert_match "aren't allowed", inertia.props[:errors].to_h.symbolize_keys[:fleet]
    assert_equal false, placement[:ready]
  end

  test "refuses a request without ships" do
    post match_fleet_path(@match), params: { ships: "carrier" }, as: :json
    assert_response :bad_request
  end

  test "refuses everyone but the two players" do
    sign_in_as User.create!(username: "Carol", password: "foggy-lighthouse-58")
    post match_fleet_path(@match), params: { ships: @ships }, as: :json

    assert_response :not_found
    assert_equal 0, Ship.count
  end

  private
    def placement = inertia.props[:placement].to_h.symbolize_keys
end
