require "rails_helper"

RSpec.describe "Employer sign-in with an emailed code", type: :system do
  let(:employer) { create(:employer, email: "boss@owldrills.example", company_name: "Owl Drills") }

  before do
    create_standard_voucher
    create_live_job_offer(title: "Drilling Supervisor", category: "Drilling Supervision",
      region: "Australia", company_name: "Owl Drills", employer: employer)
  end

  def request_code_for(address)
    visit new_employer_session_path
    dismiss_cookie_banner
    fill_in "Email", with: address
    click_button "Continue"
    expect(page).to have_field("Code")
  end

  it "signs in with the code from the email and shows the employer's jobs" do
    request_code_for(employer.email)

    mail = last_email_to(employer.email)
    expect(mail.subject).to eq("Your login code")
    code = mail.body.decoded[/login code is:\s*(?:<strong>)?(\d+)/, 1]
    expect(code).to be_present

    fill_in "Code", with: code
    click_button "Sign in"

    expect(page).to have_current_path(employers_dashboard_path)
    expect(page).to have_content("Your Job Offers")
    expect(page).to have_content("Drilling Supervisor")
  end

  it "rejects a wrong code" do
    request_code_for(employer.email)
    deliver_enqueued_emails

    fill_in "Code", with: "0000000"
    click_button "Sign in"

    expect(page).to have_content("Invalid or expired code")
    expect(page).not_to have_current_path(employers_dashboard_path)
  end

  it "does not reveal whether an email is registered" do
    request_code_for("nobody@example.com")

    deliver_enqueued_emails
    expect(ActionMailer::Base.deliveries.map(&:to).flatten).not_to include("nobody@example.com")
  end

  it "keeps signed-out visitors out of the dashboard" do
    visit employers_dashboard_path

    expect(page).not_to have_content("Your Job Offers")
  end
end
