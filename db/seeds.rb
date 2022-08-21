# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Examples:
#
#   movies = Movie.create([{ name: "Star Wars" }, { name: "Lord of the Rings" }])
#   Character.create(name: "Luke", movie: movies.first)
ActiveStorage::Current.
  url_options = { protocol: "https", host: "localhost:3000" }

venues = []
6.times{ venues << FactoryBot.create(:venue) }
titles = []
6.times{ titles << FactoryBot.create(:title) }

users = []
FactoryBot.create :user, :admin
12.times do
  user = FactoryBot.create(:user)
  user.create_profile FactoryBot.attributes_for(:profile)
  users << user
end

# regular non-velma scores
12.times do
  FactoryBot.create :score, :with_base64_evidence
end

velmas = []
4.times{ velmas << FactoryBot.create(:velma) }

velmas.each do |velma|
  # velma-submitted scores
  12.times do
    FactoryBot.create :score, :with_base64_evidence, velma: velma
  end

  # velma-submitted scores associated with users
  users.sample(5).each do |user|
    3.times do
      user.profile.scores.create! FactoryBot.
        attributes_for(:score, :with_base64_evidence).
        merge(velma: velma)
      user.profile.scores.create! FactoryBot.
        attributes_for(:published_score, :with_base64_evidence).
        merge(velma: velma)
      user.profile.scores.create! FactoryBot.
        attributes_for(:arrived_score, :with_base64_evidence).
        merge(velma: velma)
    end
  end

  # add some more scores with random venues
  users.sample(5).each do |user|
    3.times do
      user.profile.scores.create! FactoryBot.
        attributes_for(:published_score, :with_base64_evidence).
        merge(title: Title.all.sample, venue: Venue.all.sample)
    end
  end
end

# Create 3 "residencies" of random titles at each venue
# (instance of title at value)
Venue.all.each do |venue|
  Title.all.sample(3).each do |title|
    FactoryBot.create :residency, title: title, venue: venue
  end
end
