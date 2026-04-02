require "active_support/all"
require "bcrypt"

class Customer < Sequel::Model
  ENCRYPTION_KEY = OpenSSL::Cipher.new('AES-256-CBC').random_key

  include Validation
  extend Validation

  def signup(params)
    @invalid_form = params.include?(nil)
    puts @invalid_form

    @name = params.fetch("name", "").strip
    @email = params.fetch("email", "").strip
    @password = params.fetch("password", "").strip



    self.Password = BCrypt::Password.create(password)
    
  end
end