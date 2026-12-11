# == User ===============================================================
# Identity now lives in the Spring Boot auth-service — Rails no longer
# performs its own registration/login. This local `users` table is a thin
# shadow/cache keyed by email, created on first sight of a valid JWT
# (see JwtAuthenticator + ApplicationController#current_user), purely so
# carts and orders have a local foreign key to attach to.
#
# has_secure_password(validations: false): nobody logs in to Rails with a
# password any more (there is no login route and no session user). The
# bcrypt machinery only stores a random, unusable hash on each shadow row
# so the password_digest column is never left empty.
class User < ApplicationRecord
  has_secure_password validations: false

  has_one :cart, dependent: :destroy
  has_many :orders, dependent: :nullify
  has_many :saved_books, dependent: :destroy
  has_many :wishlisted_books, through: :saved_books, source: :book

  validates :name,  presence: true
  validates :email, presence: true, uniqueness: { case_sensitive: false },
                     format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 6 }, allow_nil: true

  before_save { self.email = email.downcase }

  def admin?
    role == "admin"
  end
end
