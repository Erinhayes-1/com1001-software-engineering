require_relative 'spec_helper'

RSpec.describe "Debug Keys" do
  it "shows what keys are in customer hash" do
    empty_database
    search_acceptance_tests
    
    query = Customer.left_join(:Orders, CustomerID: :CustomerID)
                    .left_join(:Loyalty, CustomerID: :CustomerID)
                    .select(
                        Sequel[:Customers][:CustomerID],
                        Sequel[:Customers][:Name],
                        Sequel[:Customers][:Email],
                        Sequel[:Customers][:Allergies],
                        Sequel[:Loyalty][:StampCount],
                        Sequel[:Loyalty][:LoyaltyID],
                        Sequel[:Loyalty][:Discount]
                    )
                    .group(Sequel[:Customers][:CustomerID])
    
    customers = query.all
    puts "\nTotal customers: #{customers.count}"
    customers.first(3).each do |c|
      puts "\nCustomer: #{c[:Name]}"
      puts "  All keys: #{c.keys.inspect}"
      puts "  LoyaltyID value: #{c[:LoyaltyID].inspect}"
      puts "  Has :LoyaltyID key: #{c.has_key?(:LoyaltyID)}"
    end
  end
end
