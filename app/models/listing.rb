class Listing < ApplicationRecord
  validates :listing_number, presence: true, uniqueness: true

  scope :for_sale, -> { where(status: 'For Sale') }

  def hubspot_payload
    {
      dealname: "Listing #{listing_number}",
      amount: listing_price,
      closedate: 30.days.from_now.beginning_of_day.utc.iso8601,
      description: summary
    }
  end
end
