module Evidence
  EVIDENCE_PATH = Rails.root.join("tmp/evidence")

  class Submitter
    def self.run
      listener = Listen.to(EVIDENCE_PATH, only: /\.jpg$/) do |modified, added, removed|
        puts "file added"
      end
      listener.start
      sleep
    end
  end
end
