require 'rails_helper'

RSpec.describe HubspotService do
  let(:service) { described_class.new }

  let(:listing) do
    Listing.create!(
      listing_number: "123",
      listing_price: 1000,
      summary: "Test listing",
      status: "For Sale"
    )
  end

  describe '#sync_deal' do
    context 'when listing has no hubspot_deal_id (create)' do
      it 'creates a deal in HubSpot and saves deal_id' do
        stub_request(:post, "https://api.hubapi.com/crm/v3/objects/deals")
          .to_return(
            status: 200,
            body: { id: "deal_123" }.to_json,
            headers: { 'Content-Type' => 'application/json' }
          )

        service.sync_deal(listing)

        expect(listing.reload.hubspot_deal_id).to eq("deal_123")
      end

      it 'handles API failure gracefully' do
        stub_request(:post, "https://api.hubapi.com/crm/v3/objects/deals")
          .to_return(status: 401)

        expect {
          service.sync_deal(listing)
        }.not_to raise_error
      end
    end

    context 'when listing already has hubspot_deal_id (update)' do
      before { listing.update(hubspot_deal_id: "existing_id") }

      it 'updates the deal in HubSpot via PATCH' do
        stub_request(:patch, "https://api.hubapi.com/crm/v3/objects/deals/existing_id")
          .to_return(status: 200)

        expect(HTTParty).not_to receive(:post)

        service.sync_deal(listing)
      end

      it 'handles update failure gracefully' do
        stub_request(:patch, "https://api.hubapi.com/crm/v3/objects/deals/existing_id")
          .to_return(status: 500)

        expect {
          service.sync_deal(listing)
        }.not_to raise_error
      end
    end
  end
end
