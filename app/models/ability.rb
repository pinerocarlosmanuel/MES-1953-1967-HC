class Ability
  include CanCan::Ability

  def initialize(user)
    user ||= User.new

    if user.admin?
      can :manage, :all
      can :manage, [ Seccion, Enlace ]
    elsif user.teacher?
      can :manage, [ Event, Route, RoutePoint, ConceptMap, Resource, Scene ]
      can :manage, [ :ar_session, :recorrido ]
      can :read, User
    else
      can :read, [ Event, Route, RoutePoint, ConceptMap, Resource, Scene ]
      can :read, [ :ar_session, :recorrido ]
    end
  end
end
