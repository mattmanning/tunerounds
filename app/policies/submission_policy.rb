class SubmissionPolicy < ApplicationPolicy
  def new?
    # Can submit if league member and round is accepting submissions
    record.round.league.member?(user) && record.round.accepting_submissions?
  end

  def create?
    new?
  end

  def edit?
    # Can edit own submission during submission window
    record.user == user && record.round.accepting_submissions?
  end

  def update?
    edit?
  end

  def destroy?
    # Can delete own submission during submission window
    record.user == user && record.round.accepting_submissions?
  end

  def show?
    # Can view submission if:
    # - Results are available, OR
    # - It's your own submission, OR
    # - You're the league admin
    record.round.results_available? || record.user == user || record.round.league.admin == user
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      # Show submissions for rounds user has access to
      scope.joins(round: :league)
        .left_joins(round: { league: :league_members })
        .where("leagues.admin_id = ? OR leagues.privacy = ? OR league_members.user_id = ?",
          user.id, League.privacies[:public], user.id)
        .distinct
    end
  end
end
