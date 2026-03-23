require "active_support/all"

class Customer < Sequel::Model
  include Validation
  extend Validation

  def Customer
    puts Email_exists?("test")
  end

  # Checks if the email linked to the customer has an account
  def self.Email_exists?(email)
    return false if email.nil?
    return false if Customer[email].nil?
    true
  end
  
end