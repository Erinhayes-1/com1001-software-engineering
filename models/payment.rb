require "active_support/all"

class Payment < Sequel::Model
    
    # define primary key
    set_primary_key :PaymentID
    #define the link between orders 
    many_to_one :order, class: :Order, key: :OrderID
    #unrestrict primary key for testing
    unrestrict_primary_key

    include Validation
    extend Validation

    # validation checks
    def self.PaymentID_exists?(payment_id)
        # if missing, whole record is invalid
        return false if payment_id.nil?
        #format checks, continue if  digits
        return false unless str_digits?(payment_id.to_s)
        # database check
        return false if Payment[payment_id.to_i].nil?

        true
    end

    # load and assign data
    def load(params)
        # don't process if params are completely empty
        return false if params.nil? || params.empty?
        #.fetch ensures app doesn't crash and .to_s.strip removes unecessary spaces
        # use self.attribute so data is preserved
        # don't include primary keys as they are identity and should not be allowed to change
        self.StoreOrderNumb = params.fetch("StoreOrderNumb", self.StoreOrderNumb).to_s
        self.ShippingID = params.fetch("ShippingID", self.ShippingID).to_i
        self.PaymentStatus = params.fetch("PaymentStatus", self.PaymentStatus).to_s.strip
        self.PaymentMethod = params.fetch("PaymentMethod", self.PaymentMethod).to_s.strip
    end
end

