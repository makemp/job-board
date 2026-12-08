# Builders for end-to-end tests: records in the state the real flows leave
# them in, so tests don't depend on factory defaults that drift from the app.
module JobBoardData
  def create_standard_voucher(price: 79)
    Voucher.create!(code: Voucher::DEFAULT_CODE,
      options: {price: price, offer_duration: 60.days.to_i, num_of_usages: 9_999_999})
  end

  # A job offer that is live on the board: confirmed employer, paid order and
  # a "created" action, exactly as the Stripe webhook leaves it.
  def create_live_job_offer(title:, category:, region:, company_name: "Acme Drilling", employer: nil)
    employer ||= create(:employer, company_name: company_name)
    job_offer = employer.job_offers.create!(
      title: title,
      company_name: company_name,
      description: "<p>#{title} wanted.</p>",
      region: region,
      category: category,
      overcategory: JobOffer::CATEGORIES.overcategory_for(category),
      application_type: JobOffer::APPLICATION_TYPE_LINK,
      application_destination: "https://careers.example.com/#{title.parameterize}",
      terms_and_conditions: true,
      approved: true
    )
    job_offer.order_placements.create!(price: 79, paid_on: Time.current, voucher_code: Voucher::DEFAULT_CODE,
      ready_to_be_placed: true)
    job_offer.job_offer_actions.create!(action_type: JobOfferAction::CREATED_TYPE, valid_till: 60.days.from_now)
    job_offer
  end

  # The fixed cookie banner at the bottom of the page can cover buttons.
  def dismiss_cookie_banner
    click_button "Got It" if page.has_button?("Got It", wait: 1)
  end
end

RSpec.configure do |config|
  config.include JobBoardData, type: :system
end
