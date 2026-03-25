require 'rails_helper'

RSpec.describe FetchListingJob, type: :job do
  it 'calls fetch service and syncs to hubspot' do
    fetch_service = instance_double(FetchListingService)
    hubspot_service = instance_double(HubspotService)

    allow(FetchListingService).to receive(:new).and_return(fetch_service)
    allow(fetch_service).to receive(:call)

    allow(HubspotService).to receive(:new).and_return(hubspot_service)
    allow(hubspot_service).to receive(:sync_deal)

    listing = Listing.create!(
      listing_number: "123",
      listing_price: 1000,
      summary: "Test",
      status: "For Sale"
    )

    described_class.perform_now

    expect(fetch_service).to have_received(:call)

    expect(hubspot_service).to have_received(:sync_deal).with(listing)
  end
end
