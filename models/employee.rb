require "active_support/all"

class Employee < Sequel::Model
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
    return false if Employee[id].nil?
    true
  end

  
end