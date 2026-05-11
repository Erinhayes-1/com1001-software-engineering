# Unit tests for employee model

RSpec.describe Customer do

    before(:each) do
        empty_database
        @password = "pass"
        @employee = add_test_employee_to_db(password: @password)
    end


    describe "Testing change account status methods" do
      
      context "When account is suspended and was open" do
        it "Should change the account status to suspended" do
          @employee.suspend_account
          expect(@employee.AccountStatus).to eq("suspended")
        end
      end

      context "When account is deleted and was open" do
        it "Should change the account status to deleted" do
          @employee.delete_account
          expect(@employee.AccountStatus).to eq("deleted")
        end
      end

      context "When account is reactivated and was deleted" do
        it "Should change the account status to open" do
          @employee.AccountStatus = "deleted"
          @employee.reactivate_account
          expect(@employee.AccountStatus).to eq("open")
        end
      end

      context "When account is deleted and was already deleted" do
        it "Should kepp the account status at deleted" do
          @employee.AccountStatus = "deleted"
          @employee.delete_account
          expect(@employee.AccountStatus).to eq("deleted")
        end
      end

    end


    # Validation
    describe "Tests id_exists method" do

      context "When input id exists (valid)" do
        it "returns true" do
          expect(Employee.id_exists?(@employee.EmployeeID)).to eq(true)
        end
      end

      context "When input id does not exist (invalid)" do
        it "returns false" do
          expect(Employee.id_exists?(1000)).to eq(false)
        end
      end

      context "When input id is an empty string (invalid)" do
        it "returns false" do
          expect(Employee.id_exists?("")).to eq(false)
        end
      end

    context "When an input is a string (invalid)" do
      it "returns false" do
        expect(Employee.id_exists?("test")).to eq(false)
      end
    end

    context "When an input is nil (invalid)" do
      it "returns false" do
        expect(Employee.id_exists?(nil)).to eq(false)
      end
    end

  end


  describe "Password encryption" do

    describe "Tests authenticate method with input password" do

      context "When input password is equal to the user password" do
        it "returns true" do
          expect(@employee.authenticate(@password)).to eq(true)
        end
      end
      
      context "When an input password is not equal to employee password" do
        it "returns false" do
          pass = "pass123"
          expect(@employee.authenticate(pass)).to eq(false)
        end
      end

    end

    describe "Tests if password is encrypted and decrypted correctly" do

      context "When input password to authenticate is the same as employee password" do
        it "Returns true" do
          pass = "password"
          @employee.Password = Customer.encrypt_password(pass)
          expect(@employee.authenticate(pass)).to eq(true)
        end
      end

      context "When input password to authenticate is different to employee password" do
        it "Returns false" do
          pass = "password"
          @employee.Password = Customer.encrypt_password(pass)
          expect(@employee.authenticate("pass")).to eq(false)
        end
      end

    end
  end
end