require "active_support/all"
require "sequel"

class Refund < Sequel::Model(:Refunds)
    # set primary key
    set_primary_key :RefundID
    #add links to other tables
    many_to_one :order, class: :Order, key: :OrderID
    # unrestrict to use for testing
    unrestrict_primary_key

    include Validation
    extend Validation

    # validation checks
    def self.RefundID_exists?(refund_id)
        # does it exist?
        return false if refund_id.nil?
        # format check
        return false unless str_digits?(refund_id.to_s)
        # database check
        return false if Refund[refund_id].nil?

        true 
    end 

    def load(params)
        # don't process if params are empty/nil
       return false if params.nil? || params.empty?
        
        #.fetch ensures app doesn't crash and .to_s.strip removes unecessary spaces
        # use self.attribute so data is preserved
        # don't include primary keys as they are identity and should not be allowed to change
        self.OrderID           = params.fetch("OrderID", self.OrderID).to_s.strip
        self.CustomerID        = params.fetch("CustomerID", self.CustomerID).to_s.strip
        self.ExternalTrackID   = params.fetch("ExternalTrackID", self.ExternalTrackID).to_s.strip
        self.RefundAmount      = params.fetch("RefundAmount", self.RefundAmount).to_s.strip
        self.Reason            = params.fetch("Reason", self.Reason).to_s.strip
        self.RefundStatus      = params.fetch("RefundStatus", "Pending").to_s.strip
    end
end