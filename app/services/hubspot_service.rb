class HubspotService

  BASE_URL='https://api.hubapi.com'

  def initialize
    @token = ENV['HUBSPOT_API_KEY']
  end

  def sync_deal(listing)
    if listing.hubspot_deal_id.present?
      update_deal(listing)
    else
      create_deal(listing)
    end
  end

  def create_deal(listing)
    url = "#{BASE_URL}/crm/v3/objects/deals"

    body = {
      properties: listing.hubspot_payload
    }

    response = HTTParty.post(
      url,
      headers: headers,
      body: body.to_json
    )

    if response.success?
      deal_id = response.parsed_response["id"]
      listing.update(hubspot_deal_id: deal_id)
    else
      Rails.logger.error("Failed to create deal in HubSpot for listing #{listing.listing_number}: #{response.code} #{response.body}")
    end
  end

  def update_deal(listing)
    url = "#{BASE_URL}/crm/v3/objects/deals/#{listing.hubspot_deal_id}"

    body = {
      properties: listing.hubspot_payload
    }

    response = HTTParty.patch(
      url,
      headers: headers,
      body: body.to_json
    )

    unless response.success?
      Rails.logger.error("Failed to update deal in HubSpot for listing #{listing.listing_number}: #{response.code} #{response.body}")
    end
  end

  def deal_exists?(listing)
    url = "#{BASE_URL}/crm/v3/objects/deals/search"

    body = {
      filterGroups: [{
        filters: [{
          propertyName: "dealname",
          operator: "EQ",
          value: "Listing #{listing.listing_number}"
        }]
      }]
    }

    response = HTTParty.post(
      url,
      headers: headers,
      body: body.to_json
    )

    response.parsed_response["total"].to_i > 0
  end

  def headers
    {
      "Authorization" => "Bearer #{@token}",
      "Content-Type" => "application/json"
    }
  end
end
