require "test_helper"
require "inertia_rails/minitest"

class VueExampleTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:alice) }

  test "sends the rows and columns to the Vue page" do
    get vue_example_path

    assert_response :success
    assert_inertia_component "vue_examples/show"
    assert_equal %w[A B C D E F G H I J], inertia.props[:rows]
    assert_equal (1..10).to_a, inertia.props[:columns]
  end

  test "keeps Hotwire and Vue on separate pages" do
    get vue_example_path
    assert_select "script[src*='inertia-']"
    assert_select "script[src*='application-']", false

    get root_path
    assert_select "script[src*='application-']"
    assert_select "script[src*='inertia-']", false
  end
end
