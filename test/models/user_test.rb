require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "accepts letters, digits and underscores" do
    [ "abc", "Sea_Wolf_7", "a" * 20 ].each { |username| assert_predicate build(username:), :valid?, username }
  end

  test "rejects other usernames" do
    [ nil, "", "ab", "a" * 21, "sea wolf", "sea-wolf", "Žana", "abc\ndef" ].each do |username|
      assert_not_empty errors_for(:username, username:), username.inspect
    end
  end

  test "strips spaces around a username but keeps its case" do
    assert_equal "Wolf", build(username: " Wolf ").username
  end

  test "rejects a username that differs only in case" do
    assert_includes errors_for(:username, username: "aLICE"), "has already been taken"
  end

  test "the database rejects a username that differs only in case" do
    assert_raises(ActiveRecord::RecordNotUnique) { build(username: "aLICE").save!(validate: false) }
  end

  test "requires a password of 8 characters to 72 bytes" do
    [ "a" * 8, "a" * 72 ].each { |password| assert_predicate build(password:), :valid? }
    [ nil, "", "a" * 7, "a" * 73, "ž" * 37 ].each do |password|
      assert_not_empty errors_for(:password, password:), password.inspect
    end
  end

  private
    def build(username: "wolf", password: "foggy-lighthouse-58")
      User.new(username:, password:)
    end

    def errors_for(attribute, **attributes)
      build(**attributes).tap(&:validate).errors[attribute]
    end
end
