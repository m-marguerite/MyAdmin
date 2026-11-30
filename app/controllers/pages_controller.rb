class PagesController < ApplicationController
  # The home page stays public: visitors can see it without being logged in
  skip_before_action :authenticate_user!, only: [:home]

  def home
  end
end
