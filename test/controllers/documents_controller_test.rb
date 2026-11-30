require "test_helper"

class DocumentsControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:bob)
    @document = documents(:payslip) # checked: false in the fixture
  end

  test "toggle checks the document and answers with a Turbo Stream" do
    # The Accept header tells Rails we want a Turbo Stream answer (like the browser does)
    patch toggle_checklist_document_path(@document.checklist, @document),
          headers: { "Accept" => "text/vnd.turbo-stream.html" }

    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    # The Turbo Stream replaces the right line of the checklist
    assert_match %(target="document_#{@document.id}"), response.body
    assert @document.reload.checked
  end
end
