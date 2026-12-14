# OTARecon365™ — combined project brief

> **Redacted copy.** Email addresses, Stripe account IDs, private links, tokens and project IDs are removed. The full version is kept outside the repo.

This brief merges the two OTARecon365™ chats so one new project can carry the work forward:

- **Chat A** (Aug 19 – Dec 2, 2026): the recovery product as built. Code is in `LarryBFIS/rms_pipeline`.
- **Chat B** (Dec 8 – 14, 2026): the OTA coverage and listing expansion, plus marketing copy. Files are in `LarryBFIS/Revitals`.

> **Coverage gap.** Chat A from Aug 19 to Sep 10 (the kickoff weeks) was only read through that chat's own Sep 10 summary. Everything after Sep 10 was covered. Confirm kickoff-era details (original scope and security rules) against the `rms_pipeline` repo before relying on them.

## Where to start in the new project

1. **OTARecon365™ now has two parts.** Decide whether to keep them under one name:
   - **Recover:** the live product. It audits OTA payouts and charges uncollected virtual cards.
   - **Coverage:** new. It makes sure every hotel is listed and bookable on the required OTAs.
2. **Supply the portfolio list** (hotel name and city or address) so the coverage audit can start (Part B below).
3. **Clear the oldest open items from Chat A** (Part A, section 5): PR #271, contract venues, the Expedia 180-day fix and the scheduled card import.
4. **Update the marketing page.** The OTARecon365™ section in `Marketing Materials/brochure/index.html` (around line 732) describes only Recover.

---

## Part B — From Chat B (Dec 8–14): OTA coverage

**Goal:** every hotel in the portfolio is listed and bookable on at least these channels:
1. Booking.com (whole group)
2. Expedia (whole group)
3. Agoda and Priceline
4. Hotelbeds
5. HotelTonight
6. Airbnb and VRBO
7. WebBeds

**Which channels share an owner:**
- **Booking Holdings:** Booking.com, Agoda, Priceline and KAYAK.
  - A Booking.com listing feeds Booking.com for Business and its affiliate resellers.
  - Agoda and Priceline sometimes show Booking.com rooms, but direct contracts give control of rates, content and promotions.
  - KAYAK, momondo and HotelsCombined are price-comparison sites only.
- **Expedia Group:** one Partner Central listing feeds Expedia, Hotels.com, Orbitz, Travelocity, Hotwire, CheapTickets, ebookers and Wotif. It also feeds Expedia Partner Solutions, the wholesale arm that sells through airlines, banks and card travel sites.
  - **Vrbo** belongs to Expedia but is *not* fed by the hotel listing; it's for whole units.
  - **trivago** is a price-comparison site.
- **Airbnb** owns **HotelTonight**. For standard hotel rooms, use HotelTonight.
- **Hotelbeds** and **WebBeds** are wholesalers (bed banks). They can't be checked on a public site.
  - Confirm through account managers.
  - Watch that wholesale rates don't undercut your public prices on Booking.com and Expedia.

**Audit method:**
1. Export each hotel's channel list from its channel manager, plus its ID on every channel. No ID means not listed.
2. Check the public sites for three dates: next week, +30 days and +90 days. Record one of:
   - Live and bookable
   - Listed but no availability
   - Not found
3. Get the contracted-hotel lists from Hotelbeds and WebBeds.
4. Keep one sheet: hotels down the side, channels across the top, and in each cell the status, ID and date checked. Re-run monthly. This is a candidate for a "coverage" view in the owner portal.

The session has Booking.com, Expedia and trivago tools, so steps 2 and 3 can be partly automated for those sites once the portfolio list is supplied.

---

## Part A — From Chat A (Aug 19 – Dec 2): the recovery product

