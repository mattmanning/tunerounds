class RoundPolicy < ApplicationPolicy
  def show?
    # Can view if league member or public league
    record.league.member?(user) || record.league.privacy_public?
  end

  def create?
    # Only league admin can create rounds
    record.league.admin == user
  end

  def update?
    # Only league admin can update rounds
    record.league.admin == user
  end

  def destroy?
    # Only league admin can destroy rounds
    record.league.admin == user
  end

  def edit?
    update?
  end

  def new?
    create?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      # Show rounds for leagues user is a member of or public leagues
      scope.joins(:league)
        .left_joins(league: :league_members)
        .where("leagues.admin_id = ? OR leagues.privacy = ? OR league_members.user_id = ?",
          user.id, League.privacies[:public], user.id)
        .distinct
    end
  end
end
