# Empire Flippers Listing Sync

A Rails API application that fetches active listings from the Empire Flippers API and syncs them as deals to HubSpot CRM. The sync runs automatically once per day via a Sidekiq scheduled job.

## How It Works

1. **Fetch Listings** - A Sidekiq job runs daily at midnight (configured via `sidekiq-scheduler`), calling the Empire Flippers API to fetch all current listings.
2. **Store Locally** - Listings are saved to a PostgreSQL database. Existing listings are updated, new ones are created.
3. **Sync to HubSpot** - Each listing with status "For Sale" is synced to HubSpot as a deal. New listings create a deal, existing ones are updated.

## Tech Stack

- Ruby 3.1.2
- Rails 7.1 (API mode)
- PostgreSQL
- Sidekiq + sidekiq-scheduler
- HTTParty
- RSpec + WebMock

## Setup

### 1. Install dependencies

```bash
bundle install
```

### 2. Configure environment variables

Create a `.env` file in the project root:

```
HUBSPOT_API_KEY=your_hubspot_private_app_token
DB_USERNAME=your_db_username
DB_PASSWORD=your_db_password
DB_HOST=localhost
```

### 3. Setup database

```bash
rails db:create
rails db:migrate
```

### 4. Start the application

You need to run both the Rails server and Sidekiq:

```bash
# Terminal 1 - Rails server
rails server

# Terminal 2 - Sidekiq (processes background jobs)
bundle exec sidekiq
```

Sidekiq will automatically pick up the schedule from `config/sidekiq.yml` and run `FetchListingJob` daily at midnight.

### 5. Run manually (optional)

To trigger the job manually from the Rails console:

```ruby
FetchListingJob.perform_now
```

## Running Tests

```bash
bundle exec rspec
```

## Project Structure

```
app/
  jobs/
    fetch_listing_job.rb       # Sidekiq job - fetches listings and syncs to HubSpot
  models/
    listing.rb                 # Listing model with HubSpot payload
  services/
    fetch_listing_service.rb   # Calls Empire Flippers API, upserts listings
    hubspot_service.rb         # Creates/updates deals in HubSpot CRM
config/
  sidekiq.yml                  # Scheduler config - runs job daily at midnight
```
