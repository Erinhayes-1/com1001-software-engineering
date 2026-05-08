require_relative '../../spec_helper'

RSpec.describe "Log into existing account" do

    #Customer log in test
    context "when a customer enters their details correctly" do
        it "signs them in" do
            visit '/log-in'
            fill_in 'email', with: 'TestUser@gmail.com'
            fill_in 'password', with: 'TestUser'

            click_button 'submit'
            expect(current_path).to eq("/customer-dashboard")
        end
    end

end