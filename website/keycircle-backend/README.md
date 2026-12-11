# KeyCircle: live app

KeyCircle lets a hotel thank the people who choose it for their company, and collect their details with consent.

| Piece | Where |
| --- | --- |
| Admin page (hotel team) | `website/static/keycircle/admin.html` → `buildfromideas.ai/keycircle/admin` |
| Form the QR code opens | `website/static/keycircle/join.html` → `buildfromideas.ai/keycircle/join?t=…` |
| Connection settings | `website/static/keycircle/config.js` (project URL and publishable key; both are public by design) |
| Supabase JS (vendored, v2.86.0) | `website/static/keycircle/supabase-2.86.0.js` |
| Database | Supabase project **keycircle** (`atfzkxdkijacfkfnrphq`, us-east-1). Schema in `schema.sql` |
| QR image function | `functions/kc-qr/index.ts`, deployed as `kc-qr` (public) |
| Product demo (illustrative data) | `Marketing Materials/brochure/keycircle/index.html` → `buildfromideas.ai/keycircle` |

`website/build.py` copies `static/keycircle/` into `public/keycircle/`. Run `python3 build.py` after any change.

## How it works

1. A hotel admin signs in, adds a key account (name, email, company) and clicks **Write the thank-you email**.
2. **Copy email** puts a ready-made email on the clipboard, with that person's QR code and a button. The admin pastes it
   into a new message in Outlook or Gmail and sends it from their own mailbox. **Open in email app** sends a plain-text version.
3. The person scans the code or clicks the button and lands on a one-minute form: name, title, email, mobile, birthday,
   interests and a required consent box. An optional second step asks about family, favourites, gift limit and address.
4. Their answers appear on the admin page. The hotel adds the business they bring (revenue and room nights over 12 months),
   which sets the tier: Platinum $150K+, Gold $50K–150K, Silver $15K–50K, Emerging under $15K.

## Security

- Row-level security on every table: hotel admins see and change only their own hotel's data.
- The form never touches the tables directly. It calls four functions that need the person's unguessable link token
  (`kc_invite_info`, `kc_submit_basic`, `kc_submit_more`, `kc_forget_me`). Saving requires consent.
- The person can delete what they shared at any time from the form (**Delete my details**).
- Supabase's security advisor flags those four functions as callable without signing in. That is intended.

## Adding a hotel and its first admin

Run in the Supabase SQL editor for the **keycircle** project:

```sql
insert into public.kc_hotels (name, gm_name) values ('Hotel name', 'GM name') returning id;
insert into public.kc_member_invites (email, hotel_id) values ('gm@example.com', '<id from above>');
```

The admin then opens `buildfromideas.ai/keycircle/admin`, creates an account with that email and confirms it. They get
access on their next sign-in. From then on, they can add their own team under **Hotel settings → Team**.

## Supabase settings to set once (Authentication → URL Configuration)

- **Site URL:** `https://buildfromideas.ai/keycircle/admin`
- **Redirect URLs:** add `https://buildfromideas.ai/keycircle/admin`

Without these, the confirmation email links to `localhost`. The built-in email sender is also heavily rate-limited, so
before onboarding many hotels set up custom SMTP (Authentication → Emails → SMTP settings).

## Not built yet

- Password reset (needs the redirect URLs above first).
- Automatic revenue from BFIS PMS. Revenue and room nights are typed in by the hotel for now.
- Sending the email from the app itself. Today the hotel sends it from its own mailbox.
