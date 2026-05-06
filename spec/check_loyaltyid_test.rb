require_relative 'spec_helper'

RSpec.describe "Check LoyaltyID" do
  it "shows LoyaltyID values after GROUP BY fix" do
    empty_database
    search_acceptance_tests
    
    query = Customer.left_join(:Orders, CustomerID: :CustomerID)
                    .left_join(:Loyalty, CustomerID: :CustomerID)
                    .select(
                        Sequel[:Customers][:CustomerID],
                        Sequel[:Customers][:Name],
                        Sequel[:Loyalty][:LoyaltyID],
                        Sequel[:Loyalty][:StampCount]
                    )
                    .group(
                        Sequel[:Customers][:CustomerID], 
                        Sequel[:Loyalty][:LoyaltyID],
                        Sequel[:Loyalty][:StampCount],
                        Sequel[:Loyalty][:Discount]
                    )
    
    customers = query.all
    puts "\nTotal: #{customers.count}"
    customers.each do |c|
      puts "Name: #{c[:Name]}, LoyaltyID: #{c[:LoyaltyID].inspect}"
    end
  end
end
