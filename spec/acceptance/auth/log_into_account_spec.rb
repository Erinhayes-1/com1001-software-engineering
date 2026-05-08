require_relative '../../spec_helper'

RSpec.describe "Log into existing account" do

    #Customer log in test
    context "when a customer enters their details correctly" do
        it "signs them in" do

            empty_database
            @customer = add_test_customer_to_db()
            puts @customer.Email
            puts @customer.Password
             
            visit '/log-in'
            fill_in 'email', with: 'test@test.com'
            fill_in 'password', with: 'password'

            click_button 'submit'
            expect(page.status_code).to eq(200)
            # expect(current_path).to eq("/customer-dashboard")
        end
    end

    context "when an admin enters their details correctly" do
        it "signs them in" do
            visit '/log-in'
            fill_in 'email', with: 'JohnPork@gmail.com'
            fill_in 'password', with: 'password'

            click_button 'submit'
            expect(current_path).to eq("/admin-dashboard/admin-open-accounts")
        end
    end

    context "when a manager enters their details correctly" do
        it "signs them in" do
            visit '/log-in'
            fill_in 'email', with: 'taylor24@gmail.com'
            fill_in 'password', with: 'manager111'

            click_button 'submit'
            expect(current_path).to eq("/manager-dashboard")
        end
    end

    context "when a barista enters their details correctly" do
        it "signs them in" do
            visit '/log-in'
            fill_in 'email', with: 'alex12@gmail.com'
            fill_in 'password', with: 'barista123'

            click_button 'submit'
            expect(current_path).to eq("/barista-dashboard")
        end
    end
end