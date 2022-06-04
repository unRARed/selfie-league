require 'net/http'

module Evidence
  EVIDENCE_PATH = Rails.root.join("tmp/evidence")

  class Submitter
    def self.run
      listener = Listen.to(EVIDENCE_PATH, only: /\.jpg$/) do |modified, added, removed|
        puts added
        photo = File.open(added.first).read
        uri = URI.parse("https://localhost:3000/scores")
        header = {'Content-Type': 'text/json'}
        encoded = Base64.strict_encode64(photo)
        http = Net::HTTP.new(uri.host, uri.port)
        http.use_ssl = true
        request = Net::HTTP::Post.new(uri.request_uri, header)
        request.body = { score: { evidence: encoded } }.to_json
        puts 'got here'
        response = http.request(request)
        puts response
      end
      listener.start
      sleep
    end
  end
end
