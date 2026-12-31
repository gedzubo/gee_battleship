require "test_helper"

class ReadyTest < ActiveSupport::TestCase
  include ActionCable::TestHelper

  setup do
    @match = Match.start(users(:alice), users(:bob))
    @alice = Player.find_by!(match: @match, user: users(:alice))
    @fleet, @other_fleet = JSON.parse(file_fixture("fleets.json").read).select { |fleet| fleet["valid"] }.pluck("ships")
  end

  test "saves the fleet and the time, and tells the match page" do
    freeze_time
    assert_broadcasts("inertia:#{@match.to_gid_param}:placement", 1) { assert @alice.get_ready(@fleet) }

    @alice.reload
    assert_equal Time.current, @alice.ready_at
    assert_equal @fleet, @alice.ships.as_json(only: %i[ type row column direction ])
    assert_not @alice.opponent.ready?
  end

  test "refuses a fleet that breaks the rules, and saves nothing" do
    assert_not @alice.get_ready(@fleet.drop(1))

    assert_equal 1, @alice.errors.count
    assert_not @alice.reload.ready?
    assert_empty @alice.ships
  end

  test "keeps the first fleet, even for a copy of the player loaded earlier" do
    earlier = Player.find(@alice.id)
    @alice.get_ready(@fleet)
    earlier.get_ready(@other_fleet)

    assert_equal @fleet, Player.find(@alice.id).ships.as_json(only: %i[ type row column direction ])
  end

  test "saves nothing once the match is over" do
    Player.find(@alice.opponent.id).resign
    @alice.get_ready(@fleet)

    assert_not @alice.reload.ready?
    assert_equal 0, Ship.count
  end

  test "the database refuses what the rules would" do
    ship = { player_id: @alice.id, type: "carrier", row: 1, column: 1, direction: "horizontal" }
    Ship.insert!(ship)
    assert_raises(ActiveRecord::RecordNotUnique) { Ship.insert!(ship) }

    ship[:type] = "cruiser"
    [ { type: "canoe" }, { direction: "diagonal" }, { row: 0 }, { column: 11 } ].each do |change|
      assert_raises(ActiveRecord::StatementInvalid, change.inspect) { Ship.insert!(ship.merge(change)) }
    end
  end
end
