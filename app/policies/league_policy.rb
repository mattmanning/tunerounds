class LeaguePolicy < ApplicationPolicy
  def show?
    # Can view if: admin, member, or public league
    record.admin == user || record.member?(user) || record.privacy_public?
  end

  def create?
    # All authenticated users can create leagues
    true
  end

  def update?
    # Only admin can update
    record.admin == user
  end

  def destroy?
    # Only admin can destroy
    record.admin == user
  end

  def edit?
    update?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      # Show user's leagues and public leagues
      scope.left_joins(:league_members)
        .where("leagues.admin_id = ? OR leagues.privacy = ? OR league_members.user_id = ?",
          user.id, League.privacies[:public], user.id)
        .distinct
    end
  end
end
