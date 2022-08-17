ViewDetail = Struct.new(
  # HTML Title
  :title,
  # Primary heading
  :heading,
  # Meta description (SEO)
  :description,
  # Introduction text to preceed content
  :introduction,
  # Path helper (as symbol)
  :path_helper,
  # Whether or not to display admin banner/indication
  :is_admin,
  # uses keyword arguments instead of positional values
  keyword_init: true
)

class ViewDetail
  def html_title
    "#{title + ' | ' if title.present?}Selfie League"
  end
end
