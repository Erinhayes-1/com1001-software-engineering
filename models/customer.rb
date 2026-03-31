require "active_support/all"
require "bcrypt"

class Customer < Sequel::Model
  ENCRYPTION_KEY = OpenSSL::Cipher.new('AES-256-CBC').random_key

  include Validation
  extend Validation

  def signup(params)
    self.Email = params.fetch("email", "").strip
    plaintext_password = params.fetch("password", "").strip

    self.encrypted_password = plaintext_password
  end

  def encrypted_password=(plaintext_password)
    self.password_hash = BCrypt::Password.create(plaintext_password)
  end
end