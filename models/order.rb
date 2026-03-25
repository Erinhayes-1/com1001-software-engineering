require "active_support/all"

class Order < Sequel::Model
  include Validation
  extend Validation

end