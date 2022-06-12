# frozen_string_literal: true
require "image_processing/mini_magick"

module ActiveStorable
  extend ActiveSupport::Concern

  def attachment_missing?(attribute_name)
    object_attached = send(attribute_name)
    !object_attached.attached? || !fit(
      attribute_name,
      width: object_attached.metadata["width"],
      height: object_attached.metadata["height"]
    )
  end

  def fit(attribute_name, options = {})
    object_attached = send(attribute_name)
    return nil unless object_attached.attached?

    options = {
      width: object_attached.metadata["width"],
      height: object_attached.metadata["height"],
      crop: false,
    }.merge(options)
    variant_config = {
      format: 'png',
      quality: 90,
      auto_orient: true,
      rotate: 0,
      gravity: "center",
      resize: "#{options[:width]}x#{options[:height]}^",
      brightness_contrast: "-2x10",
      # hue-saturation-lightness,
      # modulate: "100,75,100",
      sharpen: "0.4",
      # this next one auto-sharpens but loses the crop...
      #resize_to_fit: [options[:width], options[:height]],
    }
    variant_config[:crop] =
      "#{options[:width]}x#{options[:height]}+0+0" if options[:crop]
    if options[:contain]
      variant_config[:resize] =
        "#{(options[:width] * 0.9).to_i}x#{(options[:height] * 0.9).to_i}"
      variant_config[:extent] =
        "#{options[:width]}x#{options[:height]}"
    end
    send(attribute_name).variant(variant_config).processed
  rescue MiniMagick::Error
    send(attribute_name)
    Rails.logger.error("MiniMagick could not convert image")
  rescue ActiveStorage::FileNotFoundError
    # probably a result of :local/disk service on localhost/dev
    send(attribute_name)
  end
end
