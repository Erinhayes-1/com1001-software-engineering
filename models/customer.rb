require "active_support/all"
require "bcrypt"

class Customer < Sequel::Model
  ENCRYPTION_KEY = OpenSSL::Cipher.new('AES-256-CBC').random_key

  include Validation
  extend Validation

  def signup(params)
    self.Email = params.fetch("email", "").strip
    plaintext_password = params.fetch("password", "").strip

    self.Password = BCrypt::Password.create(plaintext_password)
    self.Name = "test"
  end

  # def Password=(plaintext_password)
  #   encrypted_password = BCrypt::Password.create(plaintext_password)
  # end
end