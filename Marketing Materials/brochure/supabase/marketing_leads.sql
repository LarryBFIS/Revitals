-- Leads from the free RevVitals report landing pages (ChatGPT ads and other campaigns).
-- The browser may only INSERT; nobody can read leads with the public key.
create table if not exists public.marketing_leads (
  id              bigint generated always as identity primary key,
  created_at      timestamptz not null default now(),
  hotel_name      text not null check (char_length(hotel_name) between 1 and 200),
  city            text not null check (char_length(city) between 1 and 200),
  rooms           integer check (rooms between 1 and 5000),
  hotel_type      text check (char_length(hotel_type) <= 100),
  role            text check (char_length(role) <= 100),
  concern         text check (char_length(concern) <= 200),
  full_name       text not null check (char_length(full_name) between 1 and 200),
  email           text not null check (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$' and char_length(email) <= 320),
  phone           text check (char_length(phone) <= 50),
  landing_variant text check (char_length(landing_variant) <= 50),
  utm_source      text check (char_length(utm_source) <= 200),
  utm_medium      text check (char_length(utm_medium) <= 200),
  utm_campaign    text check (char_length(utm_campaign) <= 200),
  utm_content     text check (char_length(utm_content) <= 200),
  utm_term        text check (char_length(utm_term) <= 200),
  referrer        text check (char_length(referrer) <= 1000),
  page_url        text check (char_length(page_url) <= 1000),
  qualified       boolean generated always as (coalesce(rooms, 0) >= 15) stored,
  status          text not null default 'new'
);

alter table public.marketing_leads enable row level security;

create policy "anyone can submit a lead"
  on public.marketing_leads for insert to anon
  with check (status = 'new');

revoke all on public.marketing_leads from anon, authenticated;
grant insert (hotel_name, city, rooms, hotel_type, role, concern, full_name, email, phone,
              landing_variant, utm_source, utm_medium, utm_campaign, utm_content, utm_term,
              referrer, page_url)
  on public.marketing_leads to anon;
