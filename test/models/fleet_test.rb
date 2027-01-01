require "test_helper"

class FleetTest < ActiveSupport::TestCase
  # The TypeScript rules are tested with the same file.
  EXAMPLES = JSON.parse(File.read(File.join(file_fixture_path, "fleets.json")))

  EXAMPLES.each do |example|
    name, valid, ships = example.values_at("name", "valid", "ships")

    test "#{name}: #{valid}" do
      assert_equal valid, Fleet.new(ships.map { |ship| Ship.new(ship) }).valid?
    end
  end

  test "refuses values that the match page never sends" do
    ships = EXAMPLES.first["ships"]

    [ { "direction" => "diagonal" }, { "direction" => nil }, { "row" => nil }, { "column" => "" },
      { "row" => 10**30 }, { "type" => "canoe" }, { "type" => nil } ].each do |change|
      fleet = [ ships.first.merge(change), *ships.drop(1) ]
      assert_not Fleet.new(fleet.map { |ship| Ship.new(ship) }).valid?, change.inspect
    end
  end

  test "a ship is sunk once all of its cells are hit, also beside another ship" do
    cruiser = Ship.new(type: "cruiser", row: 2, column: 2, direction: "horizontal")
    destroyer = Ship.new(type: "destroyer", row: 2, column: 5, direction: "vertical")
    fleet = Fleet.new([ cruiser, destroyer ])
    shots = [ [ 2, 3 ], [ 2, 4 ], [ 2, 5 ], [ 1, 1 ] ].map { |row, column| Shot.new(row:, column:) }

    assert_empty fleet.sunk_by(shots)
    assert_equal [ cruiser ], fleet.sunk_by([ *shots, Shot.new(row: 2, column: 2) ])
  end
end
