require "active_support/all"

class Customer < Sequel::Model
  include Validation
  extend Validation

end