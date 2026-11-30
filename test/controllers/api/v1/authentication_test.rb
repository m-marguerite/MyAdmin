require "test_helper"

# What happens when a visitor (not logged in) calls the API
class Api::V1::AuthenticationTest < ActionDispatch::IntegrationTest
  test "a visitor gets 401 when asking for the checklists" do
    # as: :json -> the request is sent as JSON, like React does
    get api_v1_checklists_path, as: :json

    # 401 = Unauthorized: React's apiFetch then sends the browser to the login page
    assert_response :unauthorized
  end

  test "a visitor cannot create a procedure" do
    assert_no_difference("Procedure.count") do
      post api_v1_procedures_path, as: :json
    end

    assert_response :unauthorized
  end

  test "a visitor cannot tick a step" do
    step = steps(:fill_form)

    patch toggle_api_v1_checklist_step_path(step.checklist, step), as: :json

    assert_response :unauthorized
    assert_not step.reload.checked
  end
end
