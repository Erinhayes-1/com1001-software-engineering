require "require_all"
require "sinatra"

set :protection, false
disable :method_override
set :bind, "0.0.0.0"
set :port, 4567
set :host_authorization, { permitted_hosts: [] }

require 'bcrypt'
require_relative "db/db"
require_relative "helpers/helpers"
require_relative "helpers/customer_helpers"
require_all "models"
require_all "controllers"

enable :sessions


