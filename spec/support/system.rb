# End-to-end (system) test setup: a real browser (headless Chrome) driving the
# app through Puma, with only the outside world faked:
#   * Stripe Checkout  -> FakeStripeCheckout (sends the browser straight to the
#                         success URL, as if the customer had paid)
#   * Stripe webhooks  -> StripeWebhookHelpers (posts correctly signed events)
#   * Email            -> ActionMailer test deliveries, read with EmailHelpers
#
# Set HEADFUL=1 to watch the browser.
require "net/http"
require "action_text/system_test_helper"

# Host for absolute URLs built outside a request (Stripe success/cancel URLs).
# FakeStripeCheckout only keeps the path, so the value just has to be set.
ENV["RAILS_WEB_URL"] ||= "example.com"

module FakeStripeCheckout
  Session = Struct.new(:id, :url, keyword_init: true)

  # Stripe Checkout would show its payment page, then redirect to success_url.
  # We skip the payment page and go straight to success_url on our own server.
  def self.install!(example)
    example.allow(::Stripe::Checkout::Session).to example.receive(:create) do |params|
      success = URI(params.fetch(:success_url))
      Session.new(id: "cs_test_#{SecureRandom.hex(8)}", url: success.request_uri)
    end
  end
end

module StripeWebhookHelpers
  WEBHOOK_SECRET = "whsec_test_e2e".freeze

  # Sends a signed `checkout.session.completed` event for the order to the
  # running app, exactly as Stripe would after a successful card payment.
  def stripe_checkout_completed!(order_placement, customer: "cus_test_e2e")
    event = {
      id: "evt_test_#{SecureRandom.hex(6)}",
      object: "event",
      type: "checkout.session.completed",
      data: {object: {
        id: order_placement.stripe_session_id,
        object: "checkout.session",
        client_reference_id: order_placement.id.to_s,
        customer: customer,
        payment_intent: nil
      }}
    }
    post_stripe_event(event)
  end

  # Stripe then sends the paid invoice; the order page waits for its PDF link.
  def stripe_invoice_paid!(order_placement)
    post_stripe_event(
      id: "evt_test_#{SecureRandom.hex(6)}",
      object: "event",
      type: "invoice.payment_succeeded",
      data: {object: {
        id: "in_test_#{SecureRandom.hex(6)}",
        object: "invoice",
        metadata: {order_placement_id: order_placement.id.to_s},
        invoice_pdf: "https://pay.stripe.com/invoice/test/pdf",
        lines: {data: [{description: "Job Offer Placement"}]}
      }}
    )
  end

  def post_stripe_event(event)
    payload = event.to_json
    timestamp = Time.now
    signature = ::Stripe::Webhook::Signature.compute_signature(timestamp, payload, WEBHOOK_SECRET)
    header = ::Stripe::Webhook::Signature.generate_header(timestamp, signature)

    server = Capybara.current_session.server
    http = Net::HTTP.new(server.host, server.port)
    response = http.post("/stripe/webhook", payload, {
      "Content-Type" => "application/json",
      "Stripe-Signature" => header
    })
    expect(response.code).to eq("200"), "Stripe webhook returned #{response.code}"
    response
  end
end

module EmailHelpers
  # Delivers the emails the app queued (it sends them with deliver_later).
  def deliver_enqueued_emails
    perform_enqueued_jobs(only: ActionMailer::MailDeliveryJob)
  end

  def last_email_to(address)
    deliver_enqueued_emails
    ActionMailer::Base.deliveries.reverse.find { |mail| mail.to.include?(address) } ||
      raise("No email was sent to #{address}")
  end

  # Returns the path of the first link in the email whose URL contains `fragment`,
  # so the browser can follow it on the test server.
  def link_in_email(mail, fragment)
    html = (mail.html_part || mail).body.decoded
    href = Nokogiri::HTML(html).css("a[href]").map { |a| a["href"] }.find { |h| h.include?(fragment) }
    raise "No link containing #{fragment.inspect} in email #{mail.subject.inspect}" unless href
    URI(href).request_uri
  end
end

RSpec.configure do |config|
  config.include ActiveJob::TestHelper, type: :system
  config.include ActionText::SystemTestHelper, type: :system
  config.include StripeWebhookHelpers, type: :system
  config.include EmailHelpers, type: :system

  config.before(:each, type: :system) do |example|
    driven_by :selenium, using: (ENV["HEADFUL"] ? :chrome : :headless_chrome), screen_size: [1400, 1000]

    FakeStripeCheckout.install!(self)
    Rails.configuration.stripe[:webhook_secret] = StripeWebhookHelpers::WEBHOOK_SECRET

    ActionMailer::Base.deliveries.clear
    # Voucher.default_voucher is memoised at class level; reset it so each
    # test sees the voucher it created.
    Voucher.instance_variable_set(:@default_voucher, nil)
  end
end
