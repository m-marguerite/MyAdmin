require "test_helper"

class Api::V1::ProceduresControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:bob)
  end

  test "create makes an Untitled procedure and returns its id" do
    assert_difference("Procedure.count", 1) do
      post api_v1_procedures_path, as: :json
    end

    assert_response :created
    procedure = Procedure.last
    assert_equal procedure.id, response.parsed_body["id"]
    assert_equal "Untitled", procedure.name
    assert_equal users(:bob), procedure.user
  end

  test "show returns the messages as HTML (Markdown converted by the server)" do
    get api_v1_procedure_path(procedures(:taxes)), as: :json

    assert_response :success
    message = response.parsed_body["messages"].first
    assert_equal "user", message["role"]
    assert_includes message["content_html"], "<p>Comment déclarer mes revenus ?</p>"
  end

  test "bob cannot read alice's procedure" do
    get api_v1_procedure_path(procedures(:alice_procedure)), as: :json

    assert_response :not_found
  end
end
