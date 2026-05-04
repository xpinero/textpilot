class MessagesController < ApplicationController
  def create
    @conversation = Conversation.find(params[:conversation_id])
    @message = @conversation.messages.build(message_params)
    @message.contact = @conversation.contact
    @message.direction = "outbound"
    @message.sender_type = "user"
    @message.user = current_user
    @message.status = "pending"

    if @message.save
      SendMessageJob.perform_later(@message.id)
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to conversation_path(@conversation) }
      end
    else
      redirect_to conversation_path(@conversation), alert: @message.errors.full_messages.to_sentence
    end
  end

  def approve
    @message = Message.find(params[:id])
    @message.update!(status: "pending")
    SendMessageJob.perform_later(@message.id)
    @conversation = @message.conversation
    @conversation.update!(status: "open")
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to conversation_path(@conversation) }
    end
  end

  def edit_and_send
    @message = Message.find(params[:id])
    @message.update!(body: params[:body], status: "pending")
    SendMessageJob.perform_later(@message.id)
    @conversation = @message.conversation
    @conversation.update!(status: "open")
    redirect_to conversation_path(@conversation)
  end

  private

  def message_params
    params.require(:message).permit(:body)
  end
end
