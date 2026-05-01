RSpec.describe "Check if accounts are correctly displayed on admin dashboard when filtered" do
  context "When no filters are selected" do
    it "shows no accounts" do
      date = Date.current
      add_test_customer_to_db(name:"customer1")
      add_test_employee_to_db(name:"admin1",
                        role: "Admin"
                        )
      add_test_employee_to_db(name:"manager1",
                        role: "Manager",
                        id: 2
                        )
      add_test_employee_to_db(name:"barista1",
                        role: "Barista",
                        id: 3
                        )
      visit "/admin-dashboard/admin-open-accounts"
      uncheck "customer_check"
      uncheck "manager_check"
      uncheck "admin_check"
      uncheck "barista_check"
      click_on "Filter"

      expect(page).to have_content "No matching accounts"
    end
  end

  context "When all filters are selected" do
    it "shows all accounts" do
      date = Date.current
      add_test_customer_to_db(name:"customer1")
      add_test_employee_to_db(name:"admin1",
                        status: "open",
                        role: "Admin"
                        )
      add_test_employee_to_db(name:"manager1",
                        role: "Manager",
                        id: 2
                        )
      add_test_employee_to_db(name:"barista1",
                        role: "Barista",
                        id: 3
                        )
      visit "/admin-dashboard/admin-open-accounts"
      check "customer_check"
      check "manager_check"
      check "admin_check"
      check "barista_check"
      click_on "Filter"

      expect(page).to have_link "Name: customer1"
      expect(page).to have_link "Name: admin1"
      expect(page).to have_link "Name: barista1"
      expect(page).to have_link "Name: manager1"
    end
  end

  context "When customer filter is selected" do
    it "shows only customer accounts" do
      date = Date.current
      add_test_customer_to_db(name:"customer1")
      add_test_employee_to_db(name:"admin1",
                        status: "open",
                        role: "Admin"
                        )
      add_test_employee_to_db(name:"manager1",
                        role: "Manager",
                        id: 2
                        )
      add_test_employee_to_db(name:"barista1",
                        role: "Barista",
                        id: 3
                        )
      visit "/admin-dashboard/admin-open-accounts"
      check "customer_check"
      uncheck "manager_check"
      uncheck "admin_check"
      uncheck "barista_check"
      click_on "Filter"

      expect(page).to have_link "Name: customer1"
      expect(page).to have_no_link "Name: admin1"
      expect(page).to have_no_link "Name: barista1"
      expect(page).to have_no_link "Name: manager1"
    end
  end

  context "When admin and barista filter is selected" do
    it "shows only admin and barista accounts" do
      date = Date.current
      add_test_customer_to_db(name:"customer1")
      add_test_employee_to_db(name:"admin1",
                        status: "open",
                        role: "Admin"
                        )
      add_test_employee_to_db(name:"manager1",
                        role: "Manager",
                        id: 2
                        )
      add_test_employee_to_db(name:"barista1",
                        role: "Barista",
                        id: 3
                        )
      visit "/admin-dashboard/admin-open-accounts"
      uncheck "customer_check"
      uncheck "manager_check"
      check "admin_check"
      check "barista_check"
      click_on "Filter"

      expect(page).to have_no_link "Name: customer1"
      expect(page).to have_link "Name: admin1"
      expect(page).to have_link "Name: barista1"
      expect(page).to have_no_link "Name: manager1"
    end
  end

  context "Check if clear filter button works" do 
    it "should select all filters when pressed" do
      visit "/admin-dashboard/admin-open-accounts"
      uncheck "customer_check"
      click_on "Clear Filters"

      expect(page).to have_checked_field "customer_check"
      expect(page).to have_checked_field "barista_check"
      expect(page).to have_checked_field "admin_check"
      expect(page).to have_checked_field "manager_check"
    end
  end
end