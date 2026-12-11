-- KeyCircle database (Supabase project "keycircle", ref atfzkxdkijacfkfnrphq).
-- This file reproduces the live schema. It was applied as three migrations:
-- keycircle_core, keycircle_private_helper, keycircle_invite_info_full.

-- Hotels (BYLD clients)
create table public.kc_hotels (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 120),
  gm_name text check (char_length(gm_name) <= 120),
  gm_title text default 'General Manager' check (char_length(gm_title) <= 120),
  gm_phone text check (char_length(gm_phone) <= 40),
  created_at timestamptz not null default now()
);

-- Who may manage a hotel's key accounts
create table public.kc_members (
  hotel_id uuid not null references public.kc_hotels(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'admin' check (role in ('admin')),
  created_at timestamptz not null default now(),
  primary key (hotel_id, user_id)
);
create index on public.kc_members(user_id);

-- Emails allowed to become members once they sign in with a confirmed address
create table public.kc_member_invites (
  email text not null check (email = lower(email)),
  hotel_id uuid not null references public.kc_hotels(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (email, hotel_id)
);
create index on public.kc_member_invites(hotel_id);

-- Key accounts (corporate decision makers)
create table public.kc_contacts (
  id uuid primary key default gen_random_uuid(),
  hotel_id uuid not null references public.kc_hotels(id) on delete cascade,
  token uuid not null unique default gen_random_uuid(),
  status text not null default 'invited' check (status in ('invited','completed')),
  first_name text not null check (char_length(first_name) between 1 and 80),
  last_name text check (char_length(last_name) <= 80),
  email text check (char_length(email) <= 200),
  company text check (char_length(company) <= 160),
  title text check (char_length(title) <= 160),
  mobile text check (char_length(mobile) <= 40),
  birthday text check (char_length(birthday) <= 20),
  interests text[] not null default '{}',
  anniversary text check (char_length(anniversary) <= 20),
  partner_name text check (char_length(partner_name) <= 80),
  children text check (char_length(children) <= 200),
  address text check (char_length(address) <= 400),
  favourite_team text check (char_length(favourite_team) <= 120),
  favourites text check (char_length(favourites) <= 400),
  dietary text check (char_length(dietary) <= 200),
  thank_pref text check (char_length(thank_pref) <= 80),
  gift_limit text check (char_length(gift_limit) <= 40),
  consent_at timestamptz,
  marketing_opt_in boolean not null default false,
  linked_accounts text check (char_length(linked_accounts) <= 400),
  revenue_12m numeric(12,2) check (revenue_12m >= 0),
  room_nights_12m integer check (room_nights_12m >= 0),
  notes text check (char_length(notes) <= 2000),
  invited_at timestamptz not null default now(),
  completed_at timestamptz,
  created_by uuid references auth.users(id) on delete set null default auth.uid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index on public.kc_contacts(hotel_id);
create index on public.kc_contacts(created_by);

create or replace function public.kc_touch() returns trigger language plpgsql set search_path = '' as $$
begin new.updated_at := now(); return new; end $$;
create trigger kc_contacts_touch before update on public.kc_contacts for each row execute function public.kc_touch();

-- Membership check used by policies (kept out of the public API schema)
create schema if not exists kc_private;
revoke all on schema kc_private from public, anon;
grant usage on schema kc_private to authenticated;
create or replace function kc_private.kc_is_member(p_hotel uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.kc_members m where m.hotel_id = p_hotel and m.user_id = (select auth.uid()));
$$;
revoke all on function kc_private.kc_is_member(uuid) from public, anon;
grant execute on function kc_private.kc_is_member(uuid) to authenticated;

alter table public.kc_hotels enable row level security;
alter table public.kc_members enable row level security;
alter table public.kc_member_invites enable row level security;
alter table public.kc_contacts enable row level security;

create policy "members read their hotels" on public.kc_hotels for select to authenticated using (kc_private.kc_is_member(id));
create policy "members update their hotels" on public.kc_hotels for update to authenticated using (kc_private.kc_is_member(id)) with check (kc_private.kc_is_member(id));
create policy "members read memberships" on public.kc_members for select to authenticated using (kc_private.kc_is_member(hotel_id));
create policy "members read invites" on public.kc_member_invites for select to authenticated using (kc_private.kc_is_member(hotel_id));
create policy "members add invites" on public.kc_member_invites for insert to authenticated with check (kc_private.kc_is_member(hotel_id));
create policy "members remove invites" on public.kc_member_invites for delete to authenticated using (kc_private.kc_is_member(hotel_id));
create policy "members read contacts" on public.kc_contacts for select to authenticated using (kc_private.kc_is_member(hotel_id));
create policy "members add contacts" on public.kc_contacts for insert to authenticated with check (kc_private.kc_is_member(hotel_id));
create policy "members edit contacts" on public.kc_contacts for update to authenticated using (kc_private.kc_is_member(hotel_id)) with check (kc_private.kc_is_member(hotel_id));
create policy "members delete contacts" on public.kc_contacts for delete to authenticated using (kc_private.kc_is_member(hotel_id));

revoke all on public.kc_hotels, public.kc_members, public.kc_member_invites, public.kc_contacts from anon;

-- Signed-in user claims any hotel invites for their confirmed email
create or replace function public.kc_claim_invites() returns integer
language plpgsql security definer set search_path = '' as $$
declare v_email text; v_n integer;
begin
  select lower(u.email) into v_email from auth.users u
   where u.id = auth.uid() and u.email_confirmed_at is not null;
  if v_email is null then return 0; end if;
  insert into public.kc_members(hotel_id, user_id)
    select i.hotel_id, auth.uid() from public.kc_member_invites i where i.email = v_email
    on conflict do nothing;
  get diagnostics v_n = row_count;
  return v_n;
end $$;
revoke all on function public.kc_claim_invites() from public, anon;
grant execute on function public.kc_claim_invites() to authenticated;

-- Public (QR link) functions: only the holder of the unguessable token can read or write that one record.
create or replace function public.kc_invite_info(p_token uuid)
returns table (hotel_name text, first_name text, last_name text, email text, company text, title text, mobile text, birthday text,
  interests text[], status text, anniversary text, partner_name text, children text, address text, favourite_team text,
  favourites text, dietary text, thank_pref text, gift_limit text, marketing_opt_in boolean)
language sql stable security definer set search_path = '' as $$
  select h.name, c.first_name, c.last_name, c.email, c.company, c.title, c.mobile, c.birthday, c.interests, c.status,
         c.anniversary, c.partner_name, c.children, c.address, c.favourite_team, c.favourites, c.dietary, c.thank_pref,
         c.gift_limit, c.marketing_opt_in
    from public.kc_contacts c join public.kc_hotels h on h.id = c.hotel_id
   where c.token = p_token;
$$;

create or replace function public.kc_submit_basic(
  p_token uuid, p_first_name text, p_last_name text, p_title text, p_email text, p_mobile text,
  p_birthday text, p_interests text[], p_consent boolean, p_marketing boolean)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  if coalesce(p_consent, false) is not true then raise exception 'consent required'; end if;
  if coalesce(trim(p_first_name), '') = '' then raise exception 'first name required'; end if;
  if coalesce(array_length(p_interests, 1), 0) > 20 then raise exception 'too many interests'; end if;
  update public.kc_contacts set
    first_name = left(trim(p_first_name), 80),
    last_name = nullif(left(trim(coalesce(p_last_name, '')), 80), ''),
    title = nullif(left(trim(coalesce(p_title, '')), 160), ''),
    email = nullif(left(trim(coalesce(p_email, '')), 200), ''),
    mobile = nullif(left(trim(coalesce(p_mobile, '')), 40), ''),
    birthday = nullif(left(trim(coalesce(p_birthday, '')), 20), ''),
    interests = coalesce((select array_agg(left(x, 40)) from unnest(p_interests) x where trim(x) <> ''), '{}'),
    consent_at = coalesce(consent_at, now()),
    marketing_opt_in = coalesce(p_marketing, false),
    status = 'completed',
    completed_at = coalesce(completed_at, now())
  where token = p_token;
  return found;
end $$;

create or replace function public.kc_submit_more(
  p_token uuid, p_anniversary text, p_partner_name text, p_children text, p_address text,
  p_favourite_team text, p_favourites text, p_dietary text, p_thank_pref text, p_gift_limit text)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  update public.kc_contacts set
    anniversary = nullif(left(trim(coalesce(p_anniversary, '')), 20), ''),
    partner_name = nullif(left(trim(coalesce(p_partner_name, '')), 80), ''),
    children = nullif(left(trim(coalesce(p_children, '')), 200), ''),
    address = nullif(left(trim(coalesce(p_address, '')), 400), ''),
    favourite_team = nullif(left(trim(coalesce(p_favourite_team, '')), 120), ''),
    favourites = nullif(left(trim(coalesce(p_favourites, '')), 400), ''),
    dietary = nullif(left(trim(coalesce(p_dietary, '')), 200), ''),
    thank_pref = nullif(left(trim(coalesce(p_thank_pref, '')), 80), ''),
    gift_limit = nullif(left(trim(coalesce(p_gift_limit, '')), 40), '')
  where token = p_token and consent_at is not null;
  return found;
end $$;

-- The person can withdraw: wipes everything they shared and marks the record.
create or replace function public.kc_forget_me(p_token uuid) returns boolean
language plpgsql security definer set search_path = '' as $$
begin
  update public.kc_contacts set
    mobile = null, birthday = null, interests = '{}', anniversary = null, partner_name = null, children = null,
    address = null, favourite_team = null, favourites = null, dietary = null, thank_pref = null, gift_limit = null,
    consent_at = null, marketing_opt_in = false, status = 'invited', completed_at = null,
    notes = coalesce(notes || E'\n', '') || 'Personal details deleted at their request on ' || to_char(now(), 'YYYY-MM-DD') || '.'
  where token = p_token;
  return found;
end $$;

revoke all on function public.kc_invite_info(uuid) from public;
revoke all on function public.kc_submit_basic(uuid,text,text,text,text,text,text,text[],boolean,boolean) from public;
revoke all on function public.kc_submit_more(uuid,text,text,text,text,text,text,text,text,text) from public;
revoke all on function public.kc_forget_me(uuid) from public;
grant execute on function public.kc_invite_info(uuid) to anon, authenticated;
grant execute on function public.kc_submit_basic(uuid,text,text,text,text,text,text,text[],boolean,boolean) to anon, authenticated;
grant execute on function public.kc_submit_more(uuid,text,text,text,text,text,text,text,text,text) to anon, authenticated;
grant execute on function public.kc_forget_me(uuid) to anon, authenticated;
