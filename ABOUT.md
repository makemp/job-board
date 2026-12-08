# DrillCrew — Project Characterization

## 1. Project Identity
- **Name / domain:** DrillCrew (`drillcrew.work`)
- **Tagline:** Job board for drilling, mining, and oil & gas jobs.
- **Language:** English only.
- **Geographic scope:** Global, with a region list that highlights major oil/mining markets (Australia, Canada, USA, Argentina, Brazil, Colombia, Peru, UAE, Saudi Arabia, Qatar, Kuwait, Iraq, Chile, South Africa, Kazakhstan, North Sea offshore, Gulf of America/Mexico offshore, West Africa offshore, plus a long tail of all countries).
- **Current status:** Production-grade Rails application, previously deployed on Fly.io, currently offline because the founder could not acquire paying employer clients.
- **Owner / team:** Solo founder with very limited budget and no sales/BDR support. Primary goal is **quick revenue** so the project can be revived.

## 2. Target Market
| Side | Who they are | Current relationship to the product |
|---|---|---|
| **Paying customers** | Oil & gas operators, drilling contractors, mining companies, staffing/recruitment agencies, equipment/service firms that hire drilling/mining talent. | Must be acquired. Cold LinkedIn outreach to business owners produced no responses. |
| **Free users** | Drillers, mining engineers, petroleum engineers, geoscientists, field technicians, supervisors, HSEQ staff, tradespeople, and corporate support staff in the extractive industries. | Reddit job-seeker outreach worked and drove traffic, but it did not convert into employer revenue, so the founder stopped. |

The platform is a **two-sided marketplace with only one monetized side**: employers pay to post jobs; candidates use the site for free.

## 3. Product Features
### For employers (paying side)
- Post a job via a multi-step form: title, company name, region/subregion, category, rich-text description, company logo, application destination (either an internal form or an external URL).
- **AI-assisted posting:** Gemini integration can build a structured job posting from an existing job URL and/or pasted HTML/content.
- Employer dashboard: manage job offers, view invoices, update company details/logo, change password, close account.
- Stripe-powered checkout with automatic invoice PDF generation.
- Job posts expire after a set number of days unless extended/renewed.
- Optional voucher/discount codes and free-trial vouchers.

### For job seekers (free side)
- Browse and filter job listings by category and region.
- Per-page pagination and Turbo-driven filtering.
- Job alert subscriptions with email confirmation and filter management via tokenized URLs.
- Apply in two ways:
  - Upload a CV (PDF/DOC/DOCX, max 5 MB) plus comments through an on-site form.
  - Click through to the employer's external application URL.
- External job offers can be aggregated and listed by the admin.

### For the founder/admin
- Devise-based admin panel (`/amdg`) with employer impersonation.
- Blazer business intelligence interface.
- Blog post management (content marketing channel).
- Staging access tokens.
- Analytics tracking via Ahoy (page views, job views, application clicks, filter usage, form displays).
- Sitemap generation and SEO meta tags.

## 4. Pricing & Packaging Today
- **Standard listing:** £79 for 60 days of homepage exposure (configurable via voucher system).
- **Voucher engine:** supports discount codes, free listings, usage limits, expiration dates, and approval gates.
- **Current default voucher:** `STANDARD` — £79 / 60 days.
- **Sample free voucher:** `FREE` — £0 / 15 days (intended for promotion/activation).
- **No subscription plans, no featured/sponsored slots, no resume database access, no recruiter seats, and no candidate-paid features** are currently implemented.

## 5. Technology Stack
- **Framework:** Ruby on Rails 8.0.2
- **Frontend:** Hotwire (Turbo + Stimulus), TailwindCSS, Importmap
- **Database:** SQLite in production (via Fly.io SQLite pattern)
- **Background jobs / cache / real-time:** Solid Queue, Solid Cache, Solid Cable
- **Payments:** Stripe Checkout + Stripe webhooks
- **Email:** ActionMailer with an external provider
- **AI:** Gemini integration for job-post generation
- **Hosting / deployment:** Fly.io with Kamal/Docker
- **Analytics:** Ahoy Matey
- **Admin BI:** Blazer
- **Security:** Devise, Rack::Attack, anti-bot token validation

## 6. Go-to-Market History (What Has Been Tried)
1. **LinkedIn cold outreach to business owners** — no responses.
2. **Reddit community engagement for job seekers** — successful at attracting candidate traffic, but could not sustain because there was no employer-side revenue to fund continued effort.
3. **Pricing signal:** employers are asked to pay up front per job post before any audience proof is shown.

## 7. Known Constraints
- **Solo founder, very limited cash.** Cannot afford a sales team, paid ads at scale, or a long enterprise sales cycle.
- **Needs quick revenue.** Cannot wait 6–12 months for SEO or brand building to mature.
- **English-only.** Limits non-English markets unless employers/recruiters work in English.
- **Currently no live audience or job inventory.** Re-launch will start from near-zero job seeker traffic and zero employer clients.
- **Product is technically complete but commercially unvalidated.** The core job-board transaction works; the customer acquisition model does not.

## 8. Open Questions the Research Should Answer
The AI research agent should focus on **low-cost, fast-to-test monetization and distribution strategies** for a solo founder in the drilling/mining/oil & gas hiring niche. Specifically:
1. Which employer segments (company size, region, role type) are most willing and able to pay for job listings or recruiting services with minimal sales friction?
2. What pricing/packaging models convert best in this industry (pay-per-post, subscription, bulk job credits, featured listings, resume access, sponsorship, lead generation)?
3. What are the most effective zero-budget or near-zero-budget channels to reach hiring managers and recruiters in oil, gas, and mining?
4. How can the founder leverage the existing candidate-traffic tactic (Reddit/communities) to indirectly pull employers onto the platform, rather than pushing cold outreach?
5. Are there adjacent revenue streams (data, sponsored content, recruitment services, affiliate partnerships, training/course referrals, equipment/vendor leads) that require little or no product change?
6. What positioning or differentiation would make an oil/mining company choose this board over LinkedIn, Indeed, Rigzone, Mining People International, or industry recruiters?
7. What is a realistic 30–60–90 day revenue plan given the constraints above?

## 9. Assets That Can Be Leveraged Immediately
- A working Stripe checkout and invoice flow.
- A voucher system that can run free trials, discounts, and bulk codes.
- A blog engine for SEO/content marketing.
- Email alert infrastructure to re-engage job seekers.
- Analytics instrumentation to measure experiments.
- An admin panel that can impersonate employers and manage listings.
- AI job-post generator that lowers friction for employers who already have a job description URL.
