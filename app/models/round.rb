class Round < ApplicationRecord
  # Associations
  belongs_to :league
  has_many :submissions, dependent: :destroy
  has_many :votes, dependent: :destroy
  has_many :point_awards, dependent: :destroy

  # Enums
  enum :status, { upcoming: 0, submission_open: 1, voting_open: 2, completed: 3 }

  # Validations
  validates :theme, presence: true
  validates :round_number, presence: true, uniqueness: { scope: :league_id }
  validates :submission_start, :submission_end, :voting_start, :voting_end, presence: true
  validate :dates_are_in_order

  # Scopes
  scope :ordered, -> { order(round_number: :asc) }

  # Callbacks
  before_validation :set_round_number, on: :create
  before_save :update_status_based_on_time

  # Instance methods
  def current_phase
    now = Time.current
    if now < submission_start
      :upcoming
    elsif now >= submission_start && now < submission_end
      :submission_open
    elsif now >= voting_start && now < voting_end
      :voting_open
    elsif now >= voting_end
      :completed
    else
      :between_phases
    end
  end

  def accepting_submissions?
    current_phase == :submission_open || (league.allow_late_submissions? && current_phase == :voting_open)
  end

  def accepting_votes?
    current_phase == :voting_open
  end

  def results_available?
    current_phase == :completed
  end

  def user_submitted?(user)
    submissions.exists?(user: user)
  end

  def user_voted?(user)
    votes.exists?(user: user)
  end

  def time_until_submission_end
    return 0 if Time.current >= submission_end
    (submission_end - Time.current).to_i
  end

  def time_until_voting_end
    return 0 if Time.current >= voting_end
    (voting_end - Time.current).to_i
  end

  def ranked_submissions
    submissions.includes(:vote_details, :user)
      .sort_by { |s| [-s.total_points, -s.vote_count] }
  end

  def winner
    ranked_submissions.first
  end

  def award_league_points!
    return unless results_available?
    return if league_points_awarded?

    ranked_submissions.each_with_index do |submission, index|
      placement = index + 1
      points = league.points_for_placement(placement)

      if points && points > 0
        league_member = league.league_members.find_by(user: submission.user)
        league_member&.add_points!(points, self)
      end
    end

    update!(league_points_awarded: true)
  end

  def league_points_awarded?
    !!league_points_awarded
  end

  private

  def set_round_number
    self.round_number ||= (league.rounds.maximum(:round_number) || 0) + 1
  end

  def dates_are_in_order
    return unless submission_start && submission_end && voting_start && voting_end

    if submission_end <= submission_start
      errors.add(:submission_end, "must be after submission start")
    end

    if voting_start < submission_end
      errors.add(:voting_start, "must be after submission end")
    end

    if voting_end <= voting_start
      errors.add(:voting_end, "must be after voting start")
    end
  end

  def update_status_based_on_time
    self.status = current_phase if current_phase.in?(Round.statuses.keys.map(&:to_sym))
  end
end