### 1. What OTARecon365 is
- Product of Build From Ideas (BFIS, "Buildd From Ideas Inc", also called BFIS Labs). Founder Larry Vance, who is non-technical. Repo **LarryBFIS/rms_pipeline**, branch `claude/otarecon365-kickoff-1i4h4u`.
- It recovers money US hotels are owed by OTAs (Booking.com, Expedia, Agoda):
  - uncharged prepaid virtual cards (the live product);
  - commission billed on no-shows and cancellations;
  - no-show and late-cancel fees (#180 added categories; commission disputes still have zero rows because nothing reads OTA invoices);
  - post-arrival modifications.
- Charge deadline:
  - Booking.com: 365 days.
  - **Expedia: 180 days.** The database wrongly uses 365 for all 695 Expedia rows. $1,312.67 of LHM rows are shown as live but are dead.
- Fee model: a share of what is recovered.
  - Standard is **30%**. The contract generator default was set on Sep 11.
  - Plantation Inn and Nova: 25%. Charges are on a gross basis.
  - **LHM portfolio: 15% "going forward"** (Oct 21).
  - Other terms: no setup or monthly fees; the hotel stays merchant of record; Stripe Connect direct charge with `application_fee_amount`; month to month; audit the trailing 365 days first, then monthly.
- Security rules set at kickoff, verbatim, and still binding:
  - "No PAN, CVC, or card expiry fields anywhere…"
  - No scrapers or OTA credential storage.
  - "Never build any 'collect then remit' transfer flows."
  - Owners see only their own properties (RLS).
  - Secrets live in env vars only.
  - Charging was refined: the operator types the card into Stripe's own hosted Checkout.
- **Competitor x·quic.**
  - It does one of our three categories: commission overcharges, audited 72h after checkout with ticketed evidence. It offers a free audit first.
  - Roger offered **15% for VCC + commission**.
  - x·quic believes it is onboarding Jay's properties (Roger: "looking forward to a great partnership").
  - Recommendation: adopt the free-audit offer and the 72-hour cadence; don't match 15%.
  - Blue book artifact: [artifact link redacted]
- Architecture:
  - BFIS Postgres (AWS RDS) is the system of record.
  - Supabase mirror `[Supabase project redacted]` sits under RLS.
  - `db_migrations/*.sql` is applied by `migrate.yml` to BFIS only; the `*_supabase.sql` halves are applied by hand.
  - Vercel portal at portal.buildfromideas.ai, upgraded to **Pro** on Oct 21 (it was capped at 12 functions on Hobby). Function budget is declared as 20.
  - PostgREST caps responses at 1000 rows; the queue now pages.
  - Tests must run with `-B`, and mutation testing is the standard.
  - Email is sent via Resend from [email redacted].

### 2. Decisions (dated)
- **Sep 10:**
  - Hired Shivani Talati as an hourly operator, with role `otarecon365_operator` on 26 properties and login [email redacted] (a Supabase user, no separate mailbox).
  - Clock in/out uses a 30-minute presence check and an output-per-session timesheet (`otr_work_sessions`).
  - Mehul handles onboarding and Shivani handles transactions, on separate tabs.
  - Shivani should see only the OTARecon page.
  - Style: "keep it short & to the point."
- **Sep 11:** 30% default; asked for a flyer.
- **Sep 14:**
  - One contract for all Nova hotels (Sunil Joshi signs); "keep 25% for all".
  - Weekly brief to Plantation Inn ([email redacted]).
- **Sep 15:**
  - Build no-show fee capture first.
  - Change "New link" to "Send Reminder".
  - Amendment for 3 more Nova hotels; it was signed by Sep 20.
- **Sep 20:** "let the operator do" imports.
- **Sep 22:** Charge on the owner-made Stripe accounts and deduct fees. Show bank name, last-4 digits and payout date.
- **Sep 26:** Larry verified all 6 accounts (3 IHG, Western, Salinas, City Center) and asked the assistant to tag them.
- **Sep 29:** Sub-50¢ cards get the terminal status `below_stripe_minimum`.
- **Oct 16:** Two guardrails for the Hattiesburg issue: a commit-time test and a daily reconciliation.
- **Oct 20–21, LHM:**
  - Not a Connect flow. BFIS sends an Excel of transactions and LHM charges the cards itself.
  - BFIS bills via Stripe invoices on handover, at 15%, weekly, with **zero duplicate transactions**.
  - To: [email redacted] and [email redacted]; cc: mehul@ and [email redacted].
- **Oct 21:** "dont send long messages. give me one thing at a time."
- **Nov 18:** RCA fix #1 (import freshness alarm) first.
- **Nov 20:** The contract goes to [email redacted] for review, and Larry sends it for e-signature manually.
- **Nov 23:** Per-prospect token links.
- **Nov 27:** Real .docx output. The portal is internal-only: Larry fills it in himself and gets Word by email or download.
- **Dec 1:**
  - Rajan: Ocean 27 gets a separate contract, and his other 4 hotels share one contract.
  - 30% for Rajan and Shaan.
  - Larry wants a proposal format, with Stripe Connect automated after signature.
  - Successor clause off.

### 3. Deliverables
- **PRs** (https://github.com/LarryBFIS/rms_pipeline/pull/N):
  - 168, 170 (operator role + clock), 171, 172, 173, 174 (operator scope), 175 (30% + flyer), 176, 177 (charge redirect fix), 179 (weekly brief), 180 (no-show categories), 182, 183, 184 (status poller), 187 (11 Nova hotels), 189 (chargeGate + City Center relink), 190, 191, 193 (IHG relink to 1UG; superseded), 194, 195 (payout bank info + IHG live link), 196 (tagger), 197, 198, 199, 202 (below-minimum), 207, 209 (bad-credentials message), 210, 211 (queue paging), 212, 214, 215 (headroom check)
  - 252, 260 (contract links), 263, 267 (.docx), 268, 270 (Download Word / Email it to me), 271 (multi-property contracts; open as of Dec 1)
- **Portal pages:**
  - Operator console: https://portal.buildfromideas.ai/otarecon_ops (staff-only)
  - Owner dashboard: /otarecon.html
  - Contracts: /otarecon_contract
  - Prospect link: /deal/<token>
  - Also: /portal_home.html and /otarecon_flyer.html
- **Key code:**
  - `docs/otarecon_ops.html`
  - `api/otr-charge-session.js`, `api/otr-deal.js`, `api/otr-connect-onboard.js`
  - `middleware.js`
  - `etl/role_assignments.py`, `etl/otarecon_supabase_sync.py`, `etl/supabase_read_headroom.py`, `etl/otarecon_account_status.py`
  - Workflows: `otarecon_import_cards.yml` (manual only), `otarecon_sync.yml`, `migrate.yml`, `smoke.yml`
- **Documents:**
  - Service Activation Form (.docx).
  - Nova_Houma_Group_OTARecon365_Amendment_No_1.
  - Flyer PDF: 2 pages at print width (1455px). The smoke test measures at 1280px, which is a false pass.
  - 90-second silent video (Dec 2).
  - LHM hotels + PulsePilot sheet (Nov 12).
- **Final contract Google Docs (Dec 1):**
  - Rajan, PA portfolio: [Google link redacted]
  - Rajan, Ocean 27: [Google link redacted]
  - Shaan, Clarion Lancaster: [Google link redacted]
  - Shaan, Motel 6 Frackville: [Google link redacted]
  - Earlier drafts were trashed by Larry.
- **Data:** Intake sheet [Google link redacted] Its tabs include `inputs`, "LHM portfolio", "Stripe details" and "Applicable timelines - OTA's". Separately, the Master Data Sheet (All PMS) has a Role_Assignments tab.

### 4. Hotels, clients, people
- **Western Motel Hattiesburg** (us_39402_001, Sai Swaroop LLC), [Stripe acct redacted]:
  - $3,970.03 invoice for dashboard charges with no app fee; uncollected as of Sep 15.
  - 80 cards / $4,480.32 were hidden by the 1000-row cap; fixed by #211.
- **Plantation Inn** (us_70360_001, Nova Houma Hotels LLC; owner Jay): 25%; executed activation form dated Jun 26.
- **City Center Inn** (MY AIR LLC; Jay): [Stripe acct redacted]; form dated Aug 6.
- **Quality Inn Salinas, Capitola, Gilroy** (us_76126/95010/95020):
  - Capitola: [Stripe acct redacted]. Gilroy: [Stripe acct redacted]. Both tagged Oct 15.
  - The net-basis seed conflicts with gross-only (`test_otarecon_gross_only.py` fails).
- **3 IHG hotels, live accounts from Sep 25:**
  - Round Rock [Stripe acct redacted]
  - Hotel Indigo Frisco [Stripe acct redacted]
  - New Braunfels [Stripe acct redacted]
  - Oct 27 queue: $3,713.77 across 574 cards; $1,631.13 charged to date. The 152 Frisco cards under 50¢ are parked.
  - First fee check: $257.72 charged, $64.43 fee (25%).
- **Nova Houma Group / LHM** (Sunil Joshi signs):
  - 11 hotels plus 3 by amendment (Wheeling WV, Martinsburg WV, avid Corpus Christi/Portland TX).
  - LHM billing tab has **11 hotels**. Invoice HIBOWIE-0001 billed Elkton's $447.72 to Bowie, so Bowie was overbilled $89.54 and the amount is double-counted.
  - Four hotels have no invoice prefix.
  - Austin Round Rock is on the LHM tab at 25% but belongs to MDM.
- **Rajan Vesuwala:**
  - 4 PriceCortex PA hotels: us_17013_001 Carlisle, us_17109_001 Harrisburg–Hershey West, us_17110_001 Motel 6 Harrisburg, us_19610_001 Wyomissing.
  - Plus Ocean 27 (Ocean Dream 27).
  - MSA dated Mar 31, 2026.
  - Unresolved: Krish Hospitality INC vs LLC, and Motel 6 Harrisburg at 57 vs 52 rooms.
- **Shaan Vahora:**
  - Clarion Inn Lancaster (KGN Hotels LLC, 1400 Historic Dr, Strasburg PA 17579). Marked ota_recon_365 active, but has no config row.
  - Motel 6 Frackville (PAASS Management LLC, 701 Altamont Blvd, Frackville PA 17931).
- **People:**
  - Larry ([email redacted]; [email redacted])
  - Shivani Talati (operator)
  - Mehul (onboarding, WhatsApp)
  - Aayush Manchanda (Manager – Legal)
  - Jay ([email redacted])
  - Sunil Joshi
  - Roger (x·quic)

### 5. Open items
1. Contracts: the venue is blank on all 4 docs (suggested "New Castle County, Delaware"). Shaan's RMSA date is missing. Merge #271. The Ocean 27 prospect link (`/deal/[token redacted]`, 30%, expires Dec 11) was never used.
2. Proposal format, and automating Stripe Connect after signature (needs an e-sign webhook: DocuSign or Dropbox Sign).
3. Import: rows 1772–1778 have `us_33312_002`, which should be `_001`. Then schedule the import (dry-run then load). RCA item 2: the console stamp (`stampFresh`) shows browser load time, not data age.
4. Headroom Section A still returns 401. Needs Supabase Data API "Max rows".
5. Expedia 180-day deadline fix.
6. LHM billing automation: blocked on `STRIPE_BILLING_KEY` and on the decision whether to backfill already-sent invoices.
7. Flyer is not truly 1 page.
8. Owner dashboard charts (monthly/channel) never built. Weekly brief never sent live.
9. Pre-existing test failures in pulsepilot (pp_* tables unmirrored). `otr_work_sessions` grants are not in a migration.
10. Larry to set a reminder before the `GITHUB_DISPATCH_TOKEN` PAT expires.

### 6. Credentials and setup (names only)
- **Secrets / env:**
  - STRIPE_RESTRICTED_KEY, STRIPE_BILLING_KEY (to create: restricted key on platform [Stripe acct redacted] with Customers/Invoices/Invoice items write)
  - OTR_CHECKOUT_EMAIL (unset in Vercel), PORTAL_ORIGIN
  - GITHUB_DISPATCH_TOKEN (PAT), GITHUB_TOKEN and TRIGGER_PASSPHRASE (Vercel "Needs Attention")
  - ROLE_ASSIGNMENTS_SHEET_ID / _SHEET_NAME, CONTRACT_REVIEW_TO
  - Resend and Vercel keys (set Nov 23)
- **Vercel:** team [Vercel team redacted].
- **Supabase:** project [Supabase project redacted]. Uses the new `sb_publishable_` keys.
- **Grant pitfall:** `service_role` needs explicit table GRANTs. That is why the contract feature returned 502 until Nov 27.
