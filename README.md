# README
## What is this?
This is a production-grade rails application - a job board for drilling/mining-related jobs.
It is already deployed and you can visit it at https://drillcrew.work/

## Notable features/tech stack used:
- Adding a job posting using Gemini integration. You give a url to the offer and html/content of the offer. It builds a nice job posting from that.
- Stripe payments integration
- Admin panel for managing job offers and users
- Nice front-end using Hotwire(Stimulus + Turbo) and TailwindCSS
- Hosted using fly.io
- Sqlite database for production use (https://fly.io/ruby-dispatch/sqlite-and-rails-in-production/)
- ActionCable for real-time updates and ActiveJobs for background processing
- Integration with mailing provider

## Tests
```
bundle exec rspec                 # everything
bundle exec rspec spec/system     # end-to-end tests in headless Chrome
HEADFUL=1 bundle exec rspec spec/system   # watch the browser
```
The end-to-end tests (`spec/system`) drive the real app in Chrome and cover:
- browsing and filtering jobs (only paid, unexpired jobs are listed)
- posting a job: form → Stripe Checkout → signed Stripe webhooks → job goes live
- job alerts: subscribe → confirm via email link → unsubscribe
- employer sign-in with an emailed one-time code

Only external services are faked: Stripe Checkout redirects straight back to the
success page, Stripe webhooks are signed with a test secret, and emails are
captured instead of sent. Requires Google Chrome.
