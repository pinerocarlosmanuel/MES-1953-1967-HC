class CineController < ApplicationController
  skip_before_action :authenticate_user!

  # Fase "Explícamelo con tus palabras": gradación por reglas (sin LLM)
  # + pistas escalonadas (máximo 2 repreguntas) + puntos de gamificación.
  def evaluate
    scene = Scene.find_by(id: params[:scene_id])
    return render json: { error: "Escena no encontrada" }, status: :not_found unless scene

    pregunta = scene.pregunta_abierta.presence || {}
    return render json: { error: "Esta escena no tiene pregunta abierta" }, status: :unprocessable_entity if pregunta.blank?

    respuesta = params[:answer].to_s
    usado_pistas = [ params[:used_hints].to_i, (Array(pregunta["pistas"]).size - 1) ].min
    resultado = TeacherGrader.new(respuesta, pregunta).clasificar
    etiqueta = resultado[:etiqueta]

    pista = nil
    if resultado[:pista] == "siguiente" && usado_pistas < Array(pregunta["pistas"]).size
      pista = Array(pregunta["pistas"])[usado_pistas]
    end

    feedback = TeacherGrader::RETRO[etiqueta] || ""
    puntos = 0
    if etiqueta == "correcta" && current_user
      score = GamificationService.new(current_user).award_points("open_question", source: scene)
      puntos = score.points
    end

    render json: {
      etiqueta: etiqueta,
      confianza: resultado[:confianza],
      pista: pista,
      feedback: feedback,
      respuesta_esperada: (etiqueta == "correcta" ? nil : pregunta["respuesta_esperada"]),
      puntos: puntos,
      total_points: (current_user ? GamificationService.new(current_user).total_points : nil)
    }
  end

  # Crea/actualiza la StudyCard de repaso de una escena completada sin nota.
  def repaso
    scene = Scene.find_by(id: params[:scene_id])
    return render json: { error: "Escena no encontrada" }, status: :not_found unless scene
    return render json: { error: "Inicia sesión para llevar tu repaso espaciado" }, status: :unauthorized unless current_user

    card = current_user.study_cards.find_or_initialize_by(scene: scene)
    card.state = "aprendizaje" if card.state.blank?
    card.due = Time.current.to_f if card.due.blank?
    if card.save
      render json: { ok: true, card_id: card.id, due: card.due }
    else
      render json: { error: card.errors.full_messages.join(", ") }, status: :unprocessable_entity
    end
  end

  # Respuesta del mini-quiz de repaso (Mi Progreso): rating FSRS.
  def rate
    return render json: { error: "Inicia sesión para llevar tu repaso espaciado" }, status: :unauthorized unless current_user

    card = current_user.study_cards.find_by(id: params[:card_id])
    return render json: { error: "Tarjeta no encontrada" }, status: :not_found unless card

    rating = params[:rating].to_i
    return render json: { error: "Rating inválido" }, status: :unprocessable_entity unless FsrsService::RATINGS.include?(rating)

    card.fsrs.review(rating)
    card.save!
    render json: {
      ok: true,
      due: card.due,
      interval_days: [ (card.due - Time.current.to_f) / 86_400.0, 1 ].max.round
    }
  end
end
