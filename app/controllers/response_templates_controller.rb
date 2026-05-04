class ResponseTemplatesController < ApplicationController
  def index
    @templates = ResponseTemplate.includes(:user).order(:name)
  end

  def new
    @template = ResponseTemplate.new
  end

  def create
    @template = ResponseTemplate.new(template_params)
    @template.user = current_user
    if @template.save
      redirect_to response_templates_path, notice: "Template created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @template = ResponseTemplate.find(params[:id])
  end

  def update
    @template = ResponseTemplate.find(params[:id])
    if @template.update(template_params)
      redirect_to response_templates_path, notice: "Template updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @template = ResponseTemplate.find(params[:id])
    @template.destroy
    redirect_to response_templates_path, notice: "Template deleted."
  end

  private

  def template_params
    h = params.require(:response_template).permit(:name, :body, :active, :ai_enhanced, :keywords_csv)
    csv = h.delete(:keywords_csv)
    h[:trigger_keywords] = csv.to_s.split(",").map(&:strip).reject(&:blank?)
    h
  end
end
