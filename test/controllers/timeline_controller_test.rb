require "test_helper"

class TimelineControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    sign_in users(:one)
    Event.create!(title: "Prueba Timeline 1953", event_date: Date.new(1953, 3, 10),
                  region: "Occidental", event_type: "evento", user: users(:two))
    Event.create!(title: "Prueba Timeline 1958", event_date: Date.new(1958, 8, 21),
                  region: "Oriental", event_type: "campana", user: users(:two))
  end

  test "la línea de tiempo devuelve JSON válido con los eventos" do
    get timeline_path
    assert_response :success
    json = response.body[/id="timeline-data">(.*)<\/script>/, 1]
    events = JSON.parse(json)
    assert events.any? { |e| e["content"] == "Prueba Timeline 1953" }
  end

  test "filtra por región y año" do
    get timeline_path, params: { region: "Oriental", year: "1958" }
    assert_response :success
    json = response.body[/id="timeline-data">(.*)<\/script>/, 1]
    events = JSON.parse(json)
    assert events.all? { |e| e["start"].start_with?("1958") }
    assert events.none? { |e| e["content"] == "Prueba Timeline 1953" }
  end

  test "filtra por tipo" do
    get timeline_path, params: { type: "campana" }
    assert_response :success
    json = response.body[/id="timeline-data">(.*)<\/script>/, 1]
    events = JSON.parse(json)
    assert events.all? { |e| e["group"] == "campana" }
  end
end
