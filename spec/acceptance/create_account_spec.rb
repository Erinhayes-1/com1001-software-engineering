require_relative '../spec_helper'

RSpec.describe "Create a new account" do
    context "when user doesn't already have an account" do
        it "allows use to create one" do
            visit "/sign-up"
        end
    end
end