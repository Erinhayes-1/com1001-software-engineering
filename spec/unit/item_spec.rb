# Unit tests for item model
RSpec.describe Item do

  before(:each) do
    empty_database
    @tracking_id = "RA745752500UK"
    @refund_amount = 99.0

    @item = add_test_item_to_db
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
end