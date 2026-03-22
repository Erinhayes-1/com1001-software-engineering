require "active_support/all"
require "sequel"

class Refund < Sequel::Model(:Refunds)
    set_primary_key :RefundID

    include Validation
    extend Validation

    def self.RefundID_exists?(refund_id)
        return false if refund_id.nil?
        return false unless str_digits?(refund_id.to_s)
        return false if Refund[id].nil?

        true 
    end 

    def summary
        "Order ##{OrderID} - Status: #{RefundStatus}"
    end

    def load(params)
        self.RefundID          = params.fetch("Refund ID", "").to_s.strip
        self.OrderID           = params.fetch("Order ID", "").to_s.strip
        self.CustomerID        = params.fetch("CustomerID", "").to_s.strip
        self.ExternalTrackID   = params.fetch("ExternalTrackID", "").to_s.strip
        self.RefundAmount      = params.fetch("RefundAmount", "").to_s.strip
        self.Reason            = params.fetch("Reason", "").to_s.strip
        self.RefundStatus      = params.fetch("RefundStatus", "Pending").to_s.strip
    end
end