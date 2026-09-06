require "test_helper"

class Admin::UsersControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = users(:admin)
    @teacher = users(:two)
    @student = users(:one)
  end

  test "admin ve el panel con estadísticas" do
    sign_in @admin
    get admin_users_path
    assert_response :success
    assert_match "Usuarios", response.body
  end

  test "admin crea un usuario con rol" do
    sign_in @admin
    assert_difference("User.count", 1) do
      post admin_users_path, params: {
        user: { email: "nuevo@test.org", first_name: "Nuevo", last_name: "Docente",
                role: "teacher", password: "nuevo123", password_confirmation: "nuevo123" }
      }
    end
    assert_redirected_to admin_users_path
    assert_equal "teacher", User.find_by(email: "nuevo@test.org").role
  end

  test "admin cambia el rol sin tocar la contraseña" do
    sign_in @admin
    patch admin_user_path(@student), params: { user: { role: "teacher" } }
    assert_redirected_to admin_users_path
    @student.reload
    assert_equal "teacher", @student.role
  end

  test "admin elimina un usuario que no sea el mismo" do
    sign_in @admin
    assert_difference("User.count", -1) do
      delete admin_user_path(@student)
    end
    assert_redirected_to admin_users_path
  end

  test "admin no puede eliminarse a sí mismo" do
    sign_in @admin
    assert_no_difference("User.count") do
      delete admin_user_path(@admin)
    end
    assert_redirected_to admin_users_path
  end

  test "profesor y estudiante no acceden al panel" do
    sign_in @teacher
    get admin_users_path
    assert_redirected_to root_path

    sign_in @student
    get admin_users_path
    assert_redirected_to root_path
  end
end
