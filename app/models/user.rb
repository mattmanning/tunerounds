class User < ApplicationRecord
  has_secure_password

  has_one_attached :avatar

  # Associations
  has_many :created_leagues, class_name: "League", foreign_key: "admin_id", dependent: :destroy
  has_many :league_members, dependent: :destroy
  has_many :leagues, through: :league_members
  has_many :submissions, dependent: :destroy
  has_many :votes, dependent: :destroy
  has_many :comments, dependent: :destroy

  # Validations
  validates :email, presence: true, uniqueness: { case_sensitive: false }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :display_name, presence: true
  validates :password, length: { minimum: 8 }, if: :password_digest_changed?

  before_save :downcase_email
  before_create :generate_verification_token

  # Email verification
  def verified?
    verified_at.present?
  end

  def verify_email!
    update(verified_at: Time.current, verification_token: nil)
  end

  def generate_verification_token
    self.verification_token = SecureRandom.urlsafe_base64
  end

  # Password reset
  def generate_password_reset_token!
    update(
      password_reset_token: SecureRandom.urlsafe_base64,
      password_reset_sent_at: Time.current
    )
  end

  def password_reset_token_valid?
    password_reset_sent_at.present? && password_reset_sent_at > 2.hours.ago
  end

  def reset_password!(new_password)
    update(
      password: new_password,
      password_reset_token: nil,
      password_reset_sent_at: nil
    )
  end

  private

  def downcase_email
    self.email = email.downcase if email.present?
  end
end
