RSpec.describe "Check if accounts are correctly displayed on admin dashboard" do
  context "When no accounts are in database" do
    it "shows no accounts on open accounts tab" do
      visit "/admin-dashboard/admin-open-accounts"
      expect(page).to have_content "No matching accounts"
    end

    it "shows no accounts on open suspended tab" do
      visit "/admin-dashboard/admin-suspended-accounts"
      expect(page).to have_content "No matching accounts"
    end
      
    it "shows no accounts on open deleted tab" do
      visit "/admin-dashboard/admin-deleted-accounts"
      expect(page).to have_content "No matching accounts"
    end
  end

  context "When there is a customer account in the database" do
    it "Displays customer information such as name and email" do
      date = Date.current
      add_test_customer_to_db(name:"bob",
                             email: "bob@mail.com",
                             password: "pass",
                             status: "open",
                             creation_date: date,
                             last_login: date
                             )
      visit "/admin-dashboard/admin-open-accounts"
      expect(page).to have_content "Name: bob"
      expect(page).to have_content "Email: bob@mail.com"
      expect(page).to have_content "Creation Date: #{date}"
      expect(page).to have_content "Most Recent Activity: #{date}"
    end
  end

  context "When there is a employee account in the database" do
    it "Displays employee information such as name and email" do
      date = Date.current
      add_test_employee_to_db(name:"test",
                             email: "test@mail.com",
                             password: "pass",
                             status: "open",
                             role: "Admin",
                             creation_date: date,
                             last_login: date
                             )
      visit "/admin-dashboard/admin-open-accounts"
      expect(page).to have_content "Name: test"
      expect(page).to have_content "Email: test@mail.com"
      expect(page).to have_content "Creation Date: #{date}"
      expect(page).to have_content "Most Recent Activity: #{date}"
    end
  end
end

