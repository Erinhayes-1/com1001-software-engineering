RSpec.describe "Checks if function to change account status for multiple accounts work correctly" do

  before(:each) do
    login(account_type: "Admin")
  end

  context "When select all button is pressed and accounts are suspended" do
    it "Should suspend all accounts on the open accounts page" do
      customer = add_test_customer_to_db(name:"customer1")
      employee = add_test_employee_to_db(name:"employee1")
      visit "/admin-dashboard"
      expect(page).to have_link "Name: customer1"
      expect(page).to have_link "Name: employee1"
      expect(customer.AccountStatus).to eq("open")
      expect(employee.AccountStatus).to eq("open")
      click_on "Select Multiple"
      click_on "Select All"
      click_on "Suspend Selected"
      expect(page).to have_content "No matching accounts"
      
      # Check if the account is suspended properly
      visit "/admin-dashboard/admin-suspended-accounts"
      customer.reload
      employee.reload
      expect(page).to have_link "Name: customer1"
      expect(page).to have_link "Name: employee1"
      expect(customer.AccountStatus).to eq("suspended")
      expect(employee.AccountStatus).to eq("suspended")
    end
  end

  context "When select all button is pressed and accounts are deleted" do
    it "Should suspend all accounts on the open accounts page" do
      customer = add_test_customer_to_db(name:"customer1")
      employee = add_test_employee_to_db(name:"employee1")
      visit "/admin-dashboard"
      expect(page).to have_link "Name: customer1"
      expect(page).to have_link "Name: employee1"
      expect(customer.AccountStatus).to eq("open")
      expect(employee.AccountStatus).to eq("open")
      click_on "Select Multiple"
      click_on "Select All"
      click_on "Delete Selected"
      expect(page).to have_content "No matching accounts"
      
      # Check if the account is deleted properly
      visit "/admin-dashboard/admin-deleted-accounts"
      customer.reload
      employee.reload
      expect(page).to have_link "Name: customer1"
      expect(page).to have_link "Name: employee1"
      expect(customer.AccountStatus).to eq("deleted")
      expect(employee.AccountStatus).to eq("deleted")
    end
  end

  context "When select all button is pressed and accounts are reactivate" do
    it "Should reactivate all accounts on the suspended accounts page" do
      customer = add_test_customer_to_db(name:"customer1", status:"suspended")
      employee = add_test_employee_to_db(name:"employee1", status:"suspended")
      visit "/admin-dashboard/admin-suspended-accounts"
      expect(page).to have_link "Name: customer1"
      expect(page).to have_link "Name: employee1"
      expect(customer.AccountStatus).to eq("suspended")
      expect(employee.AccountStatus).to eq("suspended")
      click_on "Select Multiple"
      click_on "Select All"
      click_on "Reactivate Selected"
      expect(page).to have_content "No matching accounts"
      
      # Check if the account is reactivated properly
      visit "/admin-dashboard/admin-open-accounts"
      customer.reload
      employee.reload
      expect(page).to have_link "Name: customer1"
      expect(page).to have_link "Name: employee1"
      expect(customer.AccountStatus).to eq("open")
      expect(employee.AccountStatus).to eq("open")
    end
  end

  context "When select all button is pressed and accounts are restored" do
    it "Should restored all accounts on the deleted accounts page" do
      customer = add_test_customer_to_db(name:"customer1", status:"deleted")
      employee = add_test_employee_to_db(name:"employee1", status:"deleted")
      visit "/admin-dashboard/admin-deleted-accounts"
      expect(page).to have_link "Name: customer1"
      expect(page).to have_link "Name: employee1"
      expect(customer.AccountStatus).to eq("deleted")
      expect(employee.AccountStatus).to eq("deleted")
      click_on "Select Multiple"
      click_on "Select All"
      click_on "Restore Selected"
      expect(page).to have_content "No matching accounts"
      
      # Check if the account is restored properly
      visit "/admin-dashboard/admin-open-accounts"
      customer.reload
      employee.reload
      expect(page).to have_link "Name: customer1"
      expect(page).to have_link "Name: employee1"
      expect(customer.AccountStatus).to eq("open")
      expect(employee.AccountStatus).to eq("open")
    end
  end

  context "When only one account is selected to be suspended" do
    it "Should only suspend that account and no other accounts" do
      customer = add_test_customer_to_db(name:"customer1")
      employee = add_test_employee_to_db(name:"employee1")
      visit "/admin-dashboard/admin-open-accounts"
      expect(page).to have_link "Name: customer1"
      expect(page).to have_link "Name: employee1"
      expect(customer.AccountStatus).to eq("open")
      expect(employee.AccountStatus).to eq("open")
      click_on "Select Multiple"
      check "customer1"
      click_on "Suspend Selected"
      expect(page).to have_link "Name: employee1"
      
      # Check if the account is suspended properly
      visit "/admin-dashboard/admin-suspended-accounts"
      customer.reload
      employee.reload
      expect(page).to have_link "Name: customer1"
      expect(page).to have_no_link "Name: employee1"
      expect(customer.AccountStatus).to eq("suspended")
      expect(employee.AccountStatus).to eq("open")
    end
  end
end
