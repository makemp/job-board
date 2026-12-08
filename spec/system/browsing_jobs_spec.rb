require "rails_helper"

RSpec.describe "Browsing jobs", type: :system do
  before do
    create_standard_voucher

    create_live_job_offer(title: "Drilling Supervisor", category: "Drilling Supervision",
      region: "Australia", company_name: "Owl Drills")
    create_live_job_offer(title: "Senior Geologist", category: "Geology",
      region: "Canada", company_name: "Pelican Mining")

    expired = create_live_job_offer(title: "Expired Rig Hand", category: "Drilling Operations", region: "Chile")
    expired.expire!

    unpaid = create_live_job_offer(title: "Unpaid Driller", category: "Drilling Operations", region: "Chile")
    unpaid.order_placements.update_all(paid_on: nil)
  end

  it "lists only live, paid jobs on the home page" do
    visit root_path

    expect(page).to have_content("Drilling Supervisor")
    expect(page).to have_content("Senior Geologist")
    expect(page).not_to have_content("Expired Rig Hand")
    expect(page).not_to have_content("Unpaid Driller")
  end

  it "filters jobs by category" do
    visit root_path
    select "Drilling & Well Services", from: "Category"

    expect(page).to have_content("Drilling Supervisor")
    expect(page).not_to have_content("Senior Geologist")
  end

  it "opens a job's own page" do
    job = JobOffer.find_by!(title: "Senior Geologist")
    visit job_offer_path(job)

    expect(page).to have_content("Senior Geologist")
    expect(page).to have_content("Pelican Mining")
  end

  it "shows a 404 page for a job that does not exist" do
    visit job_offer_path("no-such-job")

    expect(page).to have_content("The page you were looking for")
  end
end
