# PATCH .../steps/:id/toggle -> the updated step: { "id": 1, "description": "...", "checked": true }
json.extract! @step, :id, :description, :checked
