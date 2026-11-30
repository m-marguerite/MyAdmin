class ApplicationController < ActionController::Base
  # Devise: every page needs a logged-in user, otherwise Devise redirects to the login page.
  # This runs before every action of every controller (they all inherit from ApplicationController).
  before_action :authenticate_user!

  allow_browser versions: :modern
  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes
end
