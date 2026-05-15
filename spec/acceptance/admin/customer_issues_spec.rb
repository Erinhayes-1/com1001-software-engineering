RSpec.describe "Checks if function to view and close customer tickets works as intended" do
  before(:each) do
    @customer = add_test_customer_to_db()

    #Create different tickets
    @ticket_1 = add_test_ticket_to_db(customer_id: @customer.CustomerID, assigned_queue: "Admin", issue_type: "Payment Issue")
    @ticket_2 = add_test_ticket_to_db(customer_id: @customer.CustomerID, assigned_queue: "Admin", ticket_status: "Rejected")
    @ticket_3 = add_test_ticket_to_db(customer_id: @customer.CustomerID, assigned_queue: "Admin", ticket_status: "Approved")
    @ticket_4 = add_test_ticket_to_db(customer_id: @customer.CustomerID, assigned_queue: "Admin", ticket_status: "Closed")
    @ticket_5 = add_test_ticket_to_db(customer_id: @customer.CustomerID, assigned_queue: "Barista", issue_type: "Refund Request")

    visit "/admin-dashboard"
    click_link "Customer Issues"
  end

  describe "Test issue filtering" do

    context "When there are tickets in the database and 'All' filter is applied" do
      it "Should show all tickets for admin" do
        select("All", from: "status")
        click_button "Apply Filter"

        # Have all 4 tickets (from ticket ID)
        expect(page).to have_content(1)
        expect(page).to have_content(2)
        expect(page).to have_content(3)
        expect(page).to have_content(4)
        # expect(page).to_not have_content(5)
      end
    end

    context "When there are tickets in the database and 'All' filter is applied" do
      it "Should show all tickets" do
        select("Open", from: "status")
        click_button "Apply Filter"

        # Have only open tickets show
        expect(page).to have_content(1)
      end
    end

  end
end
