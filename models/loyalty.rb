require "active_support/all"

class Loyalty < Sequel::Model(:Loyalty)
    #set primary key
    set_primary_key :CustomerID
    unrestrict_primary_key 
    # define link between loyalty and associated customer
    many_to_one :customer, class: :Customer, key: :CustomerID

    include Validation
    extend Validation

    #validation checks
    def self.LoyaltyID_exists?(loyalty_id)
        #does it exist?
        return false if loyalty_id.nil?
        #format check
        return false unless str_digits?(loyalty_id.to_s)
        #db check
        return false if Loyalty[loyalty_id].nil?

        true
    end

    def load(params)
        #don't process if params are empty/nil
        return false if params.nil? || params.empty?

        puts params
        puts self.CustomerID

        #.fetch ensures app doesn't crash and .to_s.strip removes unecessary spaces
        # use self.attribute so data is preserved
        # don't include primary keys as they are identity and should not be allowed to change
        self.LoyaltyID = params.fetch("LoyaltyID", self.LoyaltyID)
        self.CustomerID = params.fetch("CustomerID", self.CustomerID)
        self.Discount = params.fetch("Discount", self.Discount)
        self.StampCount = params.fetch("StampCount", self.StampCount)

        puts self.LoyaltyID
        puts self.CustomerID
        puts self.Discount
        puts self.StampCount
    end
end
    