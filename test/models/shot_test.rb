require "test_helper"

class ShotTest < ActiveSupport::TestCase
  include ActionCable::TestHelper

  setup do
    @match = Match.start(users(:alice), users(:bob))
    @ships = JSON.parse(file_fixture("fleets.json").read).find { |fleet| fleet["valid"] }["ships"]
  end

  test "picks one player to shoot first, once both fleets are locked" do
    alice, bob = players
    alice.get_ready(@ships)
    assert_nil fresh_match.next_shooter

    bob.get_ready(@ships)
    assert_equal 1, @match.players.where(shoots_first: true).count
    assert_includes [ alice, bob ], fresh_match.next_shooter
  end

  test "passes the turn after every shot, and numbers the shots" do
    first, second = start_shooting
    assert_broadcasts("inertia:#{@match.to_gid_param}:shots", 1) { assert first.shoot(row: 1, column: 1) }
    assert_equal second, fresh_match.next_shooter

    assert second.shoot(row: 1, column: 1)
    assert_equal first, fresh_match.next_shooter
    assert_equal [ [ 1, first.id ], [ 2, second.id ] ], fresh_match.shots.pluck(:number, :player_id)
  end

  test "refuses a shot out of turn, even by a copy of the player loaded earlier" do
    first, second = start_shooting
    assert_not second.shoot(row: 1, column: 1)
    assert_match "wasn't your turn", second.errors[:base].first

    earlier = Player.find(first.id)
    first.shoot(row: 1, column: 1)
    assert_not earlier.shoot(row: 1, column: 2)
    assert_equal 1, Shot.count
  end

  test "refuses the same cell twice and cells off the grid, and keeps the turn" do
    first, second = start_shooting
    first.shoot(row: 1, column: 1)
    second.shoot(row: 1, column: 1)

    [ [ 1, 1 ], [ 0, 1 ], [ 1, 11 ], [ nil, 1 ], [ "x", nil ], [ 10**30, 1 ] ].each do |row, column|
      assert_not Player.find(first.id).shoot(row:, column:), [ row, column ].inspect
    end
    assert_equal 2, Shot.count
    assert_equal first, fresh_match.next_shooter
  end

  test "refuses a shot before both are ready, and saves nothing once the match is over" do
    alice, bob = players
    alice.get_ready(@ships)
    assert_not alice.shoot(row: 1, column: 1)

    bob.get_ready(@ships)
    bob.resign
    players.each { |player| player.shoot(row: 1, column: 1) }
    assert_nil fresh_match.next_shooter
    assert_equal 0, Shot.count
  end

  test "sinking the last ship ends the match, with one signal to the match page" do
    first, second = start_shooting
    *cells, last = second.ships.flat_map(&:cells)
    misses = (1..10).to_a.product((1..10).to_a) - first.ships.flat_map(&:cells)
    cells.zip(misses) do |cell, miss|
      assert first.shoot(row: cell[0], column: cell[1])
      assert second.shoot(row: miss[0], column: miss[1])
    end
    assert_nil fresh_match.finished_at

    freeze_time
    assert_no_broadcasts("inertia:#{@match.to_gid_param}:shots") do
      assert_broadcasts("inertia:#{@match.to_gid_param}:result", 1) { first.shoot(row: last[0], column: last[1]) }
    end
    assert_equal Time.current, fresh_match.finished_at
    assert fresh_match.ended_by_sunk_fleet?
    assert first.reload.won?
    assert second.reload.lost?
    assert_nil fresh_match.next_shooter
    assert Match.start(first.user, second.user)
  end

  test "the database refuses a second shot with the same number or at the same cell, and a second first player" do
    first, second = start_shooting
    shot = { match_id: @match.id, player_id: first.id, number: 1, row: 1, column: 1 }
    Shot.insert!(shot)

    assert_raises(ActiveRecord::RecordNotUnique) { Shot.insert!(shot.merge(player_id: second.id)) }
    assert_raises(ActiveRecord::RecordNotUnique) { Shot.insert!(shot.merge(number: 2)) }
    assert_raises(ActiveRecord::RecordNotUnique) { second.update!(shoots_first: true) }
  end

  test "deleting a user deletes the shots in their matches" do
    first, second = start_shooting
    first.shoot(row: 1, column: 1)
    second.user.destroy!

    assert_equal 0, Shot.count
  end

  private
    def fresh_match = Match.find(@match.id)
    def players = Player.where(match: @match).order(:id).to_a

    def start_shooting
      players.each { |player| player.get_ready(@ships) }
      players.sort_by { |player| player.shoots_first? ? 0 : 1 }
    end
end
