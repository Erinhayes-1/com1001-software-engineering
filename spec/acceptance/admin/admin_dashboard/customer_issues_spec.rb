RSpec.describe "Checks if function to view and close customer tickets works as intended" do
  before(:each) do
    @customer = add_test_customer_to_db()
    
    #Create different tickets
    @ticket_1 = add_test_ticket_to_db(customer_id: @customer.CustomerID, 
    assigned_queue: "Admin", 
    issue_type: "Payment Issue", 
    query: "ticket1")

    @ticket_2 = add_test_ticket_to_db(customer_id: @customer.CustomerID, 
    assigned_queue: "Admin", 
    ticket_status: "Rejected",
    query: "ticket2")

    @ticket_3 = add_test_ticket_to_db(customer_id: @customer.CustomerID,
     assigned_queue: "Admin", 
     ticket_status: "Approved",
     query: "ticket3")

    @ticket_4 = add_test_ticket_to_db(customer_id: @customer.CustomerID,
     assigned_queue: "Barista",
      issue_type: "Refund Request",
      query: "ticket4")

    login(account_type: "Admin")
    click_link "Customer Issues"
  end

  describe "Test issue filtering" do

    context "When there are tickets in the database and 'All' filter is applied" do
      it "Should show all tickets for admin" do
        select("All", from: "status")
        click_button "Apply Filter"

        # Have all 4 tickets (from ticket ID)
        expect(page).to have_content("ticket1")
        expect(page).to have_content("ticket2")
        expect(page).to have_content("ticket3")
        expect(page).to_not have_content("ticket4")
      end
    end

    context "When there are tickets in the database and 'pending' filter is applied" do
      it "Should show only pending tickets" do
        select("Pending", from: "status")
        click_button "Apply Filter"

        # Have only open tickets show
        expect(page).to have_content("ticket1")
        expect(page).to_not have_content("ticket2")
      end
    end

    context "When there are tickets in the database and 'rejected' filter is applied" do
      it "Should show only rejected tickets" do
        select("Rejected", from: "status")
        click_button "Apply Filter"

        # Have only open tickets show
        expect(page).to have_content("ticket2")
        expect(page).to_not have_content("ticket3")
      end
    end

    context "When there are tickets in the database and 'Approved' filter is applied" do
      it "Should show only Approved tickets" do
        select("Approved", from: "status")
        click_button "Apply Filter"

        # Have only open tickets show
        expect(page).to have_content("ticket3")
        expect(page).to_not have_content("ticket2")
      end
    end

  end

  describe "Test changing status" do

    context "Change status to open" do
      it "Should update the status in the database" do
        select("Open", from: "ticket-#{@ticket_1.TicketID}")
        click_button "apply-#{@ticket_1.TicketID}"

        @ticket_1.reload
        expect(@ticket_1.TicketStatus).to eq("Open")
      end
    end

    context "Change status to Approved" do
      it "Should update the status in the database" do
        select("Approved", from: "ticket-#{@ticket_1.TicketID}")
        click_button "apply-#{@ticket_1.TicketID}"

        @ticket_1.reload
        expect(@ticket_1.TicketStatus).to eq("Approved")
      end
    end

    context "Change status to Rejected" do
      it "Should update the status in the database" do
        select("Rejected", from: "ticket-#{@ticket_1.TicketID}")
        click_button "apply-#{@ticket_1.TicketID}"

        @ticket_1.reload
        expect(@ticket_1.TicketStatus).to eq("Rejected")
      end
    end

    context "Change status to Closed" do
      it "Should update the status in the database" do
        select("Closed", from: "ticket-#{@ticket_1.TicketID}")
        click_button "apply-#{@ticket_1.TicketID}"

        @ticket_1.reload
        expect(@ticket_1.TicketStatus).to eq("Closed")
      end
    end

  end
end
