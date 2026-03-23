require "active_support/all"

class Employee < Sequel::Model
  include Validation
  extend Validation

end