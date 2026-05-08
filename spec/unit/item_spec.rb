# Unit tests for item model
RSpec.describe Item do

  before(:each) do
    empty_database
    @item = add_test_item_to_db
    @description = @item.ItemDescription
    @price = @item.Price
    @coffee_type = @item.CoffeeType
    @bean_type = @item.BeanType
  end
  
  # Test validation
  describe "Testing ItemID_exists? method" do

    context "When item id input exists (valid)" do
      it "returns true" do
        expect(Item.ItemID_exists?(@item.ItemID)).to eq(true)
      end
    end

   context "When item id input is an empty string (invalid)" do
      it "returns false" do
        expect(Item.ItemID_exists?("")).to eq(false)
      end
    end

    context "When a item id input does not exist (invalid)" do
      it "returns false" do
        expect(Item.ItemID_exists?(1234567)).to eq(false)
      end
    end

    context "When an input is a string (invalid)" do
      it "returns false" do
        expect(Item.ItemID_exists?("test")).to eq(false)
      end
    end

    context "When an input is nil (invalid)" do
      it "returns false" do
        expect(Item.ItemID_exists?(nil)).to eq(false)
      end
    end

  end


  # Testing load method
  describe "Testing load method" do

    context "When a price input is given" do
      it "Correctly sets the price" do
        @item.load("Price" => "12.0")
        expect(@item.Price).to eq(12.0)
      end
    end

    context "When an item description input is given" do
      it "Correctly sets the item description" do
        @item.load("ItemDescription" => "desc")
        expect(@item.ItemDescription).to eq("desc")
      end
    end

    context "When an item description input is given with whitespace" do
      it "Correctly sets the item description and remove head and tail whitespaces" do
        @item.load("ItemDescription" => " desc ")
        expect(@item.ItemDescription).to eq("desc")
      end
    end

    context "When a one attribute changes" do
      it "Should not change any other attributes" do
        @item.load("ItemDescription" => "desc")
        expect(@item.Price).to eq(@price)
      end
    end

    context "When an input is nil" do
      it "returns false and should not change any fields" do
        expect(@item.load(nil)).to eq(false)
        expect(@item.ItemDescription).to eq(@description)
        expect(@item.Price).to eq(@price)
        expect(@item.CoffeeType).to eq(@coffee_type)
        expect(@item.BeanType).to eq(@bean_type)
      end
    end

    context "When input is empty" do
      it "returns false" do
        expect(@item.load("")).to eq(false)
      end
    end
    
  end

  describe "Testing validate method" do

    context "When no inputs are empty" do
      it "returns true" do
        item = Item.new(
          ItemDescription: "i",
          Price: 2,
          CoffeeType: "c",
          BeanType: "b",
          Roastlvl: "r",
          Origin: "o",
          Category: "c"
        )
        expect(item.valid?).to be true
      end
    end

    context "When a string input is empty" do
      it "returns false" do
        item = Item.new(
          ItemDescription: "i",
          Price: 2,
          CoffeeType: " ",
          BeanType: "b",
          Roastlvl: "r",
          Origin: "o",
          Category: "c"
        )
        expect(item.valid?).to be false
      end
    end

    context "When an integer input is empty" do
      it "returns false" do
        item = Item.new(
          ItemDescription: "i",
          Price: nil,
          CoffeeType: "c",
          BeanType: "b",
          Roastlvl: "r",
          Origin: "o",
          Category: "c"
        )
        expect(item.valid?).to be false
      end
    end

  end
end