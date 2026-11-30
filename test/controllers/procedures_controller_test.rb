require "test_helper"

class ProceduresControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:bob)
  end

  test "create makes an Untitled procedure for the current user and opens the chat" do
    assert_difference("Procedure.count", 1) do
      post procedures_path
    end

    procedure = Procedure.last
    assert_equal "Untitled", procedure.name
    assert_equal users(:bob), procedure.user
    assert_redirected_to procedure_path(procedure)
  end

  test "show displays the messages and the form" do
    get procedure_path(procedures(:taxes))

    assert_response :success
    assert_match "Comment déclarer mes revenus ?", response.body
    assert_select "form"
  end
end
