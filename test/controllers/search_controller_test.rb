require "test_helper"

class SearchControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    sign_in users(:one)
    @event = Event.create!(
      title: "Asalto al Cuartel Moncada",
      description: "Ataque al cuartel de Santiago de Cuba",
      event_date: Date.new(1953, 7, 26),
      region: "Oriental",
      event_type: "action",
      user: users(:two)
    )
  end

  test "busca en eventos" do
    get search_path, params: { q: "moncada" }
    assert_response :success
    assert_match "Asalto al Cuartel Moncada", response.body
  end

  test "sin resultados muestra aviso" do
    get search_path, params: { q: "zzzsinresultados" }
    assert_response :success
    assert_match "Sin resultados", response.body
  end

  test "con q vacío no rompe" do
    get search_path
    assert_response :success
  end
end
