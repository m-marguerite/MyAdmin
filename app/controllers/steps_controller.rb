class StepsController < ApplicationController
  def toggle
    @step = Step.find(params[:id])
    # Flip checked (true <-> false) and save it to the database
    @step.toggle!(:checked)
    respond_to do |format|
      format.turbo_stream
    end
  end
end
