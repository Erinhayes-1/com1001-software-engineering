RSpec.describe "Checks if function to create an employee account as an admin correctly works" do

  before(:each) do
    login(account_type: "Admin")
    visit "/admin-dashboard"
    click_on "Create Employee Account"
  end

  describe "For valid inputs" do

    context "When barista account is created with valid details" do
      it "Should correctly create the barista account" do

        email = "email@email.com"
        select("Barista", from:"data-type")
        fill_in "data-email", with: email
        fill_in "data-username", with: "name"
        click_on "Create Account"

        barista = Employee.where(Email: email).first

        expect(barista.Email).to eq(email)
        expect(barista.Name).to eq("name")
        expect(barista.Role).to eq("Barista")
        expect(barista.AccountStatus).to eq("open")
        expect(barista.authenticate("password")).to eq(true)
      end
    end

    context "When admin account is created with valid details" do
      it "Should correctly create the admin account" do
        email = "email@email.com"
        select("Admin", from:"data-type")
        fill_in "data-email", with: email
        fill_in "data-username", with: "name"
        click_on "Create Account"

        admin = Employee.where(Email: email).first
        expect(admin.Role).to eq("Admin")
      end
    end

    context "When manager account is created with valid details" do
      it "Should correctly create the manager account" do
        email = "email@email.com"
        select("Manager", from:"data-type")
        fill_in "data-email", with: email
        fill_in "data-username", with: "name"
        click_on "Create Account"

        manager = Employee.where(Email: email).first
        expect(manager.Role).to eq("Manager")
      end
    end
  end

  describe "For invalid inputs" do

    context "When barista account is created with whitespaces" do
      it "Should correctly remove the whitespaces" do

        email = "  email@email.com     "
        select("Barista", from:"data-type")
        fill_in "data-email", with: email
        fill_in "data-username", with: " name   "
        click_on "Create Account"

        barista = Employee.where(Email: email.strip).first

        expect(barista.Email).to eq(email.strip)
        expect(barista.Name).to eq("name")
        expect(barista.Role).to eq("Barista")
        expect(barista.AccountStatus).to eq("open")
        expect(barista.authenticate("password")).to eq(true)
      end
    end

    context "When barista account is created with invalid details" do
      it "Should correctly create the barista account" do

        email = ""
        select("Barista", from:"data-type")
        fill_in "data-email", with: email
        fill_in "data-username", with: ""
        click_on "Create Account"

        expect(Employee.where(Email: email).first).to eq(nil)

      end
    end
  end

end
