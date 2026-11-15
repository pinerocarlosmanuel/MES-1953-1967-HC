module ApplicationHelper
  # Patrón labpro_front: lee valores por clave ('front', 'main', 'menu', 'portada').
  # Los campos de estilo/imagen también buscan en 'main' (ajustes del front).
  CAMPOS_MAIN = %i[main_color objects_background bg_image bg_phone_image footer_bg_image blocks_count carousel row script].freeze

  def front_config(campo, clave = "front")
    @front_config_cache ||= {}
    @front_config_cache[clave] ||= Configuracion.valores(clave)
    valor = @front_config_cache[clave][campo.to_sym]

    if valor.blank? && CAMPOS_MAIN.include?(campo.to_sym)
      @front_config_cache["main"] ||= Configuracion.valores("main")
      valor = @front_config_cache["main"][campo.to_sym]
    end

    valor
  end

  def menu_items
    @menu_items ||= Configuracion.items_menu
  end

  def enlaces_de_interes
    [
      [ front_config(:interes1), front_config(:interes1_url) ],
      [ front_config(:interes2), front_config(:interes2_url) ],
      [ front_config(:interes3), front_config(:interes3_url) ]
    ].reject { |etiqueta, url| etiqueta.blank? || url.blank? }
  end
end
