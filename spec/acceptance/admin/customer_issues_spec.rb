RSpec.describe "Checks if function to view and close customer tickets works as intended" do
  before(:each) do
    @customer = add_test_customer_to_db()

    #Create different tickets
    # @ticket_1 = add_test_ticket_to_db(customer_id: @customer.CustomerID, assigned_queue: "Admin", issue_type: "Payment Issue")
    # @ticket_2 = add_test_ticket_to_db(customer_id: @customer.CustomerID, assigned_queue: "Admin", ticket_status: "Rejected")
    # @ticket_3 = add_test_ticket_to_db(customer_id: @customer.CustomerID, assigned_queue: "Admin", ticket_status: "Approved")
    # @ticket_3 = add_test_ticket_to_db(customer_id: @customer.CustomerID, assigned_queue: "Admin", ticket_status: "Closed")
    # @ticket_4 = add_test_ticket_to_db(customer_id: @customer.CustomerID, assigned_queue: "Barista")

    visit "/admin-dashboard"
    click_link "Customer_issues"
  end

  describe "Test issue filtering" do

    context "When there are tickets in the database and 'All' filter is applied" do
      it "Should show all tickets" do
        select("All", from: "status")
        click_link "Apply Filter"

        # # Have all 4 tickets (from ticket ID)
        # expect(page).to have_content(1)
        # expect(page).to have_content(2)
        # expect(page).to have_content(3)
        # expect(page).to have_content(4)
      end
    end

  end
end
