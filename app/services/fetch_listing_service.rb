class FetchListingService
  include HTTParty

  base_uri 'https://api.empireflippers.com'

  def call
    response = self.class.get('/api/v1/listings/list')

    if response.success?
      data = response.parsed_response

      listings = if data.is_a?(Hash)
        data["data"]["listings"]
      else
        []
      end

      listings.each do |item|
        Listing.find_or_initialize_by(
          listing_number: item["listing_number"]
        ).update(
          listing_price: item["listing_price"],
          summary: item["summary"],
          status: item["listing_status"]
        )
      end
    else
      Rails.logger.error("API Failed")
    end
  rescue => e
    Rails.logger.error("Fetching error")
  end
end
