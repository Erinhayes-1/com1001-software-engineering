#Acceptance tests for landing page

RSpec.describe "Landing Page" do

    #clear test db
    before(:each) do
        empty_database
        visit "/"
    end

    context "Nav bar" do

        it "displays brand name" do
            expect(page).to have_content("Badly Brewed Coffee")
        end

        it "provides buttons to sign up, log in and customer help" do
            expect(page).to have_link("Sign up", href: "/sign-up")
            expect(page).to have_link("Log in", href: "/log-in")
            expect(page).to have_link("Customer Help", href: "/customer-help")
        end
    end

    context "Hero section" do

        it "shows main tagline" do
            expect(page).to have_content("Proper Coffee. No Fuss")
        end

        it "shows introductory description" do
            expect(page).to have_content("Freshly Roasted Beans")
        end

        it "provides access to the menu pages" do
            expect(page).to have_link("The Menu", href: "customer-dashboard/in-store-item-menu")
            expect(page).to have_link("Our Beans", href: "customer-dashboard/beans-menu")
        end
    end

    context "loyalty widget" do

        it "prompts the user to log in when not authenticated" do
            expect(page).to have_content("Log in to see your stamp count.")
        end

        it "shows stamp count when logged in" do
            customer = add_test_customer_to_db
            loyalty = add_test_loyalty_to_db(customer_id: customer.CustomerID, stamp_count: 4)

            login_as_customer(customer)

            visit "/"

            expect(page).to have_content("4 / 10 stamps")
            expect(page).to have_content("6 more until a free drink.")
        end

        it "shows free drink message when stamp count is 10" do
            customer = add_test_customer_to_db
            loyalty = add_test_loyalty_to_db(customer_id: customer.CustomerID, stamp_count: 10)

            login_as_customer(customer)

            visit "/"

            expect(page).to have_content("Free drink ready")
        end
    end
end
