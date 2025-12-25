class League < ApplicationRecord
  # Associations
  belongs_to :admin, class_name: "User"
  has_many :league_members, dependent: :destroy
  has_many :users, through: :league_members
  has_many :rounds, dependent: :destroy

  # Enums
  enum :privacy, { public: 0, private: 1, invite_only: 2 }, prefix: true

  # Validations
  validates :name, presence: true
  validates :privacy, presence: true
  validates :max_participants, numericality: { greater_than: 0, allow_nil: true }

  # Callbacks
  before_create :generate_invite_code

  # Scopes
  scope :publicly_visible, -> { where(privacy: :public) }

  # Instance methods
  def member?(user)
    league_members.exists?(user: user, status: :active)
  end

  def add_member(user)
    league_members.create(user: user, joined_at: Time.current, status: :active)
  end

  def remove_member(user)
    league_members.find_by(user: user)&.update(status: :removed)
  end

  def current_round
    rounds.order(round_number: :desc).first
  end

  def leaderboard
    league_members.active_members.by_points.includes(:user)
  end

  def points_for_placement(placement)
    config = points_config || default_points_config
    config[placement.to_s]&.to_i || 0
  end

  def default_points_config
    { "1" => 10, "2" => 7, "3" => 5, "4" => 3, "5" => 1 }
  end

  private

  def generate_invite_code
    self.invite_code = SecureRandom.urlsafe_base64(8)
  end
end
