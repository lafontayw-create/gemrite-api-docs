-- GEMRITE initial PostgreSQL schema
-- Apply to a fresh Neon development database.
-- This migration creates data structures only. Access must go through
-- server-side routes that verify Clerk sessions and scope every query by
-- the verified Clerk user ID. Never expose the Neon connection string to a browser.

begin;

create table if not exists app_users (
  clerk_user_id text primary key,
  display_name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists gems (
  id uuid primary key default gen_random_uuid(),
  owner_clerk_user_id text not null references app_users(clerk_user_id) on delete cascade,
  display_name text not null,
  stone_type text,
  variety text,
  natural_or_synthetic text check (
    natural_or_synthetic is null or natural_or_synthetic in ('natural', 'synthetic', 'treated', 'unknown', 'unverified')
  ),
  color_description text,
  cut_description text,
  clarity_description text,
  carat_weight numeric(10,3) check (carat_weight is null or carat_weight >= 0),
  moh_hardness numeric(4,2) check (moh_hardness is null or (moh_hardness >= 0 and moh_hardness <= 10)),
  identification_notes text,
  estimate_low numeric(14,2) check (estimate_low is null or estimate_low >= 0),
  estimate_high numeric(14,2) check (estimate_high is null or estimate_high >= 0),
  estimate_currency char(3),
  estimate_method text,
  estimate_created_at timestamptz,
  estimate_disclaimer text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint gems_estimate_range_valid check (
    estimate_low is null or estimate_high is null or estimate_high >= estimate_low
  ),
  unique (id, owner_clerk_user_id)
);

create index if not exists gems_owner_created_idx
  on gems(owner_clerk_user_id, created_at desc);

create table if not exists gem_evidence (
  id uuid primary key default gen_random_uuid(),
  gem_id uuid not null,
  owner_clerk_user_id text not null,
  object_key text not null unique,
  original_file_name text,
  media_type text not null,
  byte_size bigint check (byte_size is null or byte_size >= 0),
  sha256_hex text,
  captured_at timestamptz,
  created_at timestamptz not null default now(),
  constraint gem_evidence_gem_owner_fk
    foreign key (gem_id, owner_clerk_user_id)
    references gems(id, owner_clerk_user_id) on delete cascade
);

create index if not exists gem_evidence_gem_idx
  on gem_evidence(gem_id, created_at desc);

create table if not exists ownership_events (
  id uuid primary key default gen_random_uuid(),
  gem_id uuid not null,
  owner_clerk_user_id text not null,
  event_type text not null check (
    event_type in ('acquired', 'appraised', 'transferred', 'inherited', 'sold', 'note')
  ),
  event_date date,
  description text,
  created_at timestamptz not null default now(),
  constraint ownership_events_gem_owner_fk
    foreign key (gem_id, owner_clerk_user_id)
    references gems(id, owner_clerk_user_id) on delete cascade
);

create index if not exists ownership_events_gem_date_idx
  on ownership_events(gem_id, event_date desc);

create table if not exists family_stories (
  id uuid primary key default gen_random_uuid(),
  gem_id uuid not null,
  owner_clerk_user_id text not null,
  title text not null,
  story text not null,
  visibility text not null default 'private' check (visibility in ('private', 'shared_by_owner')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint family_stories_gem_owner_fk
    foreign key (gem_id, owner_clerk_user_id)
    references gems(id, owner_clerk_user_id) on delete cascade
);

create index if not exists family_stories_gem_idx
  on family_stories(gem_id, created_at desc);

create table if not exists marketplace_listings (
  id uuid primary key default gen_random_uuid(),
  gem_id uuid not null,
  seller_clerk_user_id text not null,
  title text not null,
  description text,
  asking_price numeric(14,2) check (asking_price is null or asking_price >= 0),
  currency char(3),
  status text not null default 'draft' check (
    status in ('draft', 'pending_review', 'published', 'paused', 'sold', 'withdrawn', 'rejected')
  ),
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint marketplace_listing_gem_owner_fk
    foreign key (gem_id, seller_clerk_user_id)
    references gems(id, owner_clerk_user_id) on delete cascade
);

create index if not exists marketplace_public_idx
  on marketplace_listings(status, published_at desc);

create index if not exists marketplace_seller_idx
  on marketplace_listings(seller_clerk_user_id, created_at desc);

comment on table gems is
  'Private owner gemstone records. Photo-based AI assessments are estimates, not lab reports or guaranteed valuations.';
comment on table gem_evidence is
  'Private object metadata only; store image/document bytes in a private object-storage bucket.';
comment on table ownership_events is
  'Private provenance timeline; do not imply independently verified ownership unless evidence supports it.';
comment on table family_stories is
  'Private legacy stories by default.';
comment on table marketplace_listings is
  'Listings are public only through an authorized route when status = published; never expose seller-private gem data.';

commit;
