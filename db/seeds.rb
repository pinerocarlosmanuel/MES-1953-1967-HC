puts "=== Cargando seeds ==="

admin = User.find_or_create_by!(email: "admin@rutas.org") do |u|
  u.password = "admin123"
  u.first_name = "Admin"
  u.last_name = "Sistema"
  u.role = :admin
end
puts "  Admin: #{admin.email} / admin123"

teacher = User.find_or_create_by!(email: "profesor@rutas.org") do |u|
  u.password = "profesor123"
  u.first_name = "Carlos"
  u.last_name = "Martínez"
  u.role = :teacher
end
puts "  Teacher: #{teacher.email} / profesor123"
puts "\n=== Cine histórico inmersivo (recorridos) ==="
admin_user = User.find_by(email: "admin@rutas.org")
if admin_user
  route = Route.find_or_create_by!(name: "Cuba 1953-1967: cine histórico inmersivo", user: admin_user) do |r|
    r.description = "Recorrido cinematográfico en primera persona por los grandes sucesos de la Revolución Cubana, desde el golpe de Batista hasta la caída del Che. Narración, entornos 3D y preguntas al final de cada suceso."
    r.region = "Occidental"
  end

  scenes_json = JSON.parse(File.read(Rails.root.join("db", "scenes_data.json")))
  scenes_json.each do |sd|
    scene = Scene.find_or_initialize_by(route: route, title: sd["title"])
    scene.assign_attributes(
      chapter: sd["chapter"],
      event_date: sd["event_date"],
      region: sd["region"],
      latitude: sd["latitude"],
      longitude: sd["longitude"],
      narrative: sd["narrative"],
      environment_type: sd["environment_type"],
      script: sd["script"],
      questions: sd["questions"],
      objetivo: sd["objetivo"],
      pregunta_abierta: sd["pregunta_abierta"] || {},
      position: sd["position"]
    )
    scene.save!
  end
  puts "  Recorrido: #{route.name}"
  puts "  #{route.scenes.count} escenas"
else
  puts "  [SKIP] Usuario admin no encontrado, ejecutar seeds de usuarios primero"
end

puts "\n=== Ruta RA La Habana revolucionaria (marcadores) ==="
if admin_user
  ar_route = Route.find_or_create_by!(name: "La Habana revolucionaria (RA)", user: admin_user) do |r|
    r.description = "Recorrido de realidad aumentada por 10 lugares históricos de La Habana (1953-1967). Cada punto tiene un marcador imprimible o ubicación GPS."
    r.region = "Occidental"
  end

  ar_points = [
    { name: "Museo de la Revolución", description: "Palacio Presidencial: asalto del 13 de marzo de 1957.", latitude: 23.1415, longitude: -82.3573, marker: { marker_id: 0 } },
    { name: "Universidad de La Habana", description: "FEU, juventud revolucionaria y protestas estudiantiles.", latitude: 23.1330, longitude: -82.3826, marker: { marker_id: 1 } },
    { name: "Plaza de la Revolución", description: "Discurso del 1 de mayo y concentraciones del pueblo.", latitude: 23.1252, longitude: -82.3874, marker: { marker_id: 2 } },
    { name: "Estadio Latinoamericano", description: "Pascuas sangrientas de 1956: huelga deportiva reprimida.", latitude: 23.1241, longitude: -82.3916, marker: { marker_id: 3 } },
    { name: "Malecón habanero", description: "Entrada de la Caravana de la Libertad el 8 de enero de 1959.", latitude: 23.1420, longitude: -82.3517, marker: { marker_id: 4 } },
    { name: "Puerto de La Habana", description: "Explosión del buque La Coubre el 4 de marzo de 1960.", latitude: 23.1380, longitude: -82.3480, marker: { marker_id: 5 } },
    { name: "Fortaleza de La Cabaña", description: "Base del Che y tribunales revolucionarios de 1959.", latitude: 23.1458, longitude: -82.3498, marker: { marker_id: 6 } },
    { name: "Aeropuerto José Martí", description: "Arribo de la Caravana de la Libertad desde Santiago.", latitude: 22.9891, longitude: -82.4092, marker: { marker_id: 7 } },
    { name: "Cine Radiocentro (23 y 12)", description: "Bombardeo del 13 de abril de 1961, preludio de Girón.", latitude: 23.1270, longitude: -82.4020, marker: { pattern: "hiro" } },
    { name: "Casa del Che en el Vedado", description: "Calle 11 #1004: hogar del Che en los años 60.", latitude: 23.1350, longitude: -82.4000, marker: { pattern: "kanji" } }
  ]

  ar_points.each_with_index do |pd, idx|
    RoutePoint.find_or_create_by!(route: ar_route, position: idx + 1) do |p|
      p.name = pd[:name]
      p.description = pd[:description]
      p.latitude = pd[:latitude]
      p.longitude = pd[:longitude]
      p.ar_content = pd[:marker]
    end
  end
  puts "  Ruta RA: #{ar_route.name}"
  puts "  #{ar_route.route_points.count} puntos con marcador"
else
  puts "  [SKIP] Usuario admin no encontrado"
end

puts "\n=== Seeds cargados exitosamente ==="
puts "  #{User.count} usuarios"
puts "  #{Event.count} eventos"
puts "  #{Badge.count} insignias"
puts "  #{Challenge.count} desafíos"
