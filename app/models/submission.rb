class Submission < ApplicationRecord
  # Associations
  belongs_to :round
  belongs_to :user
  has_many :vote_details, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_one_attached :audio_file
  has_one_attached :album_art

  # Enums
  enum :source_type, { youtube: 0, bandcamp: 1, soundcloud: 2, upload: 3, other_url: 4 }

  # Validations
  validates :title, :artist, :source_type, presence: true
  validates :round_id, uniqueness: { scope: :user_id, message: "You can only submit one song per round" }
  validate :submitted_within_window
  validate :url_or_file_present

  # Callbacks
  before_validation :set_submitted_at, on: :create
  after_create :extract_metadata_async

  # Scopes
  scope :for_round, ->(round) { where(round: round) }
  scope :by_user, ->(user) { where(user: user) }

  # Instance methods
  def total_points
    vote_details.sum(:points) || 0
  end

  def vote_count
    vote_details.count
  end

  def average_points
    return 0 if vote_count.zero?
    (total_points.to_f / vote_count).round(2)
  end

  def playable_url
    case source_type.to_sym
    when :youtube
      song_url
    when :bandcamp, :soundcloud, :other_url
      song_url
    when :upload
      audio_file.attached? ? rails_blob_url(audio_file) : nil
    end
  end

  def thumbnail_url
    album_art_url || (album_art.attached? ? rails_blob_url(album_art) : nil)
  end

  def youtube_video_id
    return nil unless youtube?
    # Extract video ID from various YouTube URL formats
    if song_url =~ /(?:youtube\.com\/watch\?v=|youtu\.be\/|youtube\.com\/embed\/)([^&\?\/]+)/
      $1
    end
  end

  def embed_url
    case source_type.to_sym
    when :youtube
      "https://www.youtube.com/embed/#{youtube_video_id}" if youtube_video_id
    else
      song_url
    end
  end

  private

  def set_submitted_at
    self.submitted_at ||= Time.current
  end

  def submitted_within_window
    return unless round && submitted_at

    unless round.accepting_submissions?
      errors.add(:base, "Submissions are not currently being accepted for this round")
    end
  end

  def url_or_file_present
    if upload?
      errors.add(:audio_file, "must be attached") unless audio_file.attached?
    else
      errors.add(:song_url, "must be present") if song_url.blank?
    end
  end

  def extract_metadata_async
    # Enqueue background job to extract metadata
    # ExtractMetadataJob.perform_later(id) if youtube? || bandcamp? || soundcloud?
  end
end
