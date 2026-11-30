# JSON API to tick / untick a step
class Api::V1::StepsController < ApplicationController
  # PATCH /api/v1/checklists/:checklist_id/steps/:id/toggle -> toggle.json.jbuilder
  def toggle
    # First find the checklist among the user's checklists, then the step inside it:
    # this way nobody can tick a step of someone else's checklist
    checklist = current_user.checklists.find(params[:checklist_id])
    @step = checklist.steps.find(params[:id])
    # Flip checked (true <-> false) and save it to the database
    @step.toggle!(:checked)
  end
end
