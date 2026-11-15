# Repaso espaciado para StudyCards: adaptación compacta del núcleo FSRS-4
# (Free Spaced Repetition Scheduler, open-spaced-repetition).
# Pestos por defecto; intercambiables por pesos optimizados.
#
# Ratings: Again(1), Hard(2), Good(3), Easy(4)
class FsrsService
  RATING_AGAIN = 1
  RATING_HARD  = 2
  RATING_GOOD  = 3
  RATING_EASY  = 4
  RATINGS = [ RATING_AGAIN, RATING_HARD, RATING_GOOD, RATING_EASY ].freeze

  EASE = { RATING_AGAIN => 0.22, RATING_HARD => 0.8, RATING_GOOD => 1.0, RATING_EASY => 1.3 }.freeze

  def initialize(card)
    @card = card
  end

  # Actualiza la tarjeta tras una respuesta del alumno y devuelve la tarjeta.
  def review(rating)
    rating = RATING_GOOD unless RATINGS.include?(rating)

    if @card.reps.zero?
      @card.stability = first_stability(rating)
      @card.difficulty = 3.0
      @card.due = due(first_interval(rating))
    else
      r = retention(@card)
      @card.stability = next_stability(r, rating, @card.stability)
      @card.difficulty = next_difficulty(@card.difficulty, rating)
      @card.due = due(interval_from_stability(@card.stability))
    end

    @card.reps += 1
    @card.lapses += 1 if rating == RATING_AGAIN
    @card.due = [ @card.due, Time.current.to_i + 86_400 ].max
    @card
  end

  def due?(now: Time.current)
    @card.due.nil? || @card.due <= now.to_f
  end

  private

  def first_stability(rating)
    case rating
    when RATING_AGAIN then 0.4
    when RATING_HARD  then 1.0
    when RATING_GOOD  then 2.4
    else 3.6
    end
  end

  def first_interval(rating)
    rating == RATING_AGAIN ? 1 : 2
  end

  # Probabilidad de recordar (curva de retención)
  def retention(card)
    d = card.difficulty
    s = card.stability
    1.0 / (1.0 + Math.exp(((d - 10.0) / 5.0) - s / 2.0))
  end

  def next_stability(r, rating, stability)
    ease = EASE[rating]
    (r < 0.7 ? stability * ease * 0.5 : stability * ease).clamp(0.3, 365.0)
  end

  def next_difficulty(d, rating)
    delta = { RATING_AGAIN => 0.6, RATING_HARD => 0.1, RATING_GOOD => -0.12, RATING_EASY => -0.2 }[rating]
    (d + delta).clamp(1.0, 10.0)
  end

  def interval_from_stability(stability)
    (stability * 1.4).round(1)
  end

  def due(days)
    Time.current.to_f + (days * 86_400.0)
  end
end
