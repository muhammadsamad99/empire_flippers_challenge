require 'rails_helper'

RSpec.describe FetchListingService do
  describe '#call' do
    it 'creates listings from API response' do
      stub_request(:get, "https://api.empireflippers.com/api/v1/listings/list")
        .to_return(
          status: 200,
          body: {
            data: {
              listings: [
                {
                  listing_number: "123",
                  listing_price: 1000,
                  summary: "Test listing",
                  listing_status: "For Sale"
                }
              ]
            }
          }.to_json,
          headers: { 'Content-Type' => 'application/json' }
        )

      expect {
        described_class.new.call
      }.to change(Listing, :count).by(1)
    end

    it 'updates existing listing instead of creating duplicate' do
      listing = Listing.create!(
        listing_number: "123",
        listing_price: 500,
        summary: "Old",
        status: "for_sale"
      )

      stub_request(:get, "https://api.empireflippers.com/api/v1/listings/list")
        .to_return(
          status: 200,
          body: {
            "data" => {
              "listings" => [
                {
                  "listing_number" => "123",
                  "listing_price" => 2000,
                  "summary" => "Updated",
                  "listing_status" => "For Sale"
                }
              ]
            }
          }.to_json,
          headers: { 'Content-Type' => 'application/json' }
        )

      described_class.new.call

      listing.reload

      expect(listing.listing_price).to eq(2000)
      expect(listing.summary).to eq("Updated")
    end

    it 'handles API failure gracefully' do
      stub_request(:get, "https://api.empireflippers.com/api/v1/listings/list")
        .to_return(status: 500)

      expect {
        described_class.new.call
      }.not_to raise_error
    end
  end
end
