require 'net/http'

module Evidence
  EVIDENCE_PATH = Rails.root.join("tmp/evidence")

  class Submitter
    def self.run
      listener = Listen.to(EVIDENCE_PATH, only: /\.jpg$/) do |modified, added, removed|
        puts "modified: #{modified}"
        puts "added: #{added}"
        puts "removed: #{removed}"
        if added.present?
          puts "Uploading #{added.first}"
          photo = File.open(added.first).read
          uri = URI.parse("https://selfieleague.com/scores")
          header = {"Content-Type": "application/json"}
          encoded = Base64.strict_encode64(photo)
          http = Net::HTTP.new(uri.host, uri.port)
          http.use_ssl = true
          request = Net::HTTP::Post.new(uri.request_uri, header)
          request.body = {
            score: {
              evidence: {
                data: "data:image/jpeg;base64,#{encoded}"
              }
            }
          }.to_json
          puts request.body
          response = http.request(request)
        end
      end
      listener.start
      sleep
    end
  end
end
