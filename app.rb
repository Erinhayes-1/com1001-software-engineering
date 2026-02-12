require "require_all"
require "sinatra"

require_all "controllers"
require_relative "helpers/helpers"
require_relative "db/db"
require_all "models"

enable :sessions

# This is a test comment - Guy 
# This is another test comment - Ed
# This is a third test commit - Matthew