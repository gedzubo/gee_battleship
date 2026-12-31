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
end
