require_relative '../../spec_helper'

RSpec.describe "Log into existing account" do

    #Customer log in test
    context "when a customer enters their details correctly" do
        it "signs them in" do

            empty_database
            @customer = add_test_customer_to_db()
             
            visit '/log-in'
            fill_in 'email', with: 'test@test.com'
            fill_in 'password', with: 'password'

            click_button 'submit'
            expect(current_path).to eq("/customer-dashboard")
        end
    end

    context "when an admin enters their details correctly" do
        it "signs them in" do
            empty_database
            @admin = add_test_employee_to_db(role: "Admin")
            
            visit '/log-in'
            fill_in 'email', with: 'test@test.com'
            fill_in 'password', with: 'password'

            click_button 'submit'
            expect(current_path).to eq("/admin-dashboard/admin-open-accounts")
        end
    end

    context "when a manager enters their details correctly" do
        it "signs them in" do
            empty_database
            @manager = add_test_employee_to_db(role: "Manager")

            visit '/log-in'
            fill_in 'email', with: 'test@test.com'
            fill_in 'password', with: 'password'

            click_button 'submit'
            expect(current_path).to eq("/manager-dashboard")
        end
    end

    context "when a barista enters their details correctly" do
        it "signs them in" do
            empty_database
            @barista = add_test_employee_to_db(role: "Barista")

            visit '/log-in'
            fill_in 'email', with: 'test@test.com'
            fill_in 'password', with: 'password'

            click_button 'submit'
            expect(current_path).to eq("/barista-dashboard")
        end
    end

    context "when a customer enters their details incorrectly" do
        it "doesn't log them in" do
            empty_database
            @customer = add_test_customer_to_db

            visit 'log-in'
            fill_in 'email', with: @customer.Email
            fill_in 'password', with: "TheWrongPassword"

            click_button 'submit'
            expect(current_path).to eq('/log-in')
        end
    end
end