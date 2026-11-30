require "test_helper"

# Checks what a visitor who is NOT logged in can and cannot do
class AuthenticationTest < ActionDispatch::IntegrationTest
  test "the home page is public" do
    get root_path

    assert_response :success
  end

  test "a visitor is sent to the login page when opening the checklists" do
    get checklists_path

    assert_redirected_to new_user_session_path
  end

  test "a visitor cannot open a checklist" do
    get checklist_path(checklists(:taxes_checklist))

    assert_redirected_to new_user_session_path
  end

  test "a visitor cannot create a procedure" do
    assert_no_difference("Procedure.count") do
      post procedures_path
    end

    assert_redirected_to new_user_session_path
  end

  test "a visitor cannot tick a step" do
    step = steps(:fill_form)

    patch toggle_checklist_step_path(step.checklist, step)

    assert_redirected_to new_user_session_path
    assert_not step.reload.checked
  end

  test "a visitor can open the login page" do
    get new_user_session_path

    assert_response :success
  end
end
