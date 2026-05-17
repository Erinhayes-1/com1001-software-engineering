require_relative '../../spec_helper'

RSpec.describe "Create a new account" do

    # context "if a customer is already logged in" do
    #     it "redirects them to home" do
    #         empty_database
    #         @customer = add_test_customer_to_db

    #         login_as_customer(@customer)
    #         # expect(current_path).to eq('/customer-dashboard')

    #         visit '/sign-up'


    #         # expect(@customer.Email).to eq('test@test.com')
    #         expect(current_path).to eq('/customer-dashboard')

    #     end
    # end

    context "when user doesn't already have an account" do
        it "allows user to create one" do
            visit "/sign-up"

            fill_in 'name', with: 'Test'
            fill_in 'email', with: 'Test@test.com'
            fill_in 'password', with: 'TestPassword'
            select 'Nuts', from: 'allergy-select'

            click_button 'button'

            expect(current_path).to eq("/customer-dashboard")
        end
    end

    context "when user is trying to sign up using an email that already is being used" do
        it "doesn't allow them to sign up" do

            empty_database
            @customer = add_test_customer_to_db

            visit "/sign-up"

            fill_in 'name', with: "Test"
            fill_in 'email', with: @customer.Email
            fill_in 'password', with: 'password'
            select 'Nuts', from: 'allergy-select'

            click_button 'button'

            expect(page).to have_css("p", text: "An account with that email already exists")
        end
    end

    context "when a user doesn't put in enough details" do
        it "doesn't allow them to sign up" do
            visit '/sign-up'

            fill_in 'email', with: 'Test'
            fill_in 'password', with: 'Password'
            select 'Nuts', from: 'allergy-select'

            click_button 'button'

            expect(page).to have_css("p", text: "Invalid email or password")
        end
    end
end