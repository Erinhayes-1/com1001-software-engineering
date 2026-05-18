require "active_support/all"
require "bcrypt"
require "securerandom"

class Employee < Sequel::Model
  include Validation
  extend Validation

  ENCRYPTION_KEY = OpenSSL::Cipher.new('AES-256-CBC').random_key

  def suspend_account
    self.AccountStatus = "suspended"
    self.save_changes
  end

  # Only sets account status to deleted
  def delete_account
    self.AccountStatus = "deleted"
    self.save_changes
  end

  def reactivate_account
    self.AccountStatus = "open"
    self.LastLoginTime = Time.now
    self.save_changes
  end

  def permanently_delete
    self.destroy
  end

  def self.id_exists?(id)
    return false if id.nil?
    return false unless str_digits?(id.to_s)
    return false if Employee[id].nil?
    true
  end
  
  # Takes in the employees password and returns the hashed password
  def self.encrypt_password(password) 
    return BCrypt::Password.create(password)
  end

  # Returns true if the user's password attempt was correct
  def authenticate(password_attempt)
    begin 
      if password_attempt == self.Password
        return true
      elsif BCrypt::Password.new(self.Password) == password_attempt
        return true
      else 
        return false
      end
    rescue
      raise "Wrong password, please try again"
    end
  end

end