require "require_all"
require "sinatra"

set :bind, "0.0.0.0"
set :port, 4567
set :host_authorization, { permitted_hosts: [] }

require_all "controllers"
require_relative "helpers/helpers"
require_relative "db/db"
require_all "models"

enable :sessions



#This is me writing my code for this ticket
