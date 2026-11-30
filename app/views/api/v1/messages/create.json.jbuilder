# Answer when the AI asked a question: { "status": "question", "procedure": { ...with all messages } }
json.status "question"
json.procedure do
  json.partial! "api/v1/procedures/procedure", procedure: @procedure.reload
end
