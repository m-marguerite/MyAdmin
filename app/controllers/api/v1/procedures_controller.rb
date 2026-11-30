# JSON API for the procedures (the chat conversations)
class Api::V1::ProceduresController < ApplicationController
  # GET /api/v1/procedures/:id -> show.json.jbuilder
  def show
    # Only the procedures of the logged-in user (404 otherwise)
    @procedure = current_user.procedures.find(params[:id])
  end

  # POST /api/v1/procedures
  def create
    @procedure = Procedure.new(name: Procedure::DEFAULT_TITLE)
    @procedure.user = current_user

    if @procedure.save
      # 201 = "created"; we reuse show.json.jbuilder so React gets the new id
      render :show, status: :created
    else
      render json: { errors: @procedure.errors.full_messages }, status: :unprocessable_entity
    end
  end
end
