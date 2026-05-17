# Unit tests for customer model
require "active_support/all"

RSpec.describe Customer do

    before(:each) do
        empty_database
        @password = "pass"
        @email = "mail.mail"
        @customer = add_test_customer_to_db(status: "open", password: @password, email: @email, status: "deleted")
    end

    describe "Testing sign up" do

      describe "Testing signup method" do 

        context "When params are all empty" do
          it "Should return false" do
            expect(@customer.signup(nil)).to eq(false)
          end
        end

        context "When one of the params are empty" do
          it "Should return false and not set any fields" do
            email = "mail@mail"
            expect(@customer.signup({"name" => nil, 
              "email" => email, 
              "password" => "", 
              "allergies" => "al"})).to eq(false)

            expect(@customer.Email).to_not eq(email)
            expect(@customer.Allergies).to_not eq("al")
          end
        end

        
        context "When all parameters are valid" do
          it "Should return true and not set all fields correctly" do
            email = "mail@mail"
            name = "name1"
            password = "pass1"
            allergies = "allergies1"

            expect(@customer.signup({"name" => name, 
              "email" => email, 
              "password" => password, 
              "allergies" => allergies})).to eq(true)

            expect(@customer.Name).to eq(name)
            expect(@customer.Email).to eq(email)
            expect(@customer.Allergies).to eq(allergies)
          end
        end
      end

      describe "Testing set_fields method" do

        context "When parameters input are valid" do

          before(:each) do
            @customer.set_fields("name1", "email1", "encrypt_password1", "allergies1")
          end

          it "Should correctly set all fields to input parameters" do
            expect(@customer.Name).to eq("name1")
            expect(@customer.Email).to eq("email1")
            expect(@customer.Password).to eq("encrypt_password1")
            expect(@customer.Allergies).to eq("allergies1")
          end

         it "Should correctly set the date" do
            expect(@customer.AccountStatus).to eq("open")
          end

        end

        context "When parameters are nil" do
          it "Should not change the fields that are input parameters" do
            @customer.Allergies = "alergies"
            @customer.set_fields(nil, nil, nil, nil)
            expect(@customer.Name).to_not eq(nil)
            expect(@customer.Email).to_not eq(nil)
            expect(@customer.Password).to_not eq(nil)
            expect(@customer.Allergies).to_not eq(nil)
          end
        end

        context "When some parameters are empty" do
          it "Should not change the fields that are input parameters" do
            @customer.Allergies = "alergies"
            @customer.set_fields("name1", " ", "pass1", "allergies1")
            expect(@customer.Name).to eq("name1")
            expect(@customer.Email).to_not eq(" ")
            expect(@customer.Email).to eq(@email)
          end
        end

      end


      describe "Testing set_errors method" do

        context "When parameter inputs are empty and invalid_form is true" do
          it "Sets the errors to correct string and returns true" do
            errors = @customer.set_errors("","","", true)
            expect(errors).to eq(true)
            expect(@customer.instance_variable_get(:@name_error)).to eq("Please enter your name")
            expect(@customer.instance_variable_get(:@email_error)).to eq("Please enter your email address")
            expect(@customer.instance_variable_get(:@password_error)).to eq("Please enter your password")
          end
        end

        context "When parameter inputs are empty and invalid_form is false" do
          it "Should set no errors and return false" do
            errors = @customer.set_errors("","","", false)
            expect(errors).to eq(false)
            expect(@customer.instance_variable_get(:@name_error)).to eq(nil)
            expect(@customer.instance_variable_get(:@email_error)).to eq(nil)
            expect(@customer.instance_variable_get(:@password_error)).to eq(nil)
          end
        end

        context "When parameter inputs are nil and invalid_form is true" do
          it "Should set no errors and return false" do
            errors = @customer.set_errors(nil, nil, nil, true)
            expect(errors).to eq(true)
            expect(@customer.instance_variable_get(:@name_error)).to eq("Please enter your name")
            expect(@customer.instance_variable_get(:@email_error)).to eq("Please enter your email address")
            expect(@customer.instance_variable_get(:@password_error)).to eq("Please enter your password")
          end
        end

        context "When parameters are not empty (invalid_form = true)" do
          it "Should return true but not set errors" do
            errors = @customer.set_errors("a","a","a", true)
            expect(@customer.instance_variable_get(:@name_error)).to eq(nil)
            expect(@customer.instance_variable_get(:@email_error)).to eq(nil)
            expect(@customer.instance_variable_get(:@password_error)).to eq(nil)
          end
        end

        context "When some parameters are not empty but some are not (invalid_form = true)" do
          it "Should return true but not set errors" do
            errors = @customer.set_errors("a","","a", true)
            expect(@customer.instance_variable_get(:@name_error)).to eq(nil)
            expect(@customer.instance_variable_get(:@email_error)).to eq("Please enter your email address")
            expect(@customer.instance_variable_get(:@password_error)).to eq(nil)
          end
        end

        context "When some parameters are not nil but some are not (invalid_form = true)" do
          it "Should return true but not set errors" do
            errors = @customer.set_errors("a",nil,"a", true)
            expect(@customer.instance_variable_get(:@name_error)).to eq(nil)
            expect(@customer.instance_variable_get(:@email_error)).to eq("Please enter your email address")
            expect(@customer.instance_variable_get(:@password_error)).to eq(nil)
          end
        end

      end
    end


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

  describe "Loyalty generation" do
    describe "Tests if loyalty number is generated correctly" do
      context "when a user signs up" do
        it "adds their loyalty number to the db" do
          @loyalty_number = @customer.create_loyalty_number
          puts @loyalty_number

          expect(@loyalty_number).to_not be_nil
        end
      end
    end
  end
end