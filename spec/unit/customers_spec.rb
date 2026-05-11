# Unit tests for customer model
RSpec.describe Customer do

    before(:each) do
        empty_database
        @password = "pass"
        @customer = add_test_customer_to_db(status: "open", password: @password)
    end

    # describe "Testing .signup function" do 
    #     let(:valid_params) do
    #         {
    #             "name" => "TestUser",
    #             "email" => "TestUser@test.com",
    #             "password" => "TestUser",
    #             "allergies" => "Lactose and Nuts"
    #         }
    #     end

    #     context "with valid parameters" do
    #         it "creates a new customer in the database" do
    #             expect(@customer.signup(valid_params)).to eq(true)
    #         end
    #     end
    # end

    describe "Testing change account status methods" do
      
      context "When account is suspended and was open" do
        it "Should change the account status to suspended" do
          @customer.suspend_account
          expect(@customer.AccountStatus).to eq("suspended")
        end
      end

      context "When account is deleted and was open" do
        it "Should change the account status to deleted" do
          @customer.delete_account
          expect(@customer.AccountStatus).to eq("deleted")
        end
      end

      context "When account is reactivated and was deleted" do
        it "Should change the account status to open" do
          @customer.AccountStatus = "deleted"
          @customer.reactivate_account
          expect(@customer.AccountStatus).to eq("open")
        end
      end

      context "When account is deleted and was already deleted" do
        it "Should kepp the account status at deleted" do
          @customer.AccountStatus = "deleted"
          @customer.delete_account
          expect(@customer.AccountStatus).to eq("deleted")
        end
      end

    end


    # Validation
    describe "Tests id_exists method" do

      context "When input id exists (valid)" do
        it "returns true" do
          expect(Customer.id_exists?(@customer.CustomerID)).to eq(true)
        end
      end

      context "When input id does not exist (invalid)" do
        it "returns false" do
          expect(Customer.id_exists?(1000)).to eq(false)
        end
      end

      context "When input id is an empty string (invalid)" do
        it "returns false" do
          expect(Customer.id_exists?("")).to eq(false)
        end
      end

    context "When an input is a string (invalid)" do
      it "returns false" do
        expect(Customer.id_exists?("test")).to eq(false)
      end
    end

    context "When an input is nil (invalid)" do
      it "returns false" do
        expect(Customer.id_exists?(nil)).to eq(false)
      end
    end

  end


  describe "Tests Email_exists method" do

      context "When input email exists (valid)" do
        it "returns true" do
          expect(Customer.Email_exists?(@customer.Email)).to eq(true)
        end
      end

      context "When input email does not exist (invalid)" do
        it "returns false" do
          expect(Customer.Email_exists?("mail123@mail.com")).to eq(false)
        end
      end

      context "When input id is an empty string (invalid)" do
        it "returns false" do
          expect(Customer.Email_exists?("")).to eq(false)
        end
      end

    context "When an input is nil (invalid)" do
      it "returns false" do
        expect(Customer.id_exists?(nil)).to eq(false)
      end
    end

  end


  describe "Password encryption" do

    describe "Tests authenticate method with input password" do
      
      context "When input password is equal to the user password" do
        it "returns true" do
          expect(@customer.authenticate(@password)).to eq(true)
        end
      end
      
      context "When an input password is not equal to customer password" do
        it "returns false" do
          pass = "pass123"
          expect(@customer.authenticate(pass)).to eq(false)
        end
      end

    end

    describe "Tests if password is encrypted and decrypted correctly" do

      context "When input password to authenticate is the same as customer password" do
        it "Returns true" do
          pass = "password"
          @customer.Password = Customer.encrypt_password(pass)
          expect(@customer.authenticate(pass)).to eq(true)
        end
      end

      context "When input password to authenticate is different to customer password" do
        it "Returns false" do
          pass = "password"
          @customer.Password = Customer.encrypt_password(pass)
          expect(@customer.authenticate("pass")).to eq(false)
        end
      end

    end

  end
end