require "rails_helper"

RSpec.describe "Job alerts", type: :system do
  let(:email) { "candidate@example.com" }

  before do
    create_standard_voucher
    create_live_job_offer(title: "Drilling Supervisor", category: "Drilling Supervision", region: "Australia")
  end

  def subscribe_to_alerts
    visit root_path
    dismiss_cookie_banner
    click_button "Create Job Alert"

    within "#job-alert-form" do
      fill_in "Email", with: email
      select "Drilling & Well Services", from: "Category"
      find("input[placeholder='Search regions...']").send_keys("Austral")
      find("[data-searchable-select-target='option']", exact_text: "Australia", match: :first).click
      select "Weekly", from: "Frequency"
      click_button "Create Alert Filter"
    end

    expect(page).to have_content("We've sent a confirmation email to #{email}")
  end

  it "subscribes, confirms by email, and unsubscribes" do
    subscribe_to_alerts

    alert = JobAlert.find_by!(email: email)
    expect(alert).not_to be_active
    expect(alert.job_alert_filters.sole).to have_attributes(region: "Australia", frequency: "weekly")

    mail = last_email_to(email)
    expect(mail.subject).to eq("Confirm your job alert!")
    visit link_in_email(mail, "/job_alerts/confirm/")

    expect(page).to have_content("Manage Your Job Alerts")
    expect(alert.reload).to be_active

    click_link "Unsubscribe from Job Alerts"
    expect(page).to have_content("You have successfully unsubscribed from job alerts.")
    expect(JobAlert.exists?(email: email)).to be(false)
  end

  it "rejects an invalid email address" do
    visit root_path
    dismiss_cookie_banner
    click_button "Create Job Alert"

    within "#job-alert-form" do
      fill_in "Email", with: "not-an-email"
      # Skip the browser's own email check to reach the server-side validation.
      page.execute_script("document.querySelector('#job-alert-form form').noValidate = true")
      select "Drilling & Well Services", from: "Category"
      click_button "Create Alert Filter"
    end

    expect(page).to have_content(/email is invalid/i)
    expect(JobAlert.count).to eq(0)
  end
end
