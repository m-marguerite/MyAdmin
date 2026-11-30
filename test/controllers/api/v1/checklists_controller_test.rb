require "test_helper"

class Api::V1::ChecklistsControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:bob)
  end

  test "index returns only the checklists of the current user" do
    get api_v1_checklists_path, as: :json

    assert_response :success
    # response.parsed_body turns the JSON answer into a Ruby array / hash
    names = response.parsed_body.map { |checklist| checklist["name"] }
    assert_includes names, "Déclaration d'impôts"
    assert_not_includes names, "Carte grise" # alice's checklist
  end

  test "show returns the checklist with its steps and documents" do
    get api_v1_checklist_path(checklists(:taxes_checklist)), as: :json

    assert_response :success
    json = response.parsed_body
    assert_equal "Déclaration d'impôts", json["name"]
    assert_equal 2, json["steps"].size
    assert_equal "Bulletins de salaire", json["documents"].first["name"]
  end

  test "bob cannot see alice's checklist (404)" do
    get api_v1_checklist_path(checklists(:alice_checklist)), as: :json

    # current_user.checklists.find does not find it -> 404 Not Found
    assert_response :not_found
  end

  test "destroy deletes the checklist" do
    assert_difference("Checklist.count", -1) do
      delete api_v1_checklist_path(checklists(:taxes_checklist)), as: :json
    end

    assert_response :no_content
  end

  test "bob cannot delete alice's checklist" do
    assert_no_difference("Checklist.count") do
      delete api_v1_checklist_path(checklists(:alice_checklist)), as: :json
    end

    assert_response :not_found
  end
end
