require "active_support/all"

class Customer < Sequel::Model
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
  
end