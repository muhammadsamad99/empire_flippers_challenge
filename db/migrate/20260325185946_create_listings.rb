class CreateListings < ActiveRecord::Migration[7.1]
  def change
    create_table :listings do |t|
      t.string :listing_number
      t.string :status
      t.decimal :listing_price
      t.string :hubspot_deal_id
      t.text :summary

      t.timestamps
    end
  end
end
