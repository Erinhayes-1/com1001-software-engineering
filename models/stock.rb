require "active_support/all"
require "sequel"

class Stock < Sequel::Model(:Stocks)
    set_primary_key :StockID
    #add links to items table
    many_to_one :item, key: :ItemID, class: :Item
    #unrestrict to use for testing
    unrestrict_primary_key

    include Validation
    extend Validation

    #validation checks
    def self.StockID_exists?(stock_id)
        #does it exist?
        return false if stock_id.nil?
        #format check
        return false unless str_digits?(stock_id.to_s)
        #db check
        return false if Stock[stock_id].nil?

        true
    end

    def load(params)
        return false if params.nil? || params.empty?

        #.fetch ensures app doesn't crash and .to_s.strip removes unecessary spaces
        # use self.attribute so data is preserved
        # don't include primary keys as they are identity and should not be allowed to change
        self.ItemID  = params.fetch("ItemID", self.ItemID).to_s.strip
        self.StockNum = params.fetch("StockNum", self.StockNum).to_s.strip
        self.LowThreshold = params.fetch("LowThreshold", self.LowThreshold).to_s.strip
    end

    def low?
        self.StockNum.to_i <= self.LowThreshold.to_i 
    end

    def low_stock?
        !out_of_stock? && self.StockNum <= self.LowThreshold
    end

    def out_of_stock?
        self.StockNum <= 0
    end
end
