require 'rails_helper'

RSpec.describe Listing, type: :model do
  it 'validates uniqueness of listing_number' do
    Listing.create!(listing_number: "123")

    duplicate = Listing.new(listing_number: "123")

    expect(duplicate.valid?).to be_falsey
  end

  it 'returns only for_sale listings' do
    Listing.create!(listing_number: "1", status: "For Sale")
    Listing.create!(listing_number: "2", status: "sold")

    expect(Listing.for_sale.count).to eq(1)
  end

  it 'builds correct hubspot payload' do
    listing = Listing.new(
      listing_number: "123",
      listing_price: 1000,
      summary: "Test"
    )

    payload = listing.hubspot_payload

    expect(payload[:dealname]).to eq("Listing 123")
    expect(payload[:amount]).to eq(1000)
    expect(payload[:description]).to eq("Test")
  end
end
