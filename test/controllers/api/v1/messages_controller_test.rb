require "test_helper"

class Api::V1::MessagesControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:bob)
    @procedure = procedures(:untitled)
  end

  test "when the AI asks a question, it returns the conversation with the new messages" do
    # 1st answer: the AI question / 2nd answer: the generated title (fake AI, see test_helper.rb)
    fake_llm_answers("Quelle est votre situation familiale ?", "Déclaration de revenus")

    assert_difference("Message.count", 2) do
      post api_v1_procedure_messages_path(@procedure),
           params: { message: { content: "Comment déclarer mes impôts ?" } }, as: :json
    end

    assert_response :success
    json = response.parsed_body
    assert_equal "question", json["status"]
    assert_equal "Déclaration de revenus", json["procedure"]["name"]
    assert_equal "assistant", json["procedure"]["messages"].last["role"]
  end

  test "when the AI has enough information, it creates a checklist and returns its id" do
    checklist_json = {
      name: "Déclaration de revenus",
      description: "Déclarer ses revenus en ligne",
      steps: [{ id: 1, description: "Se connecter à impots.gouv.fr", documents: [1], checked: false }],
      documents: [{ id: 1, name: "Avis d'imposition", checked: false }],
      sources: []
    }.to_json
    fake_llm_answers("COMPLETE REQUEST", checklist_json)

    assert_difference("Checklist.count", 1) do
      post api_v1_procedure_messages_path(@procedure),
           params: { message: { content: "Je suis célibataire, salarié." } }, as: :json
    end

    assert_response :success
    checklist = Checklist.last
    assert_equal({ "status" => "complete", "checklist_id" => checklist.id }, response.parsed_body)
    assert_equal 1, checklist.steps.count
    assert_equal 1, checklist.documents.count
  end

  test "bob cannot write in alice's procedure" do
    assert_no_difference("Message.count") do
      post api_v1_procedure_messages_path(procedures(:alice_procedure)),
           params: { message: { content: "Bonjour" } }, as: :json
    end

    assert_response :not_found
  end
end
