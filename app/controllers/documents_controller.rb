class DocumentsController < ApplicationController
  def toggle
    @document = Document.find(params[:id])
    # Flip checked (true <-> false) and save it to the database
    @document.toggle!(:checked)
    respond_to do |format|
      format.turbo_stream
    end
  end
end
