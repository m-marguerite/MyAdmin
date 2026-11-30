# GET /api/v1/checklists/:id
# Result: { "id": 1, "name": "...", "description": "...", "steps": [...], "documents": [...] }
json.extract! @checklist, :id, :name, :description
json.steps @checklist.steps.order(:id), :id, :description, :checked
json.documents @checklist.documents.order(:id), :id, :name, :checked
