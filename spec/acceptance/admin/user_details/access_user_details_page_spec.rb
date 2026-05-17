RSpec.describe "Checks if an account link is pressed on admin dashboard will correctly visit user details page" do

  before(:each) do
    login(account_type: "Admin")
  end
  
  context "When customer link is pressed" do
    it "Take the customer to user details page that will have their details" do
      # Create account and make sure it is setup properly
      customer = add_test_customer_to_db(name:"customer1")
      visit "/admin-dashboard"
      click_link "customer1"
      expect(page).to have_content("Username: #{customer.Name}")
      expect(page).to have_content("Email: #{customer.Email}")
      expect(page).to have_content("Account Status: #{customer.AccountStatus}")
      expect(page).to have_content("Last Login: #{customer.LastLoginTime.to_date} at #{customer.LastLoginTime.strftime("%H:%M")}")
      expect(page).to have_content("Account creation date: #{customer.AccountCreationDate.to_date}")
      expect(page).to have_content("Password: #{customer.Password.first(10)}")
    end
  end

  context "When employee link is pressed" do
    it "Take the employee to user details page that will have their details" do
      # Create account and make sure it is setup properly
      employee = add_test_employee_to_db(name:"employee1")
      visit "/admin-dashboard"
      click_link "employee1"
      expect(page).to have_content("Username: #{employee.Name}")
      expect(page).to have_content("Email: #{employee.Email}")
      expect(page).to have_content("Account Status: #{employee.AccountStatus}")
      expect(page).to have_content("Last Login: #{employee.LastLoginTime.to_date} at #{employee.LastLoginTime.strftime("%H:%M")}")
      expect(page).to have_content("Account creation date: #{employee.AccountCreationDate.to_date}")
      expect(page).to have_content("Password: #{employee.Password.first(10)}")
    end
  end
end