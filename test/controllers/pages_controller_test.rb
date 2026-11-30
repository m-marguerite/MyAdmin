require "test_helper"

# The React page: every HTML URL must send the empty <div id="root"> that React fills
class PagesControllerTest < ActionDispatch::IntegrationTest
  test "the home page loads the React app for visitors" do
    get root_path

    assert_response :success
    # Visitors: the email is empty, so React shows the "Connectez-vous" button
    assert_select "div#root[data-user-email='']"
  end

  test "any other URL loads the same React page (React Router shows the right page)" do
    sign_in users(:bob)

    get "/checklists/#{checklists(:taxes_checklist).id}"

    assert_response :success
    # Logged in: React receives the email of the user
    assert_select "div#root[data-user-email=?]", users(:bob).email
  end
end
