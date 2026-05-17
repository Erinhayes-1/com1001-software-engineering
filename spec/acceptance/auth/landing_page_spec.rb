require_relative '../../spec_helper'

RSpec.describe "Access landing page" do
    context "as a logged out user" do
        it "doesn't let them access the admin dashboard" do
            visit '/admin-dashboard'
            expect(current_path).to eq('/')
        end
    end
end