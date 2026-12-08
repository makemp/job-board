require "rails_helper"

RSpec.describe "Posting a job", type: :system do
  let(:email) { "hiring@owldrills.example" }

  before { create_standard_voucher(price: 79) }

  def fill_in_job_form(title:, email:, confirm_email: email)
    visit new_job_offer_forms_path
    dismiss_cookie_banner

    fill_in "Job Title*", with: title
    fill_in "Company Name*", with: "Owl Drills"
    select "Drilling Supervision", from: "Job Category*"

    find("input[placeholder='Search and select a region']").send_keys("Austral")
    find("[data-searchable-select-simple-target='option']", exact_text: "Australia", match: :first).click

    fill_in_rich_text_area "job_offer_form_description", with: "Lead a team of drillers on a remote site."

    choose "Link"
    fill_in "job_offer_form[application_destination]", with: "https://careers.owldrills.example/apply",
      currently_with: "", visible: true, match: :first
    fill_in "Contact Email*", with: email
    fill_in "Confirm Email Address*", with: confirm_email
    check "job_offer_form_terms_and_conditions"
  end

  it "takes a new employer from the form, through Stripe payment, to a live listing" do
    fill_in_job_form(title: "Night Shift Driller", email: email)
    click_button "Post Job - £79"

    # FakeStripeCheckout sends the browser back to the success page, which
    # waits for Stripe to confirm the payment.
    expect(page).to have_content("We are processing your order!")

    order = OrderPlacement.order(:created_at).last
    expect(order.price).to eq(79)
    expect(order.paid_on).to be_nil
    expect(::Stripe::Checkout::Session).to have_received(:create)
      .with(hash_including(client_reference_id: order.id.to_s, customer_email: email))

    stripe_checkout_completed!(order)
    stripe_invoice_paid!(order)

    visit current_url
    expect(page).to have_content("Thank you for your order!")

    order.reload
    expect(order.paid_on).to be_present
    employer = Employer.find_by!(email: email)
    expect(employer.confirmed_at).to be_present
    expect(employer.stripe_customer_id).to eq("cus_test_e2e")

    visit root_path
    expect(page).to have_content("Night Shift Driller")
    expect(page).to have_content("Owl Drills")
  end

  it "does not list the job until Stripe confirms payment" do
    fill_in_job_form(title: "Unpaid Rig Manager", email: email)
    click_button "Post Job - £79"
    expect(page).to have_content("We are processing your order!")

    visit root_path
    expect(page).not_to have_content("Unpaid Rig Manager")
  end

  it "rejects a Stripe webhook with a bad signature" do
    server = Capybara.current_session.server
    response = Net::HTTP.new(server.host, server.port).post("/stripe/webhook", "{}",
      {"Content-Type" => "application/json", "Stripe-Signature" => "t=1,v1=forged"})

    expect(response.code).to eq("400")
  end

  it "shows validation errors and keeps the employer on the form" do
    fill_in_job_form(title: "Mismatched Email Driller", email: email, confirm_email: "someone-else@example.com")
    click_button "Post Job - £79"

    expect(page).to have_content(/doesn.t match/i)
    expect(page).to have_current_path(new_job_offer_forms_path)
    expect(OrderPlacement.count).to eq(0)
  end
end
