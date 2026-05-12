require "active_support/all"
require "bcrypt"
require "securerandom"

class Employee < Sequel::Model
  include Validation
  extend Validation

  ENCRYPTION_KEY = OpenSSL::Cipher.new('AES-256-CBC').random_key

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
    return false if Employee[id].nil?
    true
  end

  # Takes in the employees password and returns the hashed password
  def self.encrypt_password(password) 
    return BCrypt::Password.create(password)
  end

  # Returns true if the user's password attempt was correct
  def authenticate(password_attempt)
    BCrypt::Password.new(self.Password) == password_attempt
  end

  def redirect_to_dashboard()

    case self.Role
    when "Admin"
        redirect "/admin-dashboard/admin-open-accounts"
    when "Manager"
        redirect "/manager-dashboard"
    when "Barista"
        redirect "/barista-dashboard"
    else
        puts "Error, role is not correct"
    end
  end

end