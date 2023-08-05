class PublicController < ApplicationController
  before_action :skip_authorization
end
