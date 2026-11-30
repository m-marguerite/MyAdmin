require "test_helper"

# Ticking steps and documents from React (PATCH .../toggle)
class Api::V1::TogglesTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:bob)
  end

  test "toggle a step returns the updated step" do
    step = steps(:fill_form) # checked: false in the fixture

    patch toggle_api_v1_checklist_step_path(step.checklist, step), as: :json

    assert_response :success
    assert_equal true, response.parsed_body["checked"]
    assert step.reload.checked
  end

  test "toggle a document returns the updated document" do
    document = documents(:payslip) # checked: false in the fixture

    patch toggle_api_v1_checklist_document_path(document.checklist, document), as: :json

    assert_response :success
    assert_equal true, response.parsed_body["checked"]
    assert document.reload.checked
  end

  test "alice cannot tick a step of bob's checklist" do
    sign_in users(:alice)
    step = steps(:fill_form)

    patch toggle_api_v1_checklist_step_path(step.checklist, step), as: :json

    assert_response :not_found
    assert_not step.reload.checked
  end
end
