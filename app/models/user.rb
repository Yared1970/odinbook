class User < ApplicationRecord
  devise :database_authenticatable,
       :registerable,
       :recoverable,
       :rememberable,
       :validatable

   after_create_commit :send_welcome_email

   has_one_attached :avatar


  has_many :posts
  has_many :comments


  has_many :likes
  has_many :liked_posts, through: :likes, source: :post

  has_many :active_follows,
           class_name: "Follow",
           foreign_key: :follower_id

  has_many :following,
           through: :active_follows,
           source: :followed

  has_many :passive_follows,
           class_name: "Follow",
           foreign_key: :followed_id

  has_many :followers,
           through: :passive_follows,
           source: :follower

           validates :username, presence: true, uniqueness: true
           validates :email, presence: true, uniqueness: true
           validates :password, presence: true, length: { minimum: 6 }, if: :password_digest_changed?

  validate :acceptable_avatar




private

def send_welcome_email
  UserMailer.with(user: self).welcome_email.deliver_now
end

def acceptable_avatar
  return unless avatar.attached?

  unless avatar.blob.content_type.in?(
    %w[image/jpeg image/png image/webp]
  )
    errors.add(:avatar, "must be a JPEG, PNG, or WebP image")
  end

  if avatar.blob.byte_size > 5.megabytes
    errors.add(:avatar, "must be smaller than 5 MB")
  end
end
end
