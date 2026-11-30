class PagesController < ApplicationController
  # The React page is public: visitors see the home page without being logged in.
  # The data stays protected because every API controller still requires a logged-in user.
  skip_before_action :authenticate_user!, only: [:app]

  # Renders app/views/pages/app.html.erb: an empty <div id="root"> that React fills
  def app
  end
end
