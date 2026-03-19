require "active_support/all"

class Item < Sequel::Model
    set_primary_key :ItemID

    include Validation
    extend Validation

    def self.ItemID_exists?(item_id)
        return false if item_id.nil?
        return false unless str_digits?(item_id)
        return false if Item[item_id].nil?

        true
    end

    def load(params)
        self.ItemID = params.fetch("ItemID", "").strip
        self.ItemDescription = params.fetch("ItemDescription", "").strip
        self.Price = params.fetch("Price", "").strip
        self.CoffeeType = params.fetch("CoffeeType", "").strip
        self.BeanType = params.fetch("BeanType", "").strip
        self.Roastlvl = params.fetch("Roastlvl", "").strip
        self.Origin = params.fetch("Origin", "").strip
        self.Category = params.fetch("Category", "").strip
    end

    def validate
        super
        errors.add("ItemID", "cannot be empty") if !ItemID || ItemID.empty?
        errors.add("ItemDescription", "cannot be empty") if !ItemDescription || ItemDescription.empty?
        errors.add("Price", "cannot be empty") if !Price || Price.empty?
        errors.add("CoffeeType", "cannot be empty") if !CoffeeType || CoffeeType.empty?
        errors.add("BeanType", "cannot be empty") if !BeanType || BeanType.empty?
        errors.add("Roastlvl", "cannot be empty") if !Roastlvl || Roastlvl.empty?
        errors.add("Origin", "cannot be empty") if !Origin || Origin.empty?
        errors.add("Category", "cannot be empty") if !Category || Category.empty?
    end
end



