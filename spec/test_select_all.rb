require_relative 'spec_helper'

RSpec.describe "Test select_all approach" do
  it "tests select_all with group by" do
    empty_database
    search_acceptance_tests
    
    query = Customer.left_join(:Loyalty, CustomerID: :CustomerID)
                    .left_join(:Orders, CustomerID: :CustomerID)
                    .select_all(:Customers)
                    .select_append(
                        Sequel[:Loyalty][:LoyaltyID],
                        Sequel[:Loyalty][:StampCount],
                        Sequel[:Loyalty][:Discount],
                        Sequel.function(:max, Sequel[:Orders][:OrderDate]).as(:last_order)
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
      puts "Name: #{c[:Name]}, LoyaltyID: #{c[:LoyaltyID].inspect}, StampCount: #{c[:StampCount].inspect}"
    end
  end
end
