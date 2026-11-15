# frozen_string_literal: true

# Script to attach images to events
# Run with: bin/rails runner script/attach_event_images.rb

event_image_map = {
  # Event title (or partial match) => image filename
  "Asalto al Cuartel Moncada" => "AsaltoCuartelMoncada.jpeg",
  "Asalto al Cuartel Carlos Manuel de Céspedes" => "AsaltoCuartelCarlosManuelCespedes.jpeg",
  "Alegato 'La Historia me Absolverá'" => "Alegato 'La Historia me Absolverá'.jpg",
  "Amnistía y salida de prisión" => "AmnistiaSalidadeprision.jpeg",
  "Fundación del Movimiento 26 de Julio" => "fundacionMovimiento26deJulio.jpeg",
  "Exilio de Fidel Castro a México" => "ExilioFidelCastroMexico.jpg",
  "Reunión con el Che Guevara" => "ReunionCheGuevaraMexico.jpeg",
  "Partida del Granma" => "PartidaGranma.jpeg",
  "Desembarco del Granma" => "DesembarcoGranma.jpeg",
  "Combate de Alegría de Pío" => "alegriaDePio.jpeg",
  "Combate de La Plata" => "combatePlata.jpeg",
  "Entrevista de Fidel con el NYT" => "EntrevistaFidelconNYT.jpeg",
  "Ataque al Palacio Presidencial" => "AsaltoPalacioPresidencial.jpg",
  "Combate de El Uvero" => "combateUvero.jpeg",
  "Manifiesto de la Sierra Maestra" => "Manifiesto_de_la_sierraMaestra.jpg",
  "Asesinato de Frank País" => "MuerteFrankPais.jpeg",
  "Creación de Radio Rebelde" => "creacionRadioRebelde.jpeg",
  "Huelga General Revolucionaria" => "HuelgaGeneralRevolucionaria9Abril.jpg",
  "Ofensiva del Ejército en Sierra Maestra" => "OfensivaEjercitoSierraMaestra.jpeg",
  "Invasión a Occidente" => "InvasionOccidente.jpg",
  "Batalla de Yaguajay" => "batallaYaguajay.jpeg",
  "Batalla de Santa Clara" => "BatallaSantaClara.jpeg",
  "Triunfo de la Revolución" => "CAMPANA-ALFABETIZACION.jpg",
  "Fuga de Batista y toma de La Habana" => "Fuga de Batista y toma de La Habana",
  "Caravana de la Libertad" => "Caravana de la Libertad",
  "Fidel Castro asume como Primer Ministro" => "Fidel Castro asume como Primer Ministro",
  "Ley de Reforma Agraria" => "Ley de Reforma Agraria",
  "Constitución del INRA" => "Constitución del INRA",
  "Explosión del vapor La Coubre" => "Explosión del vapor La Coubre",
  "Nacionalizaciones" => "Nacionalizaciones",
  "Campaña Nacional de Alfabetización" => "CAMPANA-ALFABETIZACION.jpg",
  "Ruptura de relaciones con Estados Unidos" => "Ruptura de relaciones con Estados Unidos",
  "Bombardeo a aeropuertos" => "Bombardeo a aeropuertos",
  "Carácter socialista de la Revolución" => "Carácter socialista de la Revolución",
  "Invasión de Bahía de Cochinos" => "Invasión de Bahía de Cochinos",
  "Creación de los CDR" => "Creación de los CDR",
  "Embargo de EE.UU." => "Embargo de EE.UU.",
  "Crisis de los Misiles" => "Crisis de los Misiles",
  "Fin de la Crisis de los Misiles" => "Fin de la Crisis de los Misiles",
  "Segunda Ley de Reforma Agraria" => "Segunda Ley de Reforma Agraria",
  "Creación del Partido Comunista de Cuba" => "Creación del Partido Comunista de Cuba",
  "Muerte del Che Guevara" => "Muerte del Che Guevara",
}

images_dir = Rails.root.join("public", "images")

Event.find_each do |event|
  filename = event_image_map[event.title]
  next unless filename

  filepath = images_dir.join(filename)
  if File.exist?(filepath)
    event.image.attach(io: File.open(filepath), filename: filename, content_type: "image/jpeg")
    puts "✓ Attached #{filename} to '#{event.title}'"
  else
    puts "✗ File not found: #{filename} for '#{event.title}'"
  end
end

puts "\nDone!"