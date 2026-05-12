require "active_support/all"

class Item < Sequel::Model
    set_primary_key :ItemID

    #unrestrict for testing
    unrestrict_primary_key

    include Validation
    extend Validation

    def self.ItemID_exists?(item_id)
        return false if item_id.nil?
        return false unless str_digits?(item_id.to_s)
        return false if Item[item_id].nil?

        true
    end

    def load(params)
        return false if params.nil? || params.empty?
        self.ItemDescription = params.fetch("ItemDescription", self.ItemDescription).strip
        self.Price = params.fetch("Price", self.Price)
        self.CoffeeType = params.fetch("CoffeeType", self.CoffeeType).strip
        self.BeanType = params.fetch("BeanType", self.BeanType).strip
        self.Roastlvl = params.fetch("Roastlvl", self.Roastlvl).strip
        self.Origin = params.fetch("Origin", self.Origin).strip
        self.Category = params.fetch("Category", self.Category).strip
    end

    def validate
        super
        errors.add("ItemDescription", "cannot be empty") if self.ItemDescription.to_s.strip.empty?
        errors.add("Price", "cannot be empty") if self.Price.nil?
        errors.add("CoffeeType", "cannot be empty") if self.CoffeeType.to_s.strip.empty?
        errors.add("BeanType", "cannot be empty") if self.BeanType.to_s.strip.empty?
        errors.add("Roastlvl", "cannot be empty") if self.Roastlvl.to_s.strip.empty?
        errors.add("Origin", "cannot be empty") if self.Origin.to_s.strip.empty?
        errors.add("Category", "cannot be empty") if self.Category.to_s.strip.empty?
    end
end



