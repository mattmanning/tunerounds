class PointAward < ApplicationRecord
  belongs_to :league_member
  belongs_to :round

  validates :league_member_id, uniqueness: { scope: :round_id }
  validates :points, :placement, presence: true
  validates :points, numericality: { greater_than_or_equal_to: 0 }
  validates :placement, numericality: { greater_than: 0 }

  scope :ordered, -> { order(placement: :asc) }
end
