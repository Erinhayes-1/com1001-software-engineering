require "active_support/all"

class Order < Sequel::Model

  # set the primary key 
  set_primary_key :OrderID
  # unrestrict to use for testing
  unrestrict_primary_key
 
  # one order has many orderItems, create new method .order_items to find data
  # key: :OrderID as pascal case used instead of default order_id
  one_to_many :order_items, class: :OrderItem, key: :OrderID, eager: :item
  one_to_one :payment, class: :Payment, key: :OrderID, primary_key: :OrderID
  include Validation
  extend Validation

  # further validation checks 
  def self.OrderID_exists?(order_id)

    # does it exist?
    return false if order_id.nil?

    #format check 
    return false unless str_digits?(order_id.to_s)
    return false if Order[order_id].nil?

    true
  end

  # load and assign data 
  def load(params)

    # don't process if params are completely empty
    return false if params.nil? || params.empty?

    #.fetch ensures app doesn't crash and .to_s.strip removes unecessary spaces 
    # use self.attribute so data is preserved
    # don't include OrderID as it is primary Key and should not be allowed to change
    self.CustomerID = params.fetch("CustomerID", self.CustomerID)
    self.OrderDate  = params.fetch("Time", self.OrderDate)
    self.TotalCost  = params.fetch("TotalCost",self.TotalCost)
    self.OrderStatus = params.fetch("OrderStatus", self.OrderStatus).to_s.strip
    self.OrderType  = params.fetch("OrderType", self.OrderType).to_s.strip
    self.TrackingID = params.fetch("TrackingID", self.TrackingID)
    self.DiscountApplied = params.fetch("DiscountApplied", self.DiscountApplied)
    
  end

  def primary_coffee_type 

    # needs to go through association chain
    types = self.order_items.map { |oi| oi.item&.CoffeeType }.compact
    # only show unique types
    if types.any?
      types.join(" , ")
    else
      "No items found"

    end
  end
end