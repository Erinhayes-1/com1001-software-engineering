# Unit testing for order model

RSpec.describe Order do

    before(:each) do
        empty_database

        #insert customer first as of foreign key constraint on orders
        DB[:Customers].insert(
            CustomerID: 1,
            Name: "Test",
            Email: "test@test.com",
            Password: "password",
            AccountStatus: "Active"
        )

        #test order to use for tests
        DB[:Orders].insert(
            OrderID: 500,
            CustomerID: 1,
            OrderDate: "2026-04-26",
            TotalCost: 8.0,
            OrderStatus: "Pending",
            OrderType: "In-Store",
            TrackingID: nil
        )

        #test items for primary_coffee_type tests
        DB[:Items].insert(ItemID: 1, ItemDescription: "Frothy Coffee",
        CoffeeType: "Latte", Price: 3.5)
        DB[:Items].insert(ItemID: 2, ItemDescription: "Frothy Chocolate Coffee",
        CoffeeType: "Mocha", Price: 4.2)

        #fetch seeded order to use in all tests
        @order = Order[500]

    end


    #test validation
    context "OrderID_exists?" do

        it "returns true for a valid OrderID in the db" do
            #verifies a known ID in the db actually exists
            expect(Order.OrderID_exists?(500)).to eq(true)
        end

        it "returns false for an ID not in the db" do
            #verifies an unkown ID does not exist
            expect(Order.OrderID_exists?(1234567)).to eq(false)
        end

        it "returns false for an invalid input" do
            expect(Order.OrderID_exists?(nil)).to eq(false)
        end
    end

    context "load" do

        it "returns false for invalid params" do
            expect(@order.load(nil)).to eq(false)
        end

        it "updates OrderType when a param is given" do
          
            @order.load("OrderType" => "Online")
            expect(@order.OrderType).to eq ("Online")
        end

        it "updates OrderStatys when a param is given" do

            @order.load("OrderStatus" => "Pending")
            expect(@order.OrderStatus).to eq ("Pending")
        end

        it "strips whitespace from an OrderStatus" do

            @order.load("OrderStatus" => " Pending ")
            expect(@order.OrderStatus).to eq ("Pending")
        end

        it "preserves existing values when param not provided" do
        
            #updating one field shouldn't wipe out other fields
            @order.load("OrderStatus" => "Pending")
            expect(@order.TrackingID).to eq(nil)
        end
    end

    context "primary_coffee_type" do

        it "returns no items found when an order has no order items" do

            #order 500 has no order items seeded 
            expect(@order.primary_coffee_type).to eq("No items found")
        end

        it "returns the coffee type for a single item order" do
            
            #add 1 order item linked to latte
            DB[:OrderItems].insert(OrderID: 500, ItemID: 1, Quantity: 1,
            Price: 3.5)

            expect(@order.primary_coffee_type).to eq("Latte")
        end


        it "returns multiple coffee types joined with a comma for a multiple
        item order" do

        #add 2 order items linked to different coffee types
        DB[:OrderItems].insert(OrderID: 500, ItemID: 1, Quantity: 1,
            Price: 3.5)
        DB[:OrderItems].insert(OrderID: 500, ItemID: 2, Quantity: 1,
            Price: 4.2)

        expect(@order.primary_coffee_type).to eq("Latte , Mocha")
   
        end
    end
end



        
 


