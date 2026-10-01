#!/usr/bin/env ruby
# Sincroniza escenas de Cine Histórico (scenes_data.json) al modelo Event
# Uso: rails runner db/import_scenes_to_events.rb

require "json"

def norm(t)
  t.to_s.downcase
    .gsub(/[áàäâ]/, "a")
    .gsub(/[éèëê]/, "e")
    .gsub(/[íìïî]/, "i")
    .gsub(/[óòöô]/, "o")
    .gsub(/[úùüû]/, "u")
    .gsub(/ñ/, "n")
    .gsub(/[^a-z0-9 ]/, " ")
    .gsub(/\s+/, " ")
    .strip
end

def map_event_type(environment_type)
  case environment_type
  when "ciudad", "palacio", "plaza", "escuela", "refugio"
    "evento"
  when "moncada", "fortaleza", "sierra", "playa", "bosque", "campamento", "campo"
    "combate"
  when "internacional", "mar"
    "action"
  else
    "otro"
  end
end

def build_significance(scene)
  parts = []
  parts << scene["objetivo"] if scene["objetivo"].present?
  parts << scene["script"]["intro"] if scene["script"]&.dig("intro").present?
  parts.compact.join(" ").presence || scene["narrative"][0..300]
end

puts "=== Importando escenas de Cine Histórico a Eventos ==="

admin = User.find_by(email: "admin@rutas.org")
unless admin
  puts "❌ Usuario admin no encontrado. Ejecuta seeds primero."
  exit 1
end

scenes_json = JSON.parse(File.read(Rails.root.join("db", "scenes_data.json")))
puts "Escenas en JSON: #{scenes_json.length}"

imported = 0
skipped = 0
errors = 0

scenes_json.each do |sd|
  title = sd["title"]
  event_date = sd["event_date"]
  region = sd["region"]

  # Buscar duplicado por título normalizado + fecha
  existing = Event.where("DATE(event_date) = ?", event_date)
                  .find { |e| norm(e.title) == norm(title) }

  if existing
    puts "  ⏭  #{event_date} | #{region} | #{title} (ya existe como '#{existing.title}')"
    skipped += 1
    next
  end

  event = Event.new(
    title: title,
    description: sd["narrative"],
    event_date: event_date,
    event_date_end: nil,
    region: region,
    event_type: map_event_type(sd["environment_type"]),
    significance: build_significance(sd),
    user: admin
  )

  if event.save
    puts "  ✅ #{event_date} | #{region} | #{title}"
    imported += 1
  else
    puts "  ❌ #{event_date} | #{region} | #{title} - #{event.errors.full_messages.join(", ")}"
    errors += 1
  end
end

puts "\n=== Resumen ==="
puts "Importados: #{imported}"
puts "Omitidos (duplicados): #{skipped}"
puts "Errores: #{errors}"
puts "Total eventos en BD: #{Event.count}"