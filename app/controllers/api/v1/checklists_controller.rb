# JSON API for the checklists. Each action renders a jbuilder view in app/views/api/v1/checklists/
class Api::V1::ChecklistsController < ApplicationController
  # Runs find_checklist before show and destroy (avoids repeating the same line)
  before_action :find_checklist, only: [:show, :destroy]

  # GET /api/v1/checklists -> index.json.jbuilder
  def index
    @checklists = current_user.checklists
  end

  # GET /api/v1/checklists/:id -> show.json.jbuilder
  def show
  end

  # DELETE /api/v1/checklists/:id
  def destroy
    @checklist.destroy
    # 204 = "done, nothing to send back"
    head :no_content
  end

  private

  def find_checklist
    # Search only in the checklists of the logged-in user:
    # if bob asks for alice's checklist, Rails answers 404 (not found)
    @checklist = current_user.checklists.find(params[:id])
  end
end
