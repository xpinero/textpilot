class ContactsController < ApplicationController
  def index
    @contacts = Contact.order(updated_at: :desc).page(params[:page]).per(50)
  end

  def show
    @contact = Contact.find(params[:id])
    @conversations = @contact.conversations.recent.limit(20)
  end

  def edit
    @contact = Contact.find(params[:id])
  end

  def update
    @contact = Contact.find(params[:id])
    if @contact.update(contact_params)
      redirect_to contact_path(@contact), notice: "Contact updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def contact_params
    params.require(:contact).permit(:name, :notes, :status)
  end
end
