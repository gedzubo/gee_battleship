require "test_helper"

class HomeTest < ActionDispatch::IntegrationTest
  test "shows the home page with JavaScript built by Vite" do
    get root_path

    assert_response :success
    assert_select "h1", "Sink the other fleet"
    assert_select "script[type=module][src*='/vite-test/']"
  end
end
