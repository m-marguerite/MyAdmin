# GET /api/v1/checklists
# json.array! turns the list into a JSON array: [{ "id": 1, "name": "..." }, ...]
json.array! @checklists, :id, :name, :description
