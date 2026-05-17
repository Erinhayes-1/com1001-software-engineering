require_relative '../../spec_helper'

RSpec.describe "Create a new account" do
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
end