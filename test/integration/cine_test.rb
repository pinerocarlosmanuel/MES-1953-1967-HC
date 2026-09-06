require "test_helper"

class CineTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    sign_in users(:one)
    @scene = scenes(:one)
  end

  test "evaluate clasifica una respuesta correcta y otorga puntos" do
    post cine_evaluate_path, params: {
      scene_id: @scene.id,
      answer: "fue un fracaso militar pero un triunfo político: los sobrevivientes crearon el movimiento 26 de julio"
    }, as: :json

    body = response.parsed_body
    assert_response :success
    assert_equal "correcta", body["etiqueta"]
    assert_equal 5, body["puntos"]
  end

  test "evaluate devuelve vaga para respuestas evasivas y pista para parcial" do
    post cine_evaluate_path, params: { scene_id: @scene.id, answer: "no me acuerdo" }, as: :json
    assert_equal "vaga", response.parsed_body["etiqueta"]
    assert_equal "Recuerda qué pasó con los sobrevivientes.", response.parsed_body["pista"]

    post cine_evaluate_path, params: { scene_id: @scene.id, answer: "porque el fracaso militar despertó la conciencia" }, as: :json
    body = response.parsed_body
    assert_equal "parcial", body["etiqueta"]
    assert_equal "Recuerda qué pasó con los sobrevivientes.", body["pista"]
  end

  test "repaso crea una StudyCard y rate actualiza el intervalo" do
    assert_difference "StudyCard.count", 1 do
      post cine_repaso_path, params: { scene_id: @scene.id }, as: :json
    end
    card = StudyCard.last
    assert_equal @scene, card.scene

    post cine_rate_path, params: { card_id: card.id, rating: 3 }, as: :json
    body = response.parsed_body
    assert_response :success
    assert_equal true, body["ok"]
    assert card.reload.reps, 1
  end

  test "rate exige sesión iniciada" do
    sign_out users(:one)
    post cine_rate_path, params: { card_id: 1, rating: 3 }, as: :json
    assert_response :unauthorized
  end
end
