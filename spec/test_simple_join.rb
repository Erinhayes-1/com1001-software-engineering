require_relative 'spec_helper'

RSpec.describe "Test simple join" do
  it "tests without group by" do
    empty_database
    search_acceptance_tests
    
    # First, check raw data
    puts "\n=== RAW LOYALTY DATA ==="
    Loyalty.all.each do |l|
      puts "CustomerID: #{l.CustomerID}, LoyaltyID: #{l.LoyaltyID}, StampCount: #{l.StampCount}"
    end
    
    # Now try the join WITHOUT group by
    puts "\n=== JOIN WITHOUT GROUP BY ==="
    query = Customer.left_join(:Loyalty, CustomerID: :CustomerID)
                    .select_all(:Customers)
                    .select_append(Sequel[:Loyalty][:LoyaltyID], Sequel[:Loyalty][:StampCount])
    
    customers = query.all
    customers.each do |c|
      puts "Name: #{c[:Name]}, LoyaltyID: #{c[:LoyaltyID].inspect}, StampCount: #{c[:StampCount].inspect}"
    end
  end
end
