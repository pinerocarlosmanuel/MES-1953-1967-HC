require "test_helper"

class EventsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @event = Event.create!(
      title: "Asalto al Moncada",
      description: "Ataque al cuartel",
      event_date: Date.new(1953, 7, 26),
      region: "Oriental",
      event_type: "action",
      user: users(:two)
    )
  end

  test "estudiante puede ver el índice y el detalle" do
    sign_in users(:one)
    get events_path
    assert_response :success
    get event_path(@event)
    assert_response :success
  end

  test "estudiante no puede acceder a nuevo ni crear" do
    sign_in users(:one)
    get new_event_path
    assert_redirected_to root_path

    assert_no_difference("Event.count") do
      post events_path, params: {
        event: { title: "Nuevo", event_date: "1953-01-01", region: "Occidental", event_type: "evento" }
      }
    end
    assert_redirected_to root_path
  end

  test "estudiante no puede editar, actualizar ni eliminar" do
    sign_in users(:one)
    get edit_event_path(@event)
    assert_redirected_to root_path

    patch event_path(@event), params: { event: { title: "Cambiado" } }
    assert_redirected_to root_path
    assert_equal "Asalto al Moncada", @event.reload.title

    delete event_path(@event)
    assert_redirected_to root_path
    assert Event.exists?(@event.id)
  end

  test "profesor puede crear un evento" do
    sign_in users(:two)
    get new_event_path
    assert_response :success

    assert_difference("Event.count", 1) do
      post events_path, params: {
        event: { title: "Girón", description: "Invasión", event_date: "1961-04-17",
                 region: "Occidental", event_type: "action" }
      }
    end
    assert_redirected_to event_path(Event.order(:id).last)
  end

  test "profesor puede actualizar y eliminar" do
    sign_in users(:two)
    patch event_path(@event), params: { event: { title: "Moncada 1953" } }
    assert_redirected_to event_path(@event)
    assert_equal "Moncada 1953", @event.reload.title

    delete event_path(@event)
    assert_redirected_to events_path
    assert_not Event.exists?(@event.id)
  end

  test "usuario anónimo es redirigido al login" do
    get events_path
    assert_redirected_to new_user_session_path
  end
end
