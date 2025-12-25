class LeagueMember < ApplicationRecord
  belongs_to :league
  belongs_to :user
  has_many :point_awards, dependent: :destroy

  # Enums
  enum :status, { pending: 0, active: 1, removed: 2 }

  # Validations
  validates :league_id, uniqueness: { scope: :user_id }
  validates :joined_at, presence: true

  # Callbacks
  before_validation :set_joined_at, on: :create

  # Scopes
  scope :active_members, -> { where(status: :active) }
  scope :by_points, -> { order(league_points: :desc) }

  # Instance methods
  def add_points!(points, round)
    transaction do
      increment!(:league_points, points)
      point_awards.create!(
        round: round,
        points: points,
        placement: round.ranked_submissions.index { |s| s.user_id == user_id } + 1
      )
    end
  end

  def points_for_round(round)
    point_awards.find_by(round: round)&.points || 0
  end

  def placement_for_round(round)
    point_awards.find_by(round: round)&.placement
  end

  private

  def set_joined_at
    self.joined_at ||= Time.current
  end
end
