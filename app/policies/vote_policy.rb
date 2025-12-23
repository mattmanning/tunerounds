class VotePolicy < ApplicationPolicy
  def new?
    # Can vote if league member and voting is open
    record.round.league.member?(user) && record.round.accepting_votes?
  end

  def create?
    new?
  end

  def edit?
    # Can edit own vote during voting window
    record.user == user && record.round.accepting_votes?
  end

  def update?
    edit?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      # Users can only see their own votes
      scope.where(user: user)
    end
  end
end
