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
    self.save_changes
  end

  def delete_account
    self.AccountStatus = "deleted"
    self.LastLoginTime = Time.now
    self.save_changes
  end

  def reactivate_account
    self.AccountStatus = "open"
    self.LastLoginTime = Time.now
    self.save_changes
  end

  def permanently_delete
    DB.transaction do
      ::Order.where(CustomerID: self.CustomerID).each do |order|
        ::OrderItem.where(OrderID: order.OrderID).delete
        ::Payment.where(OrderID: order.OrderID).delete
        ::Refund.where(OrderID: order.OrderID).delete
      end
      ::Order.where(CustomerID: self.CustomerID).delete
      DB[:Accessibility].where(CustomerID: self.CustomerID).delete
      ::Loyalty.where(CustomerID: self.CustomerID).delete
      ::Refund.where(CustomerID: self.CustomerID).delete
      DB[:Favourites].where(CustomerID: self.CustomerID).delete
      ::HelpTicket.where(CustomerID: self.CustomerID).delete
      self.destroy
    end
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
    return false if params.nil? || params.empty?
    invalid_form = params.include?(nil) || params.include?("")

    name = params.fetch("name", "").to_s.strip
    email = params.fetch("email", "").to_s.strip
    password = params.fetch("password", "").to_s.strip
    allergies = params.fetch("allergies", "").to_s.strip

    return false if name.empty? || email.empty? || password.empty?
    return false if set_errors(name, email, password, invalid_form)

    encrypted_password = Customer.encrypt_password(password)

    self.set_fields(name, email, encrypted_password, allergies)

    # create_loyalty_number
    return true
  end

  # def create_loyalty_number()
  #   @loyalty_number = "#{SecureRandom.hex(2).upcase}-#{SecureRandom.hex(2).upcase}"

  #   @loyalty = Loyalty.new

  #   puts "My customer id:"
  #   puts self.CustomerID
  #   @loyalty.CustomerID = self.CustomerID
    
  #   @loyalty.load(
  #     "LoyaltyID" => @loyalty_number,
  #     "Discount" => 0,
  #     "StampCount" => 0
  #   )

  #   puts "loyalty id:"
  #   puts @loyalty.CustomerID
  #   @loyalty.save
  # end

  def set_errors(name, email, password, invalid_form)
    if invalid_form
      @name_error = "Please enter your name" if name.nil? || name.empty?
      @email_error = "Please enter your email address" if email.nil? || email.empty?
      @password_error = "Please enter your password" if password.nil? || password.empty?
      return true
    end
    return false
  end

  def set_fields(name, email, encrypted_password, allergies)
    self.Name = name unless name.nil? || name.strip.empty?
    self.Email = email unless email.nil? || email.strip.empty?
    self.Password = encrypted_password unless encrypted_password.nil? || encrypted_password.strip.empty?
    self.AccountCreationDate = DateTime.now()
    self.AccountStatus = "open"
    self.LastLoginTime = DateTime.now()
    self.Allergies = allergies unless allergies.nil? || allergies.strip.empty?
  end

  def login(params)
    @email = params.fetch("email", "").strip
    @password = params.fetch("password", "").strip
  end

  def self.encrypt_password(pass)
    return BCrypt::Password.create(pass)
  end

  def authenticate(password_attempt)
    begin
      return BCrypt::Password.new(self.Password) == password_attempt
    rescue 
      raise "Wrong password, please try again"
    end
  end
end