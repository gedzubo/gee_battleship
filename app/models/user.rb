class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy

  normalizes :username, with: ->(username) { username.strip }

  validates :username, length: { in: 3..20 }, uniqueness: { case_sensitive: false }
  validates :username, format: { with: /\A[A-Za-z0-9_]+\z/, message: "can only use the letters A–Z, digits and underscores" }, allow_blank: true
  # has_secure_password checks the rest: that there is a password, and that it fits in 72 bytes.
  validates :password, length: { minimum: 8 }, allow_blank: true
end
