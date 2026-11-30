# JSON API to tick / untick a document
class Api::V1::DocumentsController < ApplicationController
  # PATCH /api/v1/checklists/:checklist_id/documents/:id/toggle -> toggle.json.jbuilder
  def toggle
    # First find the checklist among the user's checklists, then the document inside it
    checklist = current_user.checklists.find(params[:checklist_id])
    @document = checklist.documents.find(params[:id])
    # Flip checked (true <-> false) and save it to the database
    @document.toggle!(:checked)
  end
end
