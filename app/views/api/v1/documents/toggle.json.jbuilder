# PATCH .../documents/:id/toggle -> the updated document: { "id": 1, "name": "...", "checked": true }
json.extract! @document, :id, :name, :checked
