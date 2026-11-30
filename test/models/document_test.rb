require "test_helper"

class DocumentTest < ActiveSupport::TestCase
  test "a document needs a checklist" do
    document = Document.new(name: "Passeport")

    assert_not document.valid?
  end

  test "toggle! switches checked from false to true and back" do
    document = documents(:payslip) # checked: false in the fixture

    document.toggle!(:checked)
    assert document.reload.checked

    document.toggle!(:checked)
    assert_not document.reload.checked
  end
end
