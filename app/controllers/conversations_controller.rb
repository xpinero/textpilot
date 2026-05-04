class ConversationsController < ApplicationController
  def index
    @conversations = Conversation
      .includes(:contact, :messages)
      .recent
      .page(params[:page])
      .per(25)
  end

  def show
    @conversation = Conversation.includes(:messages, :contact).find(params[:id])
    @messages = @conversation.messages.order(created_at: :asc)
    @conversation.mark_read!
  end

  def resolve
    @conversation = Conversation.find(params[:id])
    @conversation.update!(status: "resolved")
    redirect_to conversations_path, notice: "Conversation resolved."
  end
end
