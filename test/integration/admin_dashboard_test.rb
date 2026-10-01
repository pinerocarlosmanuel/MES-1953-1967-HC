require "test_helper"

class AdminDashboardTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "visitante no puede acceder al panel de administración" do
    get admin_root_path
    assert_redirected_to new_user_session_path
  end

  test "profesor no puede acceder al panel de administración" do
    sign_in users(:two)
    get admin_root_path
    assert_redirected_to root_path
  end

  test "el panel de administración lleva directamente al hub de pestañas" do
    sign_in users(:admin)

    get admin_root_path
    assert_redirected_to configuraciones_path
    follow_redirect!
    assert_response :success
    assert_select "h1", /Configuración del sitio/
    assert_select "ul.nav-tabs a", text: "Usuarios"
    assert_select "ul.nav-tabs a", text: "Secciones"
    assert_select "ul.nav-tabs a", text: "Enlaces"
  end
end
