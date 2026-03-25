class FetchListingJob < ApplicationJob
  queue_as :default

  def perform
    FetchListingService.new.call

    sync_to_hubspot
  end

  def sync_to_hubspot
    service = HubspotService.new

    Listing.for_sale.find_each do |listing|
      service.sync_deal(listing)
    end
  end
end
