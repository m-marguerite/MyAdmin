require "test_helper"

class ChecklistTest < ActiveSupport::TestCase
  test "populate_task creates the steps and documents from the AI JSON" do
    checklist = Checklist.create!(name: "Carte d'identité", procedure: procedures(:untitled))
    # Same shape as the JSON returned by SYSTEM_PROMPT2 (only the keys we use)
    checklist_json = {
      "steps" => [
        { "id" => 1, "description" => "Faire une pré-demande en ligne", "checked" => false },
        { "id" => 2, "description" => "Prendre rendez-vous en mairie", "checked" => false }
      ],
      "documents" => [
        { "id" => 1, "name" => "Photo d'identité", "checked" => false }
      ]
    }

    checklist.populate_task(checklist_json)

    assert_equal 2, checklist.steps.count
    assert_equal 1, checklist.documents.count
    assert_equal "Prendre rendez-vous en mairie", checklist.steps.last.description
    assert_equal "Photo d'identité", checklist.documents.first.name
  end

  test "deleting a checklist deletes its steps and documents" do
    checklist = checklists(:taxes_checklist)

    assert_difference("Step.count", -2) do
      assert_difference("Document.count", -1) do
        checklist.destroy
      end
    end
  end
end
