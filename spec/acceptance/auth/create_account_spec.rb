require_relative '../../spec_helper'

RSpec.describe "Create a new account" do
    context "when user doesn't already have an account" do
        it "allows user to create one" do
            visit "/sign-up"

            fill_in 'email', with: 'Test'
            fill_in 'password', with: 'TestPassword'
            fill_in 'allergies', with: 'Nuts'

            click_button 'button'

            expect(current_path).to eq("/customer-dashboard")
        end
    end
end