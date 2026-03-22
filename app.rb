require "require_all"
require "sinatra"

set :bind, "0.0.0.0"
set :port, 4567
set :host_authorization, { permitted_hosts: [] }

require_relative "db/db"
require_relative "helpers/helpers"
require_all "models"
require_all "controllers"

enable :sessions



#This is me writing my code for this ticket
