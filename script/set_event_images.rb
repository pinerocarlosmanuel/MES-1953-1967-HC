#!/usr/bin/env ruby
# frozen_string_literal: true

# Popula la columna image de events con el nombre del archivo correcto
# Mapeo completo: 42 eventos -> imágenes de Conocimiento/imagenes/

event_image_map = {
  # 1953
  1  => "AsaltoCuartelMoncada.jpeg",
  43 => "AsaltoCuartelCarlosManuelCespedes.jpeg",
  2  => "Alegato 'La Historia me Absolverá'.jpg",
  # 1955
  15 => "AmnistiaSalidadeprision.jpeg",
  3  => "fundacionMovimiento26deJulio.jpeg",
  16 => "ExilioFidelCastroMexico.jpg",
  # 1956
  17 => "ReunionCheGuevaraMexico.jpeg",
  18 => "PartidaGranma.jpeg",
  4  => "DesembarcoGranma.jpeg",
  19 => "alegriaDePio.jpeg",
  # 1957
  20 => "combatePlata.jpeg",
  21 => "EntrevistaFidelconNYT.jpeg",
  22 => "AsaltoPalacioPresidencial.jpg",
  23 => "combateUvero.jpeg",
  24 => "Manifiesto_de_la_sierraMaestra.jpg",
  5  => "MuerteFrankPais.jpeg",
  # 1958
  25 => "creacionRadioRebelde.jpeg",
  26 => "HuelgaGeneralRevolucionaria9Abril.jpg",
  27 => "OfensivaEjercitoSierraMaestra.jpeg",
  28 => "InvasionOccidente.jpg",
  6  => "batallaYaguajay.jpeg",
  29 => "BatallaSantaClara.jpeg",
  # 1959
  7  => "TriunfoDeRevolucion.jpeg",
  45 => "FugaBatista.jpeg",
  30 => "CaravanaLibertad.jpeg",
  31 => "FidelCastroAsumecomoPrimerMinistro.jpeg",
  8  => "LeyReformaAgraria.jpeg",
  33 => "ConstituciondelINRA.jpeg",
  # 1960
  50 => "ExplosionVaporCoubre.jpeg",
  34 => "Nacionalizaciones.jpeg",
  # 1961
  35 => "CAMPANA-ALFABETIZACION.jpg",
  51 => "RupturaRelacionesEEUU.jpeg",
  36 => "BombardeoAeropuertos.jpeg",
  37 => "CaracterSocialistaRevolucion.jpeg",
  9  => "InvasionBahiaCochino.jpeg",
  38 => "CreacionCDR.jpeg",
  # 1962
  39 => "EmbargoEEUU.jpeg",
  10 => "CrisisdeLosMisiles.jpeg",
  40 => "FinDeLaCrisisDeLosMisiles.jpeg",
  # 1963
  41 => "SegundaLeyReformaAgraria.jpeg",
  # 1965
  42 => "CreacionDelPCC.jpeg",
  # 1967
  11 => "MuerteCheuevarra.jpeg",
}

images_dir = Rails.root.join("public", "images")

event_image_map.each do |event_id, filename|
  filepath = images_dir.join(filename)
  unless File.exist?(filepath)
    puts "✗ NOT FOUND: #{filename}"
    next
  end

  event = Event.find_by(id: event_id)
  if event
    event.update_column(:image, filename)
    puts "✓ Event #{event_id} '#{event.title}' → #{filename}"
  else
    puts "✗ Event #{event_id} not found in DB"
  end
end

puts "\nDone! #{event_image_map.size} mappings processed."
