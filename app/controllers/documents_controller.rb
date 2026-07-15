class DocumentsController < ApplicationController
  before_action :confirm_owner

  def index
    @documents = Document.where(user_id: params[:user_id])
    render json: @documents
  end

  def show
    @document = Document.find(params[:id])
    render json: @document
  end

  def create
    @document = Document.new(document_params)
    @document.user_id = params[:user_id].to_i

    if @document.save
      render json: @document, status: :created
    else
      render json: { errors: @document.errors }, status: :unprocessable_entity
    end
  end

  def update
    @document = Document.find(params[:id])
    if @document.update(document_params)
      render json: @document
    else
      render json: { errors: @document.errors }, status: :unprocessable_entity
    end
  end

  def destroy
    @document = Document.find(params[:id])
    @document.destroy
    head :no_content
  end

  private

  def confirm_owner
    unless current_user.id == params[:user_id].to_i
      redirect_to root_path, alert: "Unauthorized"
    end
  end

  def document_params
    params.require(:document).permit(:title, :content, :classification)
  end
end
