#Unit tests for stock model
RSpec.describe Stock do

    before(:each) do
        empty_database

        #seed an item and a stock row
        @item = add_test_item_to_db
        @stock = add_test_stock_to_db(
            stock_id: 1,
            item_id: @item.ItemID,
            stock_num: 50,
            low_threshold: 5
        )

    end

    context "StockID_exists?" do

        it "returns true for a valid StockID in the db" do
            expect(Stock.StockID_exists?(1)).to eq(true)
        end

        it "returns false for an unkown ID" do
            expect(Stock.StockID_exists?(654323451)).to eq(false)
        end

        it "returns false for an invalid input" do
            expect(Stock.StockID_exists?(nil)).to eq(false)
        end
    end 

    context "load" do

        it "returns false if params are empty/nil" do
            expect(@stock.load(nil)).to eq(false)
        end

        it "updates StockNum when param is provided" do
            @stock.load("StockNum" => 100)
            expect(@stock.StockNum).to eq(100)
        end

        it "updates LowThreshold when a param is provided" do
            @stock.load("LowThreshold" => 7)
            expect(@stock.LowThreshold).to eq(7)
        end

        it "preserved existing values when param not provided" do

            #updating one field shouldn't wipe out other fields
            @stock.load("StockNum" => 70)
            expect(@stock.LowThreshold).to eq(5)
        end
    end

        context "low?" do

            it "returns true when StockNum is less than LowThreshold" do
                @stock.load("StockNum" => 7, "LowThreshold" => 10)
                expect(@stock.low?).to eq(true)
            end

            it "returns true when StockNum is equal to LowThreshold" do
                @stock.load("StockNum" => 7, "LowThreshold" => 7)
                expect(@stock.low?).to eq(true)
            end

             it "returns false when StockNum is less than LowThreshold" do
                @stock.load("StockNum" => 10, "LowThreshold" => 7)
                expect(@stock.low?).to eq(false)
            end
        end
end