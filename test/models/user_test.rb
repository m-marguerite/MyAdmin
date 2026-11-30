require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "a user sees the checklists of their own procedures only" do
    bob = users(:bob)

    # bob has a checklist through his "taxes" procedure...
    assert_includes bob.checklists, checklists(:taxes_checklist)
    # ...but not the checklist of alice
    assert_not_includes bob.checklists, checklists(:alice_checklist)
  end

  test "deleting a user deletes their procedures" do
    bob = users(:bob)
    # Remove bob's checklist first (a checklist is linked to a procedure by a foreign key)
    checklists(:taxes_checklist).steps.destroy_all
    checklists(:taxes_checklist).documents.destroy_all
    checklists(:taxes_checklist).delete

    assert_difference("Procedure.count", -2) do
      bob.destroy
    end
  end
end
