require "active_support/all"

class OrderItem < Sequel::Model(:OrderItems)
    set_dataset :OrderItems
    # define composite primary key
    set_primary_key [:OrderID, :ItemID]
    #define the links between orders and Items
    many_to_one :order, class: :Order, key: :OrderID
    many_to_one :item, class: :Item, key: :ItemID

    include Validation
    extend Validation

    # validation checks
    def self.exists?(order_id, item_id)
        # if either is missing, whole record is invalid
        return false if order_id.nil? || item_id.nil?
        #format checks, continue if they are digits
        return false unless str_digits?(order_id.to_s)
        return false unless str_digits?(item_id.to_s)
        # database check
        return false if OrderItem[order_id.to_i, item_id.to_i].nil?

        true
    end

    # load and assign data
    def load(params)
        # don't process if params are completely empty
        return false if params.nil? || params.empty?
        #.fetch ensures app doesn't crash and .to_s.strip removes unecessary spaces
        # use self.attribute so data is preserved
        # don't include primary keys as they are identity and should not be allowed to change
        self.Quantity = params.fetch("Quantity", self.Quantity).to_i
        self.Price = params.fetch("Price", self.Price).to_f
    end
end

