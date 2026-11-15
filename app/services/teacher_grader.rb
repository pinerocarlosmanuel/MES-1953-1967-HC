# Gradación determinista (sin LLM) de respuestas abiertas del Cine.
# Puerto a Ruby de `clasificar_lexico` de Enseñanza/server/app.py:
# clasificación por substrings sobre los criterios de la ficha pedagógica.
class TeacherGrader
  FRASES_VAGICAS = [ "no se", "no sé", "no recuerdo", "no me acuerdo", "no lo vi", "no lo se" ].freeze
  FRASES_EVASIVAS = [ "no quiero", "saltar", "pasar", "siguiente", "otra" ].freeze

  RETRO = {
    "vaga" => "Vamos por intento. Piénsalo un momento más y vuelve a decírmelo con tus palabras.",
    "evasiva" => "Sin prisa: en esta clase no se salta. Dime lo que recuerdes de la escena.",
    "incorrecta" => "Casi. Reobserva mentalmente la escena y dame otra versión.",
    "parcial" => "Vas por buen camino. Toma esta pista y completa tu idea.",
    "correcta" => "¡Excelente, Historiador!"
  }.freeze

  def initialize(respuesta, pregunta)
    @r = (respuesta || "").strip.downcase
    @pregunta = pregunta || {}
  end

  def clasificar
    return { etiqueta: "evasiva", confianza: 1.0, pista: "ninguna" } if @r.empty?

    return { etiqueta: "vaga", confianza: 0.9, pista: "siguiente" } if frase_en?(@r, FRASES_VAGICAS)

    if frase_en?(@r, FRASES_EVASIVAS) && @r.size < 15
      return { etiqueta: "evasiva", confianza: 0.9, pista: "ninguna" }
    end

    criterios = Array(@pregunta["criterios"]).map(&:to_s).map(&:downcase)
    aciertos = criterios.count { |c| criterio_cumplido?(c) }

    esperada = (@pregunta["respuesta_esperada"] || "").downcase
    tokens = @r.split.reject { |t| t.size <= 3 }
    solapados = tokens.count { |t| esperada.include?(t) }

    if aciertos >= [ 1, criterios.size - 1 ].max
      { etiqueta: "correcta", confianza: 0.7, pista: "ninguna" }
    elsif aciertos >= 1 || solapados >= 3
      { etiqueta: "parcial", confianza: 0.5, pista: "siguiente" }
    else
      { etiqueta: "incorrecta", confianza: 0.4, pista: "siguiente" }
    end
  end

  private

  def criterio_cumplido?(criterio)
    limpio = criterio.sub("menciona", "").sub("que", "").strip
    palabras = limpio.split.reject { |p| p.size <= 3 }
    return false if palabras.empty?

    presentes = palabras.count { |p| @r.include?(p) }
    presentes.to_f / palabras.size >= 0.4
  end

  def frase_en?(texto, frases)
    frases.any? { |f| texto.include?(f) }
  end
end
