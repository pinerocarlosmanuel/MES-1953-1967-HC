require "test_helper"

class ConceptMapsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @map = ConceptMap.create!(
      title: "Mapa de la Revolución",
      nodes: [ { "id" => "n1", "label" => "Fidel" } ],
      edges: [],
      user: users(:two)
    )
  end

  test "estudiante puede ver el índice y el detalle" do
    sign_in users(:one)
    get concept_maps_path
    assert_response :success
    get concept_map_path(@map)
    assert_response :success
  end

  test "estudiante no puede crear mapas" do
    sign_in users(:one)
    get new_concept_map_path
    assert_redirected_to root_path

    assert_no_difference("ConceptMap.count") do
      post concept_maps_path, params: { concept_map: { title: "Nuevo" } }
    end
    assert_redirected_to root_path
  end

  test "estudiante no puede editar ni eliminar" do
    sign_in users(:one)
    get edit_concept_map_path(@map)
    assert_redirected_to root_path

    patch concept_map_path(@map), params: { concept_map: { title: "Cambiado" } }
    assert_redirected_to root_path
    assert_equal "Mapa de la Revolución", @map.reload.title

    delete concept_map_path(@map)
    assert_redirected_to root_path
    assert ConceptMap.exists?(@map.id)
  end

  test "profesor puede crear un mapa" do
    sign_in users(:two)
    get new_concept_map_path
    assert_response :success

    assert_difference("ConceptMap.count", 1) do
      post concept_maps_path, params: {
        concept_map: { title: "Mapa de Girón", nodes: [].to_json, edges: [].to_json }
      }
    end
    assert_redirected_to concept_map_path(ConceptMap.order(:id).last)
  end
end
