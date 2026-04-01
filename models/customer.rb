require "active_support/all"
require "bcrypt"

class Customer < Sequel::Model
  ENCRYPTION_KEY = OpenSSL::Cipher.new('AES-256-CBC').random_key

  include Validation
  extend Validation

  def suspend_account
    self.AccountStatus = "suspended"
  end

  # Only sets account status to deleted
  def delete_account
    self.AccountStatus = "deleted"
  end

  def reactivate_account
    self.AccountStatus = "open"
  end

  def self.id_exists?(id)
    return false if id.nil?
    return false unless str_digits?(id)
    return false if Customer[id].nil?
    true
  end
  def Customer
    puts Email_exists?("test")
  end

  # Checks if the email linked to the customer has an account
  def self.Email_exists?(email)
    return false if email.nil?
    return false if Customer[email].nil?
    true
  end
  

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