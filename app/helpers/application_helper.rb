module ApplicationHelper
  def nav_class(url)
    path = url.to_s.sub(/\?.*\z/, "")
    path = ::URI.parse(path).path if path.start_with?("http")
    active =
      if path == "/jobs"
        request.path.start_with?("/jobs")
      elsif path == "/" || path == "/conversations"
        request.path == "/" || request.path.start_with?("/conversations")
      else
        request.path == path || request.path.start_with?("#{path}/")
      end
    [
      "block rounded-md px-3 py-2 font-medium transition",
      (active ? "bg-slate-800 text-white" : "text-slate-300 hover:bg-slate-800/80")
    ].join(" ")
  end

  def message_bubble_classes(message)
    if message.status == "queued_for_review"
      "border-amber-500/50 bg-amber-950/40 text-amber-50"
    elsif message.inbound?
      "border-slate-700 bg-slate-800 text-slate-100"
    elsif message.sender_type == "ai"
      "border-violet-500/40 bg-violet-950/50 text-violet-50"
    else
      "border-sky-600/40 bg-sky-950/50 text-sky-50"
    end
  end
end
