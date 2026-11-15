class Configuracion < ApplicationRecord
  self.table_name = "configuraciones"

  # Patrón del plugin labpro_front/labpro_settings: un ajuste por clave
  # con su valor como Hash. Cada clave es un singleton.
  CLAVES = %w[front main menu portada].freeze
  CLAVE_FRONT = "front"
  CLAVE_MAIN = "main"
  CLAVE_MENU = "menu"
  CLAVE_PORTADA = "portada"

  VALORES_DEFECTO = {
    "front" => {
      "empresa"     => "Rutas Históricas de Cuba 1953-1967",
      "organismo"   => "Ministerio de Educación Superior (MES)",
      "proyecto"    => "Proyecto Educativo",
      "slogan"      => "Proyecto Educativo",
      "tagline"     => "Cine inmersivo, mapas y gamificación para enseñar la Revolución Cubana (1953-1967).",
      "footer"      => "Rutas Históricas de Cuba 1953-1967 es un proyecto educativo con cine inmersivo, narración " \
                       "por voz (Piper TTS), mapas 3D y gamificación. Contenido elaborado a partir del libro de " \
                       "Historia de Cuba (10mo grado).",
      "email"       => "contacto@rutas.org",
      "telefono"    => "+53 7000 0000",
      "direccion"   => "La Habana, Cuba",
      "facebook"    => "https://facebook.com/",
      "twitter"     => "https://twitter.com/",
      "youtube"     => "https://youtube.com/",
      "instagram"   => "https://instagram.com/",
      "interes1"    => "Sitio institucional MES",
      "interes1_url" => "https://www.mes.gob.cu",
      "interes2"    => "Piper TTS (narración por voz)",
      "interes2_url" => "https://github.com/rhasspy/piper",
      "interes3"    => "",
      "interes3_url" => "",
      "logo"        => ""
    },
    "main" => {
      "logo"              => "",
      "bg_image"          => "",
      "bg_phone_image"    => "",
      "footer_bg_image"   => "",
      "carousel"          => "0",
      "row"               => "1",
      "blocks_count"      => "5",
      "main_color"        => "#0033A0",
      "objects_background" => "#002266",
      "script"            => ""
    },
    "menu" => {
      "menu_logo" => "",
      "items" => [
        { "label" => "Inicio", "url" => "/" },
        { "label" => "Acerca de nosotros", "url" => "/acerca" },
        { "label" => "Cine Histórico", "url" => "/recorridos" },
        { "label" => "Eventos", "url" => "/events" },
        { "label" => "Línea de Tiempo", "url" => "/timeline" },
        { "label" => "Rutas", "url" => "/routes" },
        { "label" => "Mapas Conceptuales", "url" => "/concept_maps" },
        { "label" => "Progreso", "url" => "/gamification" },
        { "label" => "Recursos", "url" => "/resources" }
      ]
    },
    "portada" => {
      "titulo"           => "Rutas Históricas de Cuba 1953-1967",
      "subtitulo"        => "Cine inmersivo · Mapas 3D · Gamificación",
      "descripcion"      => "Un viaje educativo por la Revolución Cubana (1953-1967) con cine inmersivo, " \
                            "narración por voz, mapas 3D y gamificación, elaborado a partir del libro de " \
                            "Historia de Cuba (10mo grado).",
      "cta_label"        => "Entrar al cine histórico",
      "cta_url"          => "/recorridos",
      "mostrar_carrusel" => "1",
      "imagen_fondo"     => ""
    }
  }.freeze

  validates :clave, presence: true, uniqueness: true

  # Alias de compatibilidad: clave única 'front'
  def self.front
    reg(CLAVE_FRONT)
  end

  def self.valores_front
    valores(CLAVE_FRONT)
  end

  # Devuelve el registro (creado en memoria si falta) para una clave.
  def self.reg(clave)
    find_or_initialize_by(clave: clave)
  end

  # Valores efectivos de una clave: defectos + lo persistido (Hash).
  def self.valores(clave)
    base = VALORES_DEFECTO.fetch(clave, {})
    registro = reg(clave)
    return base.deep_symbolize_keys unless registro.persisted?

    merge = registro.valor.is_a?(Hash) ? registro.valor : {}
    base.merge(merge).deep_symbolize_keys
  end

  # Lista de elementos del menú (etiqueta + url) derivada de la configuración.
  def self.items_menu
    items = valores(CLAVE_MENU)[:items]
    items = items.is_a?(Array) ? items : []
    normalizados = items.filter_map do |item|
      if item.respond_to?(:with_indifferent_access)
        item = item.with_indifferent_access
        label = item[:label].to_s.strip
        label = item["label"].to_s.strip if label.empty?
      else
        label = (item[:label] || item["label"]).to_s.strip
      end
      next if label.blank?

      { label: label, url: (item[:url] || item["url"]).to_s }
    end
    normalizados.presence || VALORES_DEFECTO.fetch("menu")["items"].map { |i| { label: i["label"], url: i["url"] } }
  end
end
