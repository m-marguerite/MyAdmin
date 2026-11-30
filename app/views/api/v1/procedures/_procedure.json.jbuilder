# Shared JSON for one procedure and its messages (used by procedures/show and messages/create)
json.extract! procedure, :id, :name
json.messages procedure.messages.order(:created_at) do |message|
  json.extract! message, :id, :role
  # The AI answers in Markdown: we convert it to HTML on the server (same helper as before)
  json.content_html render_markdown(message.content)
end
