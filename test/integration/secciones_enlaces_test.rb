require "test_helper"

class SeccionesEnlacesTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "visitante ve la página pública Acerca de nosotros" do
    get acerca_path
    assert_response :success
    assert_select "h1", /Misión Rutas Históricas/
    assert_select "a[href='https://www.mes.gob.cu']"
  end

  test "visitante no puede gestionar secciones ni enlaces" do
    get secciones_path
    assert_redirected_to new_user_session_path
    get enlaces_path
    assert_redirected_to new_user_session_path
    assert_no_difference("Seccion.count") do
      post secciones_path, params: { seccion: { clave: "nueva", titulo: "Nueva" } }
    end
    assert_no_difference("Enlace.count") do
      post enlaces_path, params: { enlace: { seccion_id: secciones(:mision).id, titulo: "X", url: "https://x.example" } }
    end
  end

  test "profesor no puede crear enlaces (solo admin)" do
    sign_in users(:two)
    assert_no_difference("Enlace.count") do
      post enlaces_path, params: { enlace: { seccion_id: secciones(:mision).id, titulo: "X", url: "https://x.example" } }
    end
    assert_redirected_to root_path
  end

  test "admin puede listar y crear secciones y enlaces" do
    sign_in users(:admin)

    get secciones_path
    assert_response :success
    get enlaces_path
    assert_response :success

    assert_difference("Seccion.count", 1) do
      post secciones_path, params: { seccion: { clave: "institucional", titulo: "Institucional", cuerpo: "Texto.", orden: 4 } }
    end
    assert_redirected_to seccion_path(Seccion.last)

    assert_difference("Enlace.count", 1) do
      post enlaces_path, params: {
        enlace: { seccion_id: secciones(:mision).id, titulo: "Ollama", url: "https://ollama.com", descripcion: "IA local", orden: 1 }
      }
    end
    assert_redirected_to enlace_path(Enlace.last)
  end

  test "admin puede actualizar y eliminar un enlace" do
    sign_in users(:admin)
    enlace = enlaces(:enlace_referencia)

    get seccion_path(secciones(:estrategia))
    assert_response :success
    get edit_seccion_path(secciones(:estrategia))
    assert_response :success
    get edit_enlace_path(enlace)
    assert_response :success

    patch enlace_path(enlace), params: { enlace: { titulo: "Spanish Revolutions · actualizado" } }
    assert_redirected_to enlace_path(enlace)
    assert_equal "Spanish Revolutions · actualizado", enlace.reload.titulo

    assert_difference("Enlace.count", -1) { delete enlace_path(enlace) }
    assert_redirected_to enlaces_path

    assert_difference("Seccion.count", -1) { delete seccion_path(secciones(:vision)) }
  end
end
