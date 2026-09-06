class GamificationService
  def initialize(user)
    @user = user
  end

  def award_points(action_type, source: nil)
    points = Score::ACTION_POINTS[action_type] || 1
    score = @user.scores.create!(
      points: points,
      action_type: action_type,
      source_type: source&.class&.name,
      source_id: source&.id
    )
    check_badges!
    score
  end

  def total_points
    Score.total_for(@user)
  end

  def level
    pts = total_points
    case pts
    when 0..10 then 1
    when 11..30 then 2
    when 31..60 then 3
    when 61..100 then 4
    when 101..200 then 5
    else (pts / 50).floor + 1
    end
  end

  def points_to_next_level
    current = total_points
    next_threshold = case level
    when 1 then 11
    when 2 then 31
    when 3 then 61
    when 4 then 101
    when 5 then 201
    else (level * 50) + 1
    end
    [ next_threshold - current, 0 ].max
  end

  def badges
    @user.badges
  end

  def active_challenges
    Challenge.active.map do |challenge|
      uc = @user.user_challenges.find_or_create_by!(challenge: challenge) do |c|
        c.progress = 0
      end
      { challenge: challenge, user_challenge: uc }
    end
  end

  private

  def check_badges!
    pts = total_points

    badge_definitions = [
      { name: "Primeros Pasos", icon: "star", criteria: { min_points: 1 }, condition: -> { pts >= 1 } },
      { name: "Explorador", icon: "compass", criteria: { min_points: 10 }, condition: -> { pts >= 10 } },
      { name: "Historiador", icon: "book", criteria: { min_points: 25 }, condition: -> { pts >= 25 } },
      { name: "Investigador", icon: "search", criteria: { min_points: 50 }, condition: -> { pts >= 50 } },
      { name: "Erudito", icon: "graduation-cap", criteria: { min_points: 100 }, condition: -> { pts >= 100 } },
      { name: "Maestro de la Historia", icon: "trophy", criteria: { min_points: 200 }, condition: -> { pts >= 200 } }
    ]

    badge_definitions.each do |bd|
      next unless bd[:condition].call
      badge = Badge.find_or_create_by!(name: bd[:name]) do |b|
        b.description = "Alcanza #{bd[:criteria][:min_points]} puntos"
        b.icon = bd[:icon]
        b.criteria = bd[:criteria]
      end
      @user.badges << badge unless @user.badges.include?(badge)
    end
  end
end
