require "test_helper"

class StepsControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:bob)
    @step = steps(:fill_form) # checked: false in the fixture
  end

  test "toggle checks the step and answers with a Turbo Stream" do
    # The Accept header tells Rails we want a Turbo Stream answer (like the browser does)
    patch toggle_checklist_step_path(@step.checklist, @step),
          headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    # The Turbo Stream replaces the right line of the checklist
    assert_match %(target="step_#{@step.id}"), response.body
    assert @step.reload.checked
  end
end
