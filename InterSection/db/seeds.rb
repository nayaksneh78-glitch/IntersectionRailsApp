# if ENV["DEMO_DATA"] == "1"
#   ApplicationRecord.transaction do
#     property = Property.find_or_create_by!(title: "Garden House") do |record|
#       record.description = "Coffee, green spaces and a few favourite stops around Bengaluru."
#     end
#     local = Tag.find_or_create_by!(hashtag: "local_favourite") { |record| record.title = "Local favourite" }
#     outdoors = Tag.find_or_create_by!(hashtag: "outdoors") { |record| record.title = "Outdoors" }
#     coffee = Category.find_or_create_by!(title: "Coffee & food")
#     parks = Category.find_or_create_by!(title: "Parks & walks")
#     neighbourhood = Neighbourhood.find_or_create_by!(title: "South Bengaluru", tag: local) do |record|
#       record.description = "Tree-lined streets, historic cafés and gardens."
#       record.published = true
#     end
#     PropertyNeighbourhood.find_or_create_by!(property: property, neighbourhood: neighbourhood) do |record|
#       record.published = true
#     end

#     CityGem.find_or_create_by!(title: "Lalbagh Botanical Garden", neighbourhood: neighbourhood) do |record|
#       record.assign_attributes(category: parks, tag: outdoors, published: true,
#                                short_desc: "A spacious botanical garden for a slow morning walk.",
#                                long_desc: "Take the paths around the lake or head towards the glasshouse.",
#                                location: "Lalbagh Road, Bengaluru")
#     end
#     CityGem.find_or_create_by!(title: "Vidyarthi Bhavan", neighbourhood: neighbourhood) do |record|
#       record.assign_attributes(category: coffee, tag: local, published: true,
#                                short_desc: "A Basavanagudi landmark for a classic dosa and filter coffee.",
#                                location: "Gandhi Bazaar Main Road, Basavanagudi, Bengaluru")
#     end
#   end
# end


