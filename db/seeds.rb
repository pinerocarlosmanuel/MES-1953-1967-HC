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

puts "\n=== Secciones institucionales (Acerca de nosotros) ==="
subtitle = "Transformación Digital en la Educación de la Historia de Cuba"
secciones = [
  {
    clave: "mision", titulo: "Misión Rutas Históricas", orden: 1,
    cuerpo: "Fomentar el estudio vivo de la historia de Cuba (1953–1967) mediante una plataforma digital interactiva que integra cine inmersivo, realidad aumentada, mapas conceptuales y gamificación, permitiendo a estudiantes y docentes revivir los hechos históricos en primera persona.\n\nTransformar el aprendizaje memorístico en una experiencia vivencial y evaluada, combinando tecnología accesible con rigor académico, para formar ciudadanos críticos que comprendan y valoren el legado revolucionario."
  },
  {
    clave: "vision", titulo: "Visión Rutas Históricas", orden: 2,
    cuerpo: "Ser la herramienta educativa de referencia en Cuba y Latinoamérica para la enseñanza de la historia nacional, combinando tecnología accesible con rigor académico.\n\nFormar ciudadanos críticos que comprendan y valoren el legado revolucionario, ofreciendo soluciones accesibles, confiables y centradas en las personas a través del cine inmersivo, la realidad aumentada y la gamificación educativa."
  },
  {
    clave: "estrategia", titulo: "Estrategia de Rutas Históricas", orden: 3,
    cuerpo: "Desarrollar una plataforma web progresiva, multidispositivo y offline-capable que escalone su evolución en 5 fases:\n\n<ul><li><strong>Fase 1 – Cine Inmersivo:</strong> 60 escenas históricas con narración por voz (Piper TTS), ilustraciones 2D, personajes reales y evaluación gamificada con puntos e insignias.</li><li><strong>Fase 2 – Recursos Didácticos:</strong> Línea del tiempo interactiva, mapa conceptual con Cytoscape.js, recursos descargables y guías para docentes.</li><li><strong>Fase 3 – Realidad Aumentada:</strong> Marcadores imprimibles y modo GPS con AR.js sobre ubicaciones reales de La Habana.</li><li><strong>Fase 4 – Chat con IA:</strong> Diálogos contextuales con figuras históricas mediante inteligencia artificial.</li><li><strong>Fase 5 – Comunidad:</strong> Red docente, exportación de contenidos, escalabilidad y evaluación colaborativa.</li></ul>"
  }
]
secciones.each do |datos|
  s = Seccion.find_or_create_by!(clave: datos[:clave]) do |nueva|
    nueva.titulo = datos[:titulo]
    nueva.subtitulo = subtitle
    nueva.cuerpo = datos[:cuerpo]
    nueva.orden = datos[:orden]
  end
  puts "  Sección: #{s.titulo} (#{s.clave})"
end

enlaces_placeholder = [
  [ "mision", "Sitio institucional MES", "https://www.mes.gob.cu",
    "Ministerio de Educación Superior (MES)." ],
  [ "estrategia", "Spanish Revolutions", "https://spanishrevolutions.com",
    "Plataforma de referencia del proyecto (placeholder)." ]
]
enlaces_placeholder.each do |clave, titulo, url, descripcion|
  seccion = Seccion.find_by!(clave: clave)
  Enlace.find_or_create_by!(seccion: seccion, url: url) do |e|
    e.titulo = titulo
    e.descripcion = descripcion
  end
end
puts "  #{Enlace.count} enlaces"

puts "\n=== Configuración general del sitio ==="
Configuracion::CLAVES.each do |clave|
  Configuracion.find_or_create_by!(clave: clave) do |c|
    c.valor = Configuracion::VALORES_DEFECTO.fetch(clave)
  end
end
puts "  Configuraciones: #{Configuracion.count} (#{Configuracion::CLAVES.join(', ')})"

puts "\n=== Seeds cargados exitosamente ==="
puts "  #{User.count} usuarios"
puts "  #{Event.count} eventos"
puts "  #{Badge.count} insignias"
puts "  #{Challenge.count} desafíos"
