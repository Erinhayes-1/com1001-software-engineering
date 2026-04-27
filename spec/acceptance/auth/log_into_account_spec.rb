require_relative '../../spec/helper'

RSpec.describe "Log into existing account" do
    context "When user already has an account" do
        it "signs them in" do
            visit 'log-in'
        end
    end
end