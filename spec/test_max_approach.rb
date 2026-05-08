require_relative 'spec_helper'

RSpec.describe "Test MAX approach" do
  it "uses MAX for loyalty fields" do
    empty_database
    search_acceptance_tests
    
    query = Customer.left_join(:Orders, CustomerID: :CustomerID)
                    .left_join(:Loyalty, CustomerID: :CustomerID)
                    .select(
                        Sequel[:Customers][:CustomerID],
                        Sequel[:Customers][:Name],
                        Sequel.function(:max, Sequel[:Loyalty][:LoyaltyID]).as(:LoyaltyID),
                        Sequel.function(:max, Sequel[:Loyalty][:StampCount]).as(:StampCount),
                        Sequel.function(:max, Sequel[:Loyalty][:Discount]).as(:Discount)
                    )
                    .group(Sequel[:Customers][:CustomerID])
    
    customers = query.all
    puts "\nTotal: #{customers.count}"
    customers.each do |c|
      puts "Name: #{c[:Name]}, LoyaltyID: #{c[:LoyaltyID].inspect}, StampCount: #{c[:StampCount]}"
    end
  end
end
