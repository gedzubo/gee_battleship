require "test_helper"
require "inertia_rails/minitest"

class MatchesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @alice, @bob = users(:alice), users(:bob)
    @match = Match.start(@alice, @bob)
    sign_in_as @alice
  end

  test "sends the match to a player" do
    LiveConnection.open(@bob.sessions.create!)
    get match_path(@match)

    assert_inertia_component "matches/show"
    assert_equal({ username: "Bob", online: true }, inertia.props[:opponent].to_h.symbolize_keys)
    assert_nil inertia.props[:result]
    assert_equal %w[A B C D E F G H I J], inertia.props[:rows]
    assert_equal (1..10).to_a, inertia.props[:columns]
    assert_equal({ ready: false, opponentReady: false, ships: [], opponentShips: [] }, inertia.props[:placement].to_h.symbolize_keys)
    assert_equal({ "Carrier" => 5, "Battleship" => 4, "Cruiser" => 3, "Submarine" => 3, "Destroyer" => 2 },
      inertia.props[:fleet].to_h { |ship| ship.symbolize_keys.values_at(:name, :size) })
  end

  test "refreshes everything about the match at the same time" do
    get match_path(@match)

    assert_equal [ 0, 0, 0 ], inertia.live_props.values_at(:result, :placement, :shooting).pluck(:throttle)
  end

  test "keeps Hotwire and Vue on separate pages" do
    get match_path(@match)
    assert_select "script[src*='inertia-']"
    assert_select "script[src*='application-']", false

    get root_path
    assert_select "script[src*='application-']"
    assert_select "script[src*='inertia-']", false
  end

  # Accepting an invitation opens the match for both players at once. Ruby allows
  # only one thread at a time to be inside a Dir.chdir block.
  test "opens while another request has changed the working directory" do
    headers = { "X-Inertia" => "true", "X-Inertia-Version" => InertiaRails.configuration.version }
    changed, done = Queue.new, Queue.new
    other = Thread.new { Dir.chdir(Rails.root) { changed << true; done.pop } }
    changed.pop

    travel 2.seconds # Vite Ruby remembers its digest for a second
    get match_path(@match), headers: headers
    assert_response :success
  ensure
    done << true
    other.join
  end

  test "resigns, and shows the result" do
    post match_resignation_path(@match)
    assert_redirected_to match_path(@match)

    follow_redirect!
    assert_equal({ won: false, endedBy: "resignation" }, inertia.props[:result].to_h.symbolize_keys)
  end

  test "hides the match from everyone else" do
    sign_in_as User.create!(username: "Carol", password: "foggy-lighthouse-58")

    get match_path(@match)
    assert_response :not_found
    post match_resignation_path(@match)
    assert_response :not_found
    assert @alice.in_match?
  end

  test "sends visitors to login" do
    sign_out
    get match_path(@match)
    assert_redirected_to new_session_path
  end
end
