module ApplicationHelper
  include Pagy::Frontend

  # def puts_dev(value = nil)
  #   return unless Rails.env.develelopment?
  #   puts "DEV DEBUG (#{controller}, #{action})#{': ' + value if value}"
  # end
  def cancel_path(record)
    params[:source_path].present? ?
      method(params[:source_path].to_sym).call(record) : record
  end

  def is_turbo?
    request.user_agent&.include?("Turbo-")
  end

  def is_turbo_ios?
    request.user_agent&.include?("Turbo-iOS")
  end

  def is_turbo_android?
    request.user_agent&.include?("Turbo-Android")
  end
end
