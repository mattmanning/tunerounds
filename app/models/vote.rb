class Vote < ApplicationRecord
  # Associations
  belongs_to :round
  belongs_to :user
  has_many :vote_details, dependent: :destroy
  has_many :submissions, through: :vote_details

  # Validations
  validates :round_id, uniqueness: { scope: :user_id, message: "You can only vote once per round" }
  validate :voted_within_window
  validate :not_voting_for_own_submission

  # Callbacks
  before_validation :set_submitted_at, on: :create

  # Nested attributes
  accepts_nested_attributes_for :vote_details

  # Instance methods
  def total_points_awarded
    vote_details.sum(:points)
  end

  private

  def set_submitted_at
    self.submitted_at ||= Time.current
  end

  def voted_within_window
    return unless round && submitted_at

    unless round.accepting_votes?
      errors.add(:base, "Voting is not currently open for this round")
    end
  end

  def not_voting_for_own_submission
    return unless user && round

    own_submission = round.submissions.find_by(user: user)
    return unless own_submission

    if vote_details.any? { |vd| vd.submission_id == own_submission.id }
      errors.add(:base, "You cannot vote for your own submission")
    end
  end
end
