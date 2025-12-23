class VoteDetail < ApplicationRecord
  # Associations
  belongs_to :vote
  belongs_to :submission

  # Validations
  validates :vote_id, uniqueness: { scope: :submission_id }
  validate :points_or_rank_present

  private

  def points_or_rank_present
    if points.blank? && rank.blank?
      errors.add(:base, "Either points or rank must be present")
    end
  end
end
