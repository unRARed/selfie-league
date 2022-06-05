module Evidence
  class Collector
    FFMPEG_DEFAULTS = "-y -s 1280x720 -ss 0:0:1 -frames 1"

    def self.run
      while true
        uname_value = `uname -a`
        @@platform =
          if uname_value.include? "Darwin"
            "mac"
          elsif  uname_value.include? "Linux"
            "linux"
          end
        raise(
          StandardError, "Not a supported OS Platform"
        ) unless @@platform.present?
        `ffmpeg #{ffmpeg_flags} #{FFMPEG_DEFAULTS} #{
          Rails.root.join("tmp/evidence")
        }/#{Time.current.strftime('%Y-%m-%d_%H-%M-%S-UTC')}.jpg`
        sleep (10..30).to_a.sample
      end
    end

  private

    def self.ffmpeg_flags
      case @@platform
      when "linux"
        "-f video4linux2 -i /dev/video0 "
      else
        "-f avfoundation -framerate 30 -i \"0:none\""
      end
    end
  end
end
