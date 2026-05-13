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

  def signup(params)
    return false if params.nil? || params.empty?
    invalid_form = params.include?(nil) || params.include?("")

    name = params.fetch("name", "").to_s.strip
    email = params.fetch("email", "").to_s.strip
    password = params.fetch("password", "").to_s.strip
    role = params.fetch()

    return false if name.empty? || email.empty? || password.empty?
    return false if set_errors(name, email, password, invalid_form)

    encrypted_password = Employee.encrypt_password(password)

    self.set_fields(name, email, encrypted_password)
    return true
  end

  def set_errors(name, email, password, invalid_form)
    if invalid_form
      @name_error = "Please enter your name" if name.nil? || name.empty?
      @email_error = "Please enter your email address" if email.nil? || email.empty?
      @password_error = "Please enter your password" if password.nil? || password.empty?
      return true
    end
    return false
  end

  def set_fields(name, email, encrypted_password, role)
    self.Name = name unless name.nil? || name.strip.empty?
    self.Email = email unless email.nil? || email.strip.empty?
    self.Password = encrypted_password unless encrypted_password.nil? || encrypted_password.strip.empty?
    self.Role = role unless role.nil? || role.strip.empty?
    self.AccountCreationDate = DateTime.now()
    self.AccountStatus = "open"
    self.LastLoginTime = DateTime.now()
  end

  # Takes in the employees password and returns the hashed password
  def self.encrypt_password(password) 
    return BCrypt::Password.create(password)
  end

  # Returns true if the user's password attempt was correct
  def authenticate(password_attempt)
    BCrypt::Password.new(self.Password) == password_attempt
  end

end