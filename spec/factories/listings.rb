FactoryBot.define do
  factory :listing do
    listing_number { "MyString" }
    listing_price { "9.99" }
    summary { "MyText" }
    status { "MyString" }
    hubspot_deal_id { "MyString" }
  end
end
