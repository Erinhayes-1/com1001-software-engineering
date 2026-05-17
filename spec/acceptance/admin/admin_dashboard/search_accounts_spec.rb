RSpec.describe "Check if accounts are correctly displayed on admin dashboard when searched" do

  before(:each) do
    login(account_type: "Admin")
  end

  context "When nothing is input into search bar" do
    it "shows all accounts" do
      date = Date.current
      add_test_customer_to_db(name:"bob",
                        email: "bob@mail.com",
                        password: "pass",
                        status: "open",
                        creation_date: date,
                        last_login: date
                        )
      visit "/admin-dashboard/admin-open-accounts"
      fill_in "account_search_field", with: ""
      click_on "Search"
      expect(page).to have_link "bob"
    end
  end
  
  context "When a letter input in search bar is not in the name of an account" do
    it "shows no accounts" do
      date = Date.current
      add_test_customer_to_db(name:"bob",
                        email: "bob@mail.com",
                        password: "pass",
                        status: "open",
                        creation_date: date,
                        last_login: date
                        )
      visit "/admin-dashboard/admin-open-accounts"
      fill_in "account_search_field", with: "x"
      click_on "Search"
      expect(page).to have_content "No matching accounts"
    end
  end

  context "When a letter input in search bar is in the name of an account" do
    it "shows accounts with that letter" do
      date = Date.current
      add_test_customer_to_db(name:"bob",
                        email: "bob@mail.com",
                        password: "pass",
                        status: "open",
                        creation_date: date,
                        last_login: date
                        )
      visit "/admin-dashboard/admin-open-accounts"
      fill_in "account_search_field", with: "o"
      click_on "Search"
      expect(page).to have_link "bob"
    end
  end

  context "When a name is input in capitals" do
    it "shows accounts with that name" do
      date = Date.current
      add_test_customer_to_db(name:"bob",
                        email: "bob@mail.com",
                        password: "pass",
                        status: "open",
                        creation_date: date,
                        last_login: date
                        )
      visit "/admin-dashboard/admin-open-accounts"
      fill_in "account_search_field", with: "BOB"
      click_on "Search"
      expect(page).to have_link "bob"
    end
  end

  context "When an input has whitespaces" do
    it "shows correct accounts containing that input in name" do
      date = Date.current
      add_test_customer_to_db(name:"bob",
                        email: "bob@mail.com",
                        password: "pass",
                        status: "open",
                        creation_date: date,
                        last_login: date
                        )
      visit "/admin-dashboard/admin-open-accounts"
      fill_in "account_search_field", with: "   b   "
      click_on "Search"
      expect(page).to have_link "bob"
    end
  end

end