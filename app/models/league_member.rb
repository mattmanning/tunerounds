class LeagueMember < ApplicationRecord
  belongs_to :league
  belongs_to :user

  # Enums
  enum status: { pending: 0, active: 1, removed: 2 }

  # Validations
  validates :league_id, uniqueness: { scope: :user_id }
  validates :joined_at, presence: true

  # Callbacks
  before_validation :set_joined_at, on: :create

  # Scopes
  scope :active_members, -> { where(status: :active) }

  private

  def set_joined_at
    self.joined_at ||= Time.current
  end
end
