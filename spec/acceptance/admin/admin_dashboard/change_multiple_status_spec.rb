RSpec.describe "Checks if function to change account status for multiple accounts work correctly" do

  before(:each) do
    login(account_type: "Admin")
  end

  def setup(type: "open")
    @customer = add_test_customer_to_db(name:"customer1")
    @employee = add_test_employee_to_db(name:"employee1")

    case type.downcase
    when "suspended"
      @customer.suspend_account
      @employee.suspend_account

    when "deleted"
      @customer.delete_account
      @employee.delete_account
    end

    visit "/admin-dashboard/admin-open-accounts"
    expect(@customer.AccountStatus).to eq(type.downcase)
    expect(@employee.AccountStatus).to eq(type.downcase)
  end

  context "When select all button is pressed and accounts are suspended" do
    it "Should suspend all accounts on the open accounts page" do
      setup(type: "open")

      click_on "Select Multiple"
      click_on "Select All"
      click_on "Suspend Selected"
      expect(page).to have_content "No matching accounts"
      
      # Check if the account is suspended properly
      visit "/admin-dashboard/admin-suspended-accounts"
      @customer.reload
      @employee.reload
      expect(page).to have_link "Name: customer1"
      expect(page).to have_link "Name: employee1"
      expect(@customer.AccountStatus).to eq("suspended")
      expect(@employee.AccountStatus).to eq("suspended")
    end
  end

  context "When select all button is pressed and accounts are deleted" do
    it "Should suspend all accounts on the open accounts page" do
      setup(type: "open")

      click_on "Select Multiple"
      click_on "Select All"
      click_on "Delete Selected"
      expect(page).to have_content "No matching accounts"
      
      # Check if the account is deleted properly
      visit "/admin-dashboard/admin-deleted-accounts"
      @customer.reload
      @employee.reload
      expect(page).to have_link "Name: customer1"
      expect(page).to have_link "Name: employee1"
      expect(@customer.AccountStatus).to eq("deleted")
      expect(@employee.AccountStatus).to eq("deleted")
    end
  end

  context "When select all button is pressed and accounts are reactivate" do
    it "Should reactivate all accounts on the suspended accounts page" do
      setup(type: "suspended")
      visit "/admin-dashboard/admin-suspended-accounts"

      click_on "Select Multiple"
      click_on "Select All"
      click_on "Reactivate Selected"
      expect(page).to have_content "No matching accounts"
      
      # Check if the account is reactivated properly
      visit "/admin-dashboard/admin-open-accounts"
      @customer.reload
      @employee.reload
      expect(page).to have_link "Name: customer1"
      expect(page).to have_link "Name: employee1"
      expect(@customer.AccountStatus).to eq("open")
      expect(@employee.AccountStatus).to eq("open")
    end
  end

  context "When select all button is pressed and accounts are restored" do
    it "Should restored all accounts on the deleted accounts page" do
      setup(type: "deleted")
      visit "/admin-dashboard/admin-deleted-accounts"

      click_on "Select Multiple"
      click_on "Select All"
      click_on "Restore Selected"
      expect(page).to have_content "No matching accounts"
      
      # Check if the account is restored properly
      visit "/admin-dashboard/admin-open-accounts"
      @customer.reload
      @employee.reload
      expect(page).to have_link "Name: customer1"
      expect(page).to have_link "Name: employee1"
      expect(@customer.AccountStatus).to eq("open")
      expect(@employee.AccountStatus).to eq("open")
    end
  end

  context "When only one account is selected to be suspended" do
    it "Should only suspend that account and no other accounts" do
      setup(type: "open")

      click_on "Select Multiple"
      check "customer1"
      click_on "Suspend Selected"
      expect(page).to have_link "Name: employee1"
      
      # Check if the account is suspended properly
      visit "/admin-dashboard/admin-suspended-accounts"
      @customer.reload
      @employee.reload
      expect(page).to have_link "Name: customer1"
      expect(page).to have_no_link "Name: employee1"
      expect(@customer.AccountStatus).to eq("suspended")
      expect(@employee.AccountStatus).to eq("open")
    end
  end

  context "Check cancel select all button" do
    it "Reset the page back to normal" do
      setup(type: "open")

      click_on "Select Multiple"
      click_on "Cancel"

      expect(page).to have_content("Select Multiple")
    end
  end

  context "Check de select all button works" do
    it "De selects all items" do
      setup(type: "open")

      click_on "Select Multiple"
      click_on "Select All"
      click_on "Deselect All"
      click_on "Suspend Selected"

      expect(page).to have_link "Name: employee1"
      expect(page).to have_link "Name: customer1"
    end
  end

end
