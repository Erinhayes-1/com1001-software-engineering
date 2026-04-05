require "active_support/all"
require "bcrypt"
require "securerandom"
require "date"

class Customer < Sequel::Model
  ENCRYPTION_KEY = OpenSSL::Cipher.new('AES-256-CBC').random_key

  include Validation
  extend Validation

  def signup(params)
    @invalid_form = params.include?(nil)

    @name = params.fetch("name", "").strip
    @email = params.fetch("email", "").strip
    @password = params.fetch("password", "").strip

    if @invalid_form
      @name_error = "Please enter your name" if @name.empty?
      @email_error = "Please enter your email address" if @email.empty?
      @password_error = "Please enter your password" if @password.empty?
    end

    @creation_date = DateTime.now()
    @customerID = SecureRandom.uuid.remove('-').to_i
    @encrypted_password = BCrypt::Password.create(@password)
    puts @encrypted_password.is_a?(String)

    self.Name = @name
    self.CustomerID = SecureRandom.uuid.remove('-').to_i()
    self.Email = @email
    self.Password = @encrypted_password
    self.AccountCreationDate = @creation_date
    self.AccountStatus = "active"
    self.LastLoginTime = @creation_date
    self.Allergies = "none"
  end
end