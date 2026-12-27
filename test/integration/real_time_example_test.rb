require "test_helper"
require "inertia_rails/minitest"

class RealTimeExampleTest < ActionDispatch::IntegrationTest
  include ActionCable::TestHelper

  setup do
    ExampleMessages.clear
    sign_in_as users(:alice)
  end

  test "saves a message and tells open pages" do
    assert_broadcasts "inertia:example_messages", 1 do
      post real_time_example_path, params: { text: "Hello" }
    end

    get real_time_example_path
    assert_equal [ "Hello" ], inertia.props[:messages]
  end

  test "ignores an empty message" do
    assert_no_broadcasts "inertia:example_messages" do
      post real_time_example_path, params: { text: " " }
    end

    assert_empty ExampleMessages.all
  end
end
