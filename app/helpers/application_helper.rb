module ApplicationHelper
  def external_url(url)
    uri = URI.parse(url.to_s)
    uri.is_a?(URI::HTTP) ? uri.to_s : nil
  rescue URI::InvalidURIError
    nil
  end
  ICORE_RANK_CLASSES = {
    "A*" => "bg-amber-50 text-amber-800 border-amber-300",
    "A"  => "bg-emerald-50 text-emerald-700 border-emerald-200",
    "B"  => "bg-sky-50 text-sky-700 border-sky-200",
    "C"  => "bg-slate-100 text-slate-600 border-slate-300",
    "Unranked" => "bg-indigo-50 text-indigo-600 border-indigo-200"
  }.freeze
  ICORE_OTHER_CLASSES = "bg-slate-50 text-slate-500 border-slate-200".freeze

  def icore_rank_classes(rank)
    ICORE_RANK_CLASSES.fetch(rank, ICORE_OTHER_CLASSES)
  end
end
