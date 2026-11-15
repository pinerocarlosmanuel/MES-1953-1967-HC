require "test_helper"

class ConfiguracionesTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "visitante no puede acceder a la configuración" do
    get configuraciones_path
    assert_redirected_to new_user_session_path
  end

  test "profesor no puede acceder a la configuración" do
    sign_in users(:two)
    get configuraciones_path
    assert_redirected_to root_path
  end

  test "admin ve las pestañas y los campos de cada sección" do
    sign_in users(:admin)

    get configuraciones_path(seccion: "portada")
    assert_response :success
    assert_select "input[name='configuracion[valor][titulo]']"
    assert_select "input[name='configuracion[valor][cta_label]']"

    get configuraciones_path(seccion: "front")
    assert_response :success
    assert_select "input[name='configuracion[valor][empresa]']"
    assert_select "input[name='configuracion[valor][email]']"
    assert_select "input[name='configuracion[valor][facebook]']"
    assert_select "input[name='configuracion[valor][interes1]']"

    get configuraciones_path(seccion: "ajustes")
    assert_response :success
    assert_select "input[name='configuracion[valor][main_color]']"

    get configuraciones_path(seccion: "menu")
    assert_response :success
    assert_select "input[name='configuracion[valor][items][][label]']"

    get configuraciones_path(seccion: "acerca")
    assert_response :success
    assert_select "h2", /Acerca de nosotros/
  end

  test "admin actualiza la portada y el home la refleja cuando el carrusel está apagado" do
    sign_in users(:admin)
    patch configuraciones_path, params: {
      configuracion: {
        clave: "portada",
        valor: { titulo: "Rutas de prueba", descripcion: "Descripción desde configuración", mostrar_carrusel: "0" }
      }
    }
    assert_redirected_to configuraciones_path(seccion: "portada")

    configuracion = Configuracion.find_by!(clave: "portada")
    assert_equal "Rutas de prueba", configuracion.valor["titulo"]

    get root_path
    assert_response :success
    assert_select ".hero-config h1", /Rutas de prueba/
    assert_select ".hero-config .hero-desc", /Descripción desde configuración/
  end

  test "admin actualiza la configuración general y el pie la refleja" do
    sign_in users(:admin)
    patch configuraciones_path, params: {
      configuracion: { clave: "front", valor: { "empresa" => "Rutas Históricas MES", "slogan" => "Proyecto para la Historia de Cuba" } }
    }
    assert_redirected_to configuraciones_path(seccion: "front")

    configuracion = Configuracion.find_by!(clave: Configuracion::CLAVE_FRONT)
    assert_equal "Rutas Históricas MES", configuracion.valor["empresa"]

    get root_path
    assert_response :success
    assert_select ".app-footer .copyright", /Rutas Históricas MES/
    assert_select ".app-footer .copyright", /Proyecto para la Historia de Cuba/
  end

  test "admin ve las pestañas de gestión (usuarios, secciones, enlaces)" do
    sign_in users(:admin)
    get configuraciones_path
    assert_response :success
    assert_select "ul.nav-tabs a[href='#{configuraciones_path(seccion: "portada")}']"
    assert_select "ul.nav-tabs a[href='#{configuraciones_path(seccion: "usuarios")}']"
    assert_select "ul.nav-tabs a[href='#{configuraciones_path(seccion: "secciones")}']"
    assert_select "ul.nav-tabs a[href='#{configuraciones_path(seccion: "enlaces")}']"

    get configuraciones_path(seccion: "secciones")
    assert_response :success
    seccion = Seccion.order(:orden, :clave).first
    assert_select "a[href='#{edit_seccion_path(seccion)}']"

    get configuraciones_path(seccion: "enlaces")
    assert_response :success

    get configuraciones_path(seccion: "usuarios")
    assert_response :success
    assert_select "form[action='#{configuraciones_usuarios_path}']"
  end

  test "admin crea usuarios desde la pestaña Usuarios" do
    sign_in users(:admin)
    assert_difference("User.count", 1) do
      post configuraciones_usuarios_path, params: {
        user: { email: "nuevo@test.com", first_name: "Nuevo", last_name: "Usuario", role: "teacher",
                password: "secret123", password_confirmation: "secret123" }
      }
    end
    assert_redirected_to configuraciones_path(seccion: "usuarios")

    usuario = User.find_by!(email: "nuevo@test.com")
    assert_equal "teacher", usuario.role
  end

  test "admin cambia el rol de un usuario" do
    sign_in users(:admin)
    patch configuracion_usuario_path(users(:two)), params: { user: { role: "admin" } }
    assert_redirected_to configuraciones_path(seccion: "usuarios")
    assert_equal "admin", users(:two).reload.role
  end

  test "admin elimina a otro usuario pero no a sí mismo" do
    sign_in users(:admin)
    assert_difference("User.count", -1) do
      delete configuracion_usuario_path(users(:two))
    end
    assert_redirected_to configuraciones_path(seccion: "usuarios")

    delete configuracion_usuario_path(users(:admin))
    assert User.exists?(users(:admin).id)
  end

  test "admin modifica el menú y la navegación principal lo refleja" do
    sign_in users(:admin)
    patch configuraciones_path, params: {
      configuracion: {
        clave: "menu",
        valor: {
          menu_logo: "",
          items: [
            { label: "Inicio", url: "/" },
            { label: "Nueva sección", url: "/nueva" }
          ]
        }
      }
    }
    assert_redirected_to configuraciones_path(seccion: "menu")

    get root_path
    assert_response :success
    assert_select ".app-mainmenu a[href='/nueva']", text: "Nueva sección"
    assert_select ".app-mainmenu a[href='/recorridos']", count: 0
  end
end
