require "test_helper"

class MessagesControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:bob)
    @procedure = procedures(:untitled)
  end

  test "when the AI asks a question, both messages are saved and the title is generated" do
    # 1st answer: the AI question / 2nd answer: the generated title
    fake_llm_answers("Quelle est votre situation familiale ?", "Déclaration de revenus")

    assert_difference("Message.count", 2) do
      post procedure_messages_path(@procedure), params: { message: { content: "Comment déclarer mes impôts ?" } }
    end

    assert_redirected_to procedure_path(@procedure)
    assert_equal "Quelle est votre situation familiale ?", @procedure.messages.last.content
    assert_equal "assistant", @procedure.messages.last.role
    assert_equal "Déclaration de revenus", @procedure.reload.name
  end

  test "when the AI has enough information, a checklist is created" do
    # JSON returned by the AI in the second phase
    checklist_json = {
      name: "Déclaration de revenus",
      description: "Déclarer ses revenus en ligne",
      steps: [{ id: 1, description: "Se connecter à impots.gouv.fr", documents: [1], checked: false }],
      documents: [{ id: 1, name: "Avis d'imposition", checked: false }],
      sources: []
    }.to_json
    # 1st answer: end of the questions / 2nd answer: the JSON of the checklist
    fake_llm_answers("COMPLETE REQUEST", checklist_json)

    assert_difference("Checklist.count", 1) do
      post procedure_messages_path(@procedure), params: { message: { content: "Je suis célibataire, salarié." } }
    end

    checklist = Checklist.last
    assert_equal "Déclaration de revenus", checklist.name
    assert_equal 1, checklist.steps.count
    assert_equal 1, checklist.documents.count
    assert_redirected_to checklist_path(checklist)
  end
end
