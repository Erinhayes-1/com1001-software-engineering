require "active_support/all"
require "bcrypt"
require "date"
require "securerandom"

class Customer < Sequel::Model
  #set primary key
  set_primary_key :CustomerID
  #a customer has ONE loyalty account
  one_to_one :loyalty, class: :Loyalty, key: :CustomerID
  set_dataset :Customers
  
  ENCRYPTION_KEY = OpenSSL::Cipher.new('AES-256-CBC').random_key

  include Validation
  extend Validation

  # Change account status methods
  def suspend_account
    self.AccountStatus = "suspended"
  end

  def delete_account
    self.AccountStatus = "deleted"
  end

  def reactivate_account
    self.AccountStatus = "open"
  end


  def self.id_exists?(id)
    return false if id.nil?
    return false unless str_digits?(id.to_s)
    return false if Customer[id].nil?
    true
  end
  
  def Customer
    puts Email_exists?("test")
  end

  # Checks if the email linked to the customer has an account
  def self.Email_exists?(email)
    return false if email.nil?
    return false if Customer.where(Email: email).first.nil?
    true
  end

  def signup(params)
    @invalid_form = params.include?(nil)

    name = params.fetch("name", "").strip
    email = params.fetch("email", "").strip
    password = params.fetch("password", "").strip
    allergies = params.fetch("allergies", "").strip

    return false if set_errors(name, email, password)

    date = DateTime.now()
    encrypted_password = Customer.encrypt_password(password)

    self.set_fields(name, email, password, id, encrypted_password, date, allergies)

    return true
  end

  def set_errors(name, email, password)
    if @invalid_form
      @name_error = "Please enter your name" if @name.empty?
      @email_error = "Please enter your email address" if @email.empty?
      @password_error = "Please enter your password" if @password.empty?
      return true
    end
  end

  def set_fields(name, email, password, id, encrypted_password, date, allergies)
    self.Name = name
    self.Email = email
    self.Password = encrypted_password
    self.AccountCreationDate = date
    self.AccountStatus = "open"
    self.LastLoginTime = date
    self.Allergies = allergies
  end

  def login(params)
    @email = params.fetch("email", "").strip
    @password = params.fetch("password", "").strip
  end

  def self.encrypt_password(pass)
    return BCrypt::Password.create(pass)
  end

  def authenticate(password_attempt)
    BCrypt::Password.new(self.Password) == password_attempt
  end
end