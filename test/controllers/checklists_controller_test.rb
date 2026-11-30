require "test_helper"

class ChecklistsControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:bob)
  end

  test "index shows only the checklists of the current user" do
    get checklists_path

    assert_response :success
    assert_match "Déclaration d&#39;impôts", response.body
    assert_no_match "Carte grise", response.body
  end

  test "show displays the steps and the documents" do
    get checklist_path(checklists(:taxes_checklist))

    assert_response :success
    assert_match "Remplir le formulaire en ligne", response.body
    assert_match "Bulletins de salaire", response.body
    # One checkbox form per step and per document
    assert_select "form#step_#{steps(:fill_form).id}"
    assert_select "form#document_#{documents(:payslip).id}"
  end

  test "destroy deletes the checklist and goes back to the list" do
    assert_difference("Checklist.count", -1) do
      delete checklist_path(checklists(:taxes_checklist))
    end

    assert_redirected_to checklists_path
  end
end