ActiveRecord::Base.transaction do

  # ==========================================
  # 1. NEIGHBOURHOOD TAGS
  # ==========================================

  neighbourhood_data = [
    {
      title: "Hatchobori",
      description: "A residential pocket with parks, local restaurants and easy access to Disneyland.",
      latitude: 35.67452,
      longitude: 139.77761,
      tag: {
        title: "Local Life",
        hashtag: "#LocalLife",
        description: "Quiet parks, local dining and a distinctive library."
      }
    },
    {
      title: "Tsukiji",
      description: "A seafood district with fresh fish and specialist kitchenware.",
      latitude: 35.66617,
      longitude: 139.77059,
      tag: {
        title: "Sushi Town",
        hashtag: "#SushiTown",
        description: "Watch seafood preparation and browse handcrafted culinary tools."
      }
    },
    {
      title: "Ginza",
      description: "An entertainment district with luxury shops, galleries and gourmet dining.",
      latitude: 35.66966,
      longitude: 139.76811,
      tag: {
        title: "Endless Luxury",
        hashtag: "#EndlessLuxury",
        description: "Browse small galleries between shopping and fine dining."
      }
    }
  ]

  neighbourhoods = {}

  neighbourhood_data.each do |data|

    tag = Tag.find_or_initialize_by(
      hashtag: data[:tag][:hashtag]
    )

    tag.assign_attributes(data[:tag])
    tag.save!

    neighbourhood = Neighbourhood.find_or_initialize_by(
      title: data[:title]
    )

    neighbourhood.assign_attributes(
      description: data[:description],
      tag_id: tag.id,
      pin: {
        latitude: data[:latitude],
        longitude: data[:longitude]
      }.to_json,
      published: true
    )

    neighbourhood.save!

    neighbourhoods[data[:title]] = neighbourhood

  end


  # ==========================================
  # 2. PROPERTIES
  # ==========================================

  properties_data = [
    {
      title: "Section L Hatchobori",
      address: "1 Chome-9-10 Irifune, Chuo City, Tokyo 104-0042",
      description: "A quiet residential base near Ginza and Tokyo Station.",
      neighbourhoods: ["Hatchobori"]
    },
    {
      title: "Section L Ginza East",
      address: "1 Chome-14-5 Shintomi, Chuo City, Tokyo 104-0041",
      description: "A neighbourhood stay between Ginza’s shops and Tsukiji’s food scene.",
      neighbourhoods: ["Ginza", "Hatchobori"]
    },
    {
      title: "Section L Residence Ginza",
      address: "7 Chome-10-5 Ginza, Chuo City, Tokyo 104-0061",
      description: "A base for galleries, luxury boutiques and fine dining.",
      neighbourhoods: ["Ginza"]
    }
  ]

  properties_data.each do |data|

    property = Property.find_or_initialize_by(
      title: data[:title]
    )

    property.assign_attributes(
      address: data[:address],
      description: data[:description]
    )

    property.save!

    data[:neighbourhoods].each do |neighbourhood_name|

      neighbourhood = neighbourhoods.fetch(neighbourhood_name)

      PropertyNeighbourhood.find_or_create_by!(
        property_id: property.id,
        neighbourhood_id: neighbourhood.id
      ) do |association|
        association.published = true
      end

    end

  end


  # ==========================================
  # 3. CITY GEM DATA
  # ==========================================

  city_gems_data = [

    {
      title: "Turret Coffee",
      category: "Food & Drink",
      short_desc: "Matcha and seasonal lattes at a small independent café.",
      long_desc: "Look for the red bench. The menu also features seasonal drinks and hot spiced cider.",
      location: "https://maps.app.goo.gl/nftoMh5JJU4HDHjk8",
      image: "https://cms-media.section-l.co/20210513_Section_L_Ginza_9769_d5fc2129fc.jpg",
      neighbourhood: "Ginza",
      tags: ["Cafes"]
    },

    {
      title: "Maru",
      category: "Food & Drink",
      short_desc: "Wine and small plates in a tucked-away spot.",
      long_desc: "Browse the wine shelves and try tapas such as asparagus gratin or anchovy butter fries.",
      location: "https://maps.app.goo.gl/p732xJiykxpnDPaJ6",
      image: "https://cms-media.section-l.co/20210514_Section_L_Ginza_0284_7e0d8683bc.jpg",
      neighbourhood: "Ginza",
      tags: ["Restaurants", "International Cuisine", "Bars"],
      source_id: 757,
      source_slug: "maru"
    },

    {
      title: "Nihombashi Sando",
      category: "Food & Drink",
      short_desc: "A modern izakaya serving Japanese classics.",
      long_desc: "Try sashimi, cream croquettes and sake from Nagano.",
      location: "https://maps.app.goo.gl/gGq6y8YYTazMtGqd7",
      image: "https://cms-media.section-l.co/20210514_Section_L_Ginza_0199_5640316bd5.jpg",
      neighbourhood: "Ginza",
      tags: ["Japanese Food", "Restaurants"]
    },

    {
      title: "Postalco",
      category: "Shopping",
      short_desc: "A Tokyo design studio and shop with roots in New York.",
      long_desc: "The collection brings everyday design to stationery, bags and clothing.",
      location: "https://maps.app.goo.gl/8oyR8zXPDStanhvH7",
      image: "https://cms-media.section-l.co/AM_0_S8_A9393_a86ea2198f.jpg",
      neighbourhood: "Ginza",
      tags: ["Family-Friendly"]
    },

    {
      title: "FEELSEEN",
      category: "Shopping",
      short_desc: "A shop with carefully selected artisan goods.",
      long_desc: "A couple curates the collection in a building once used as quarters for kabuki performers.",
      location: "https://goo.gl/maps/oiaa7X3sMC7CdeAW9",
      image: "https://cms-media.section-l.co/Section_L_2310_cfd718474d.jpg",
      neighbourhood: "Ginza",
      tags: ["Souvenirs"]
    },

    {
      title: "Ginza Six Rooftop",
      category: "Culture",
      short_desc: "A rooftop retreat with views of Ginza.",
      long_desc: "Look for the small shrine and take in the street views from above.",
      location: "https://goo.gl/maps/oLrCstHkyURAgXBM9",
      image: nil,
      neighbourhood: "Ginza",
      tags: ["Rooftops"]
    },

    {
      title: "Cafe Ajito .N",
      category: "Food & Drink",
      short_desc: "A café with a sheep figure at the entrance.",
      long_desc: "The menu pairs lamb taco rice with drinks such as a date-and-almond latte.",
      location: "https://maps.app.goo.gl/URRaoJrZVAKe4kGD6",
      image: nil,
      neighbourhood: "Hatchobori",
      tags: ["Cafes"]
    },

    {
      title: "Teppozu Inari Shrine",
      category: "Culture",
      short_desc: "A quiet shrine tucked into a residential area.",
      long_desc: "Behind the shrine is a small Mount Fuji replica made with volcanic rock.",
      location: "https://maps.app.goo.gl/6bqMjftANxJBWsT9A",
      image: nil,
      neighbourhood: "Hatchobori",
      tags: ["Shrines"]
    },

    {
      title: "Senmaiya",
      category: "Food & Drink",
      short_desc: "A small shop with a wide selection of rice balls.",
      long_desc: "Choose from classic onigiri fillings and look for the brown-rice option.",
      location: "https://maps.app.goo.gl/EHGjjr4zyvJKxjuv6",
      image: nil,
      neighbourhood: "Hatchobori",
      tags: ["Onigiri"]
    },

    {
      title: "Shutoku Ganso",
      category: "Food & Drink",
      short_desc: "An intimate omakase sushi counter in an alley.",
      long_desc: "Choose from three courses at the eight-seat counter.",
      location: "https://goo.gl/maps/cHWQmowv5T8ZcM5n6",
      image: "https://cms-media.section-l.co/Section_L_Tsukiji_City_Gems_6157_b7eeb7f3db.jpg",
      neighbourhood: "Tsukiji",
      tags: ["Sushi", "Japanese Food", "Restaurants"]
    },

    {
      title: "Ichifuji",
      category: "Shopping",
      short_desc: "A kitchenware shop for useful gifts and souvenirs.",
      long_desc: "Browse cooking tools and tableware for something to take home.",
      location: "https://goo.gl/maps/Xt5d17w7uAZVMUmb6",
      image: "https://cms-media.section-l.co/Section_L_Tsukiji_City_Gems_5842_f44d0f424f.jpg",
      neighbourhood: "Tsukiji",
      tags: ["Souvenirs"]
    },

    {
      title: "Kunisuke Coffee",
      category: "Food & Drink",
      short_desc: "A plant-covered coffee shop with a cosy interior.",
      long_desc: "The café serves coffee and changing pastries, with Japanese-language puzzle games upstairs.",
      location: "https://goo.gl/maps/UK2sJdRQJ8Gv43kM8",
      image: "https://cms-media.section-l.co/Section_L_Tsukiji_City_Gems_5633_5f71aeba22.jpg",
      neighbourhood: "Tsukiji",
      tags: ["Cafes"]
    }

  ]


  # ==========================================
  # 4. CREATE CATEGORIES, TAGS AND CITY GEMS
  # ==========================================

  city_gems_data.each do |data|

    # Category
    category = Category.find_or_create_by!(
      title: data[:category]
    )

    # First tag is used because city_gems has one tag_id
    tag_title = data[:tags].first

    tag_hashtag = "#" + tag_title.gsub(/[^a-zA-Z0-9]/, "")

    tag = Tag.find_or_create_by!(
      hashtag: tag_hashtag
    ) do |new_tag|
      new_tag.title = tag_title
      new_tag.description = nil
    end

    # Neighbourhood
    neighbourhood = neighbourhoods.fetch(data[:neighbourhood])

    # City Gem
    city_gem = CityGem.find_or_initialize_by(
      title: data[:title]
    )

    city_gem.assign_attributes(
      short_desc: data[:short_desc],
      long_desc: data[:long_desc],
      image: data[:image],
      location: data[:location],
      category_id: category.id,
      tag_id: tag.id,
      neighbourhood_id: neighbourhood.id,
      published: true
    )

    city_gem.save!

  end

  admin_email = ENV["ADMIN_EMAIL"] || "admin@example.com"
  admin_password = ENV["ADMIN_PASSWORD"]
  if admin_password
    raise "ADMIN_PASSWORD cannot be blank" if admin_password.empty?

    admin_user = AdminUser.find_or_create_by!(email: admin_email) do |user|
      user.password = admin_password
    end
    puts "Active Admin user available: #{admin_user.email}"
  elsif ENV.key?("ADMIN_EMAIL")
    raise "Set ADMIN_PASSWORD when ADMIN_EMAIL is provided"
  else
    puts "Active Admin user not seeded; set ADMIN_PASSWORD to create admin@example.com."
  end

  # ==========================================
  # 5. FINAL COUNTS
  # ==========================================

  puts "======================================"
  puts "SEED DATA CREATED SUCCESSFULLY"
  puts "======================================"
  puts "Properties: #{Property.count}"
  puts "Neighbourhoods: #{Neighbourhood.count}"
  puts "Property Neighbourhoods: #{PropertyNeighbourhood.count}"
  puts "Categories: #{Category.count}"
  puts "Tags: #{Tag.count}"
  puts "City Gems: #{CityGem.count}"
  puts "======================================"

end
