require_relative '../../spec_helper'

RSpec.describe "Access landing page" do
    context "as a logged out user" do
        it "doesn't let them access the admin dashboard" do
            visit '/admin-dashboard'
            expect(current_path).to eq('/')
        end

        it "doesn't let them access the manager dashboard" do
            visit '/manager-dashboard'
            expect(current_path).to eq('/')
        end

        it "doesn't let them access the barista dashboard" do
            visit '/barista-dashboard'
            expect(current_path).to eq('/')
        end

        it "doesn't let them access the customer dashboard" do
            visit '/customer-dashboard'
            expect(current_path).to eq('/')
        end
    end

end