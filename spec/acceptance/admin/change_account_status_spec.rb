RSpec.describe "Checks if buttons to change account status (delete/suspend/reactivate) work correctly" do
  
  context "When suspend button is pressed on open accounts tab for customer" do
    it "Account status should be set to suspended and the account should be moved to suspended tab" do
      # Create account and make sure it is setup properly
      customer = add_test_customer_to_db(name:"customer1")
      visit "/admin-dashboard"
      expect(page).to have_link "Name: customer1"
      expect(customer.AccountStatus).to eq("open")
      # Make sure account is correctly removed from page
      click_on "Suspend"
      expect(page).to have_content "No matching accounts"
      
      # Check if the account is suspended properly
      visit "/admin-dashboard/admin-suspended-accounts"
      customer.reload
      expect(page).to have_link "Name: customer1"
      expect(customer.AccountStatus).to eq("suspended")
    end
  end

  context "When suspend button is pressed on open accounts tab for employee" do
    it "Account status should be set to suspended and the account should be moved to suspended tab" do
      # Create account and make sure it is setup properly
      employee = add_test_employee_to_db(name:"employee1")
      visit "/admin-dashboard"
      expect(page).to have_link "Name: employee1"
      expect(employee.AccountStatus).to eq("open")
      # Make sure account is correctly removed from page
      click_on "Suspend"
      expect(page).to have_content "No matching accounts"
      
      # Check if the account is suspended properly
      visit "/admin-dashboard/admin-suspended-accounts"
      employee.reload
      expect(page).to have_link "Name: employee1"
      expect(employee.AccountStatus).to eq("suspended")
    end
  end

  context "When delete button is pressed on open accounts tab for customer" do
    it "Account status should be set to deleted and the account should be moved to deleted tab" do
      # Create account and make sure it is setup properly
      customer = add_test_customer_to_db(name:"customer1")
      visit "/admin-dashboard"
      expect(page).to have_link "Name: customer1"
      expect(customer.AccountStatus).to eq("open")
      # Make sure account is correctly removed from page
      click_on "Delete"
      expect(page).to have_content "No matching accounts"

      # Check if the account is deleted properly
      visit "/admin-dashboard/admin-deleted-accounts"
      customer.reload
      expect(page).to have_link "Name: customer1"
      expect(customer.AccountStatus).to eq("deleted")
    end
  end

  context "When delete button is pressed on open accounts tab for employee" do
    it "Account status should be set to deleted and the account should be moved to deleted tab" do
      # Create account and make sure it is setup properly
      employee = add_test_employee_to_db(name:"employee1")
      visit "/admin-dashboard"
      expect(page).to have_link "Name: employee1"
      expect(employee.AccountStatus).to eq("open")
      # Make sure account is correctly removed from page
      click_on "Delete"
      expect(page).to have_content "No matching accounts"

      # Check if the account is deleted properly
      visit "/admin-dashboard/admin-deleted-accounts"
      employee.reload
      expect(page).to have_link "Name: employee1"
      expect(employee.AccountStatus).to eq("deleted")
    end
  end

  context "When reactivate button is pressed on suspended accounts tab for customer" do
    it "Account status should be set to open and the account should be moved to open tab" do
      # Create account and make sure it is setup properly
      customer = add_test_customer_to_db(name:"customer1", status:"suspended")
      visit "/admin-dashboard/admin-suspended-accounts"
      expect(page).to have_link "Name: customer1"
      expect(customer.AccountStatus).to eq("suspended")
      # Make sure account is correctly removed from page
      click_on "Reactivate"
      expect(page).to have_content "No matching accounts"

      # Check if the account is reactivated properly
      visit "/admin-dashboard/admin-open-accounts"
      expect(page).to have_link "Name: customer1"
      customer.reload
      expect(customer.AccountStatus).to eq("open")
    end
  end

  context "When reactivate button is pressed on suspended accounts tab for employee" do
    it "Account status should be set to open and the account should be moved to open tab" do
      # Create account and make sure it is setup properly
      employee = add_test_employee_to_db(name:"employee1", status:"suspended")
      visit "/admin-dashboard/admin-suspended-accounts"
      expect(page).to have_link "Name: employee1"
      expect(employee.AccountStatus).to eq("suspended")
      # Make sure account is correctly removed from page
      click_on "Reactivate"
      expect(page).to have_content "No matching accounts"

      # Check if the account is reactivated properly
      visit "/admin-dashboard/admin-open-accounts"
      expect(page).to have_link "Name: employee1"
      employee.reload
      expect(employee.AccountStatus).to eq("open")
    end
  end

  context "When restore button is pressed on deleted accounts tab for customer" do
    it "Account status should be set to open and the account should be moved to open tab" do
      # Create account and make sure it is setup properly
      customer = add_test_customer_to_db(name:"customer1", status:"deleted")
      visit "/admin-dashboard/admin-deleted-accounts"
      expect(page).to have_link "Name: customer1"
      expect(customer.AccountStatus).to eq("deleted")
      # Make sure account is correctly removed from page
      click_on "Restore"
      expect(page).to have_content "No matching accounts"

      # Check if the account is reactivated properly
      visit "/admin-dashboard/admin-open-accounts"
      expect(page).to have_link "Name: customer1"
      customer.reload
      expect(customer.AccountStatus).to eq("open")
    end
  end

  context "When restore button is pressed on deleted accounts tab for employee" do
    it "Account status should be set to open and the account should be moved to open tab" do
      # Create account and make sure it is setup properly
      employee = add_test_employee_to_db(name:"employee1", status:"deleted")
      visit "/admin-dashboard/admin-deleted-accounts"
      expect(page).to have_link "Name: employee1"
      expect(employee.AccountStatus).to eq("deleted")
      # Make sure account is correctly removed from page
      click_on "Restore"
      expect(page).to have_content "No matching accounts"

      # Check if the account is reactivated properly
      visit "/admin-dashboard/admin-open-accounts"
      expect(page).to have_link "Name: employee1"
      employee.reload
      expect(employee.AccountStatus).to eq("open")
    end
  end
end
