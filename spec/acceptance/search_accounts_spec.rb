RSpec.describe "Search for a player on admin dashboard" do
  context "when no accounts are in database" do
    it "shows no accounts" do
      visit "/admin-dashboard"
      expect(page).to have_content "No matching accounts"
    end
  end

  context "When there are players in the database" do
    it "shows a list of all the players and details" do
      visit "/admin-dashboard"
end