RSpec.describe "Check if modification of payment/refund status and payment type correctly work" do

  before(:each) do
    @customer = refunds_acceptance_tests
    @order = Order.where(CustomerID: @customer.CustomerID).first
    @refund = Refund.where(CustomerID: @customer.CustomerID).first
    @payment = Payment.where(OrderID: @order.OrderID).first
    login(account_type: "Admin")
    click_link "Name: #{@customer.Name}"
  end

  describe "Modifying refunds" do
    before(:each) do
      click_link "Refunds"
      click_link "id=#{@refund.RefundID}"
      click_link "Update Refund"
    end

    context "When refund status is modified" do
      it "Should correctly change the refund status" do
        # Make sure refund status isn't already rejected
        @refund.update(RefundStatus: "status")
        select("Rejected", from: "status")
        click_button "Update refund"

        @refund.reload
        expect(@refund.RefundStatus).to eq("Rejected")
      end
    end

    context "When refund reason is changed" do
      it "Should correctly change the refund reason" do
        fill_in("reason", with: "test_reason")
        click_button "Update refund"

        @refund.reload
        expect(@refund.Reason).to eq("test_reason")
      end
    end

    context "When refund reason input is blank" do
      it "Should not change the reason" do
        @refund.update(Reason: "test_reason")

        fill_in("reason", with: "")
        click_button "Update refund"

        @refund.reload
        expect(@refund.Reason).to eq("test_reason")
      end
    end

    context "When there are whitespaces at start and end" do
      it "Should correctly remove them" do
        fill_in("reason", with: "  test_reason ")
        click_button "Update refund"

        @refund.reload
        expect(@refund.Reason).to eq("test_reason")
      end
    end

  end

  describe "Modifying payments" do
    before(:each) do
      click_link "Payments"
      click_link "id=#{@payment.PaymentID}"
      click_link "Update Payment"
    end

    context "When payment status and method is modified" do
      it "Should correctly change both in database" do
        # Make sure payment status isn't already what it is changed to
        @payment.update(PaymentStatus: "status")
        @payment.update(PaymentMethod: "method")

        select("Pending", from: "status-update")
        select("Cash", from: "method-update")
        click_button "Update payment"

        @payment.reload
        expect(@payment.PaymentStatus).to eq("Pending")
        expect(@payment.PaymentMethod).to eq("Cash")
      end
    end
  end

end
