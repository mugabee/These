-- Twese — Phase 1: accounts, drivers, vehicles, rides, settings
-- Applies on Supabase (Postgres 15+ with the auth schema).
-- Money is stored in whole Rwandan francs (RWF). Times are timestamptz.

create extension if not exists postgis with schema extensions;

-- ---------------------------------------------------------------------------
-- Types
-- ---------------------------------------------------------------------------
create type public.driver_status as enum ('pending', 'approved', 'rejected');
create type public.ride_status   as enum ('scheduled', 'in_progress', 'completed', 'cancelled');

-- ---------------------------------------------------------------------------
-- Settings: one row, editable by admins only (SRS FR-11.2, NFR-7.2)
-- ---------------------------------------------------------------------------
create table public.settings (
  id                      boolean primary key default true check (id),  -- forces a single row
  base_fare_rwf           integer not null default 1000 check (base_fare_rwf >= 0),
  per_km_rwf              integer not null default 400  check (per_km_rwf >= 0),
  road_factor             numeric(3,2) not null default 1.30 check (road_factor >= 1),
  min_per_seat_rwf        integer not null default 500  check (min_per_seat_rwf >= 0),
  driver_fare_min_pct     integer not null default 80   check (driver_fare_min_pct between 1 and 100),
  driver_fare_max_pct     integer not null default 120  check (driver_fare_max_pct >= 100),
  seat_price_rounding_rwf integer not null default 50   check (seat_price_rounding_rwf > 0),
  match_radius_m          integer not null default 1000 check (match_radius_m > 0),
  match_window_minutes    integer not null default 20   check (match_window_minutes > 0),
  price_lock_minutes      integer not null default 15   check (price_lock_minutes >= 0),
  commission_pct          integer not null default 10   check (commission_pct between 0 and 100),
  updated_at              timestamptz not null default now()
);
insert into public.settings (id) values (true);

-- ---------------------------------------------------------------------------
-- Profiles: one per signed-up user. Phone numbers stay in auth.users only.
-- ---------------------------------------------------------------------------
create table public.profiles (
  id            uuid primary key references auth.users (id) on delete cascade,
  first_name    text check (char_length(first_name) between 1 and 50),
  photo_path    text,                       -- path in the 'avatars' storage bucket
  gender        text check (gender in ('female', 'male')),  -- optional; needed for women-only rides
  language      text not null default 'rw' check (language in ('rw', 'en')),
  is_admin      boolean not null default false,
  is_suspended  boolean not null default false,
  created_at    timestamptz not null default now()
);

-- Create a profile automatically when someone signs up.
create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id) values (new.id);
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Helpers used by policies. SECURITY DEFINER so they can read profiles without
-- triggering profile policies (avoids recursion).
create function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select p.is_admin and not p.is_suspended
                   from public.profiles p where p.id = auth.uid()), false);
$$;

create function public.is_active_user()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select not p.is_suspended
                   from public.profiles p where p.id = auth.uid()), false);
$$;

-- What other users may see about a person: first name and photo only.
create view public.public_profiles
with (security_barrier = true)
as
  select id, first_name, photo_path
  from public.profiles
  where not is_suspended;

-- ---------------------------------------------------------------------------
-- Drivers: application + approval (SRS FR-1.4, FR-3.5)
-- ---------------------------------------------------------------------------
create table public.drivers (
  user_id           uuid primary key references public.profiles (id) on delete cascade,
  licence_number    text not null check (char_length(licence_number) between 3 and 40),
  id_document_path  text,   -- 'driver-documents' bucket: <user_id>/national_id.jpg
  licence_doc_path  text,   -- 'driver-documents' bucket: <user_id>/licence.jpg
  status            public.driver_status not null default 'pending',
  rejection_reason  text,
  is_busy           boolean not null default false,
  submitted_at      timestamptz not null default now(),
  reviewed_at       timestamptz,
  reviewed_by       uuid references public.profiles (id)
);

create function public.is_approved_driver()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.drivers d
    join public.profiles p on p.id = d.user_id
    where d.user_id = auth.uid() and d.status = 'approved' and not p.is_suspended
  );
$$;

-- ---------------------------------------------------------------------------
-- Vehicles
-- ---------------------------------------------------------------------------
create table public.vehicles (
  id                   uuid primary key default gen_random_uuid(),
  driver_id            uuid not null references public.drivers (user_id) on delete cascade,
  plate                text not null check (char_length(plate) between 4 and 12),
  make_model           text not null,
  colour               text not null,
  passenger_seats      integer not null check (passenger_seats between 1 and 7),
  insurance_expires_on date,
  registration_doc_path text,  -- 'driver-documents' bucket
  photo_path           text,   -- 'driver-documents' bucket
  is_active            boolean not null default true,
  created_at           timestamptz not null default now(),
  unique (plate)
);
create index on public.vehicles (driver_id);

-- ---------------------------------------------------------------------------
-- Repeating rides (SRS FR-3.3) and rides (FR-3.1)
-- ---------------------------------------------------------------------------
create table public.ride_series (
  id              uuid primary key default gen_random_uuid(),
  driver_id       uuid not null references public.drivers (user_id) on delete cascade,
  vehicle_id      uuid not null references public.vehicles (id),
  pickup          extensions.geography(Point, 4326) not null,
  pickup_label    text not null,
  dropoff         extensions.geography(Point, 4326) not null,
  dropoff_label   text not null,
  departure_time  time not null,                 -- Kigali local time
  repeat_days     smallint[] not null check (repeat_days <@ array[1,2,3,4,5,6,7]::smallint[]
                                             and cardinality(repeat_days) > 0),  -- ISO: 1 = Monday
  seats_offered   integer not null check (seats_offered between 1 and 7),
  trip_fare_rwf   integer not null check (trip_fare_rwf > 0),
  women_only      boolean not null default false,
  is_active       boolean not null default true,
  created_at      timestamptz not null default now()
);

create table public.rides (
  id              uuid primary key default gen_random_uuid(),
  driver_id       uuid not null references public.drivers (user_id) on delete cascade,
  vehicle_id      uuid not null references public.vehicles (id),
  series_id       uuid references public.ride_series (id) on delete set null,
  pickup          extensions.geography(Point, 4326) not null,
  pickup_label    text not null,
  dropoff         extensions.geography(Point, 4326) not null,
  dropoff_label   text not null,
  departure_at    timestamptz not null,
  seats_offered   integer not null check (seats_offered between 1 and 7),
  trip_fare_rwf   integer not null check (trip_fare_rwf > 0),
  women_only      boolean not null default false,
  status          public.ride_status not null default 'scheduled',
  cancelled_at    timestamptz,
  created_at      timestamptz not null default now(),
  unique (series_id, departure_at)
);
create index rides_pickup_gix   on public.rides using gist (pickup);
create index rides_dropoff_gix  on public.rides using gist (dropoff);
create index rides_departure_ix on public.rides (departure_at) where status = 'scheduled';
create index on public.rides (driver_id);

-- ---------------------------------------------------------------------------
-- Pricing functions
-- ---------------------------------------------------------------------------

-- Suggested fare for the whole car: base + per-km × straight-line distance × road factor.
-- (Later: replace straight-line distance with the real road distance from the maps API.)
create function public.suggest_trip_fare(
  pickup  extensions.geography,
  dropoff extensions.geography
)
returns integer
language sql
stable
set search_path = ''
as $$
  select (s.base_fare_rwf
          + ceil(extensions.st_distance(pickup, dropoff) / 1000.0 * s.road_factor * s.per_km_rwf))::integer
  from public.settings s;
$$;

-- Price per seat for a given number of riders (SRS FR-6.2).
-- = max(minimum per seat, trip fare ÷ riders), rounded UP to the settings rounding step.
create function public.price_per_seat(trip_fare_rwf integer, riders integer)
returns integer
language sql
stable
set search_path = ''
as $$
  select greatest(
           s.min_per_seat_rwf,
           (ceil(trip_fare_rwf::numeric / greatest(riders, 1) / s.seat_price_rounding_rwf)
              * s.seat_price_rounding_rwf)::integer
         )
  from public.settings s;
$$;

-- Keep the driver's fare within the admin limits around the suggested fare (FR-3.2).
create function public.check_trip_fare()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  suggested integer;
  s public.settings;
begin
  select * into s from public.settings;
  suggested := public.suggest_trip_fare(new.pickup, new.dropoff);
  if new.trip_fare_rwf < ceil(suggested * s.driver_fare_min_pct / 100.0)
     or new.trip_fare_rwf > floor(suggested * s.driver_fare_max_pct / 100.0) then
    raise exception 'Trip fare % RWF is outside the allowed range (% to % RWF)',
      new.trip_fare_rwf,
      ceil(suggested * s.driver_fare_min_pct / 100.0)::integer,
      floor(suggested * s.driver_fare_max_pct / 100.0)::integer
      using errcode = 'check_violation';
  end if;
  return new;
end;
$$;

create trigger rides_check_fare
  before insert or update of trip_fare_rwf, pickup, dropoff on public.rides
  for each row execute function public.check_trip_fare();

create trigger ride_series_check_fare
  before insert or update of trip_fare_rwf, pickup, dropoff on public.ride_series
  for each row execute function public.check_trip_fare();

-- Ride sanity checks: vehicle belongs to the driver, enough seats, future departure.
create function public.check_ride_vehicle()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v public.vehicles;
begin
  select * into v from public.vehicles where id = new.vehicle_id;
  if v.id is null or v.driver_id <> new.driver_id or not v.is_active then
    raise exception 'Vehicle does not belong to this driver or is not active'
      using errcode = 'check_violation';
  end if;
  if new.seats_offered > v.passenger_seats then
    raise exception 'This vehicle has only % passenger seats', v.passenger_seats
      using errcode = 'check_violation';
  end if;
  return new;
end;
$$;

create trigger rides_check_vehicle
  before insert or update of vehicle_id, seats_offered on public.rides
  for each row execute function public.check_ride_vehicle();

create trigger ride_series_check_vehicle
  before insert or update of vehicle_id, seats_offered on public.ride_series
  for each row execute function public.check_ride_vehicle();

create function public.check_ride_departure()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.departure_at <= now() and (tg_op = 'INSERT' or new.departure_at is distinct from old.departure_at) then
    raise exception 'Departure time must be in the future' using errcode = 'check_violation';
  end if;
  if tg_op = 'UPDATE' and old.status = 'cancelled' and new.status <> 'cancelled' then
    raise exception 'A cancelled ride cannot be reopened; post a new ride instead'
      using errcode = 'check_violation';
  end if;
  if tg_op = 'UPDATE' and new.status = 'cancelled' and old.status <> 'cancelled' then
    new.cancelled_at := now();
  end if;
  return new;
end;
$$;

create trigger rides_check_departure
  before insert or update on public.rides
  for each row execute function public.check_ride_departure();

-- Create the rides of every active series for the next N days (default 7).
-- Safe to run many times: existing rides are skipped. Schedule it daily (pg_cron) later.
create function public.generate_series_rides(days_ahead integer default 7)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  created integer;
begin
  insert into public.rides (driver_id, vehicle_id, series_id, pickup, pickup_label,
                            dropoff, dropoff_label, departure_at, seats_offered,
                            trip_fare_rwf, women_only)
  select rs.driver_id, rs.vehicle_id, rs.id, rs.pickup, rs.pickup_label,
         rs.dropoff, rs.dropoff_label,
         ((d::date + rs.departure_time) at time zone 'Africa/Kigali'),
         rs.seats_offered, rs.trip_fare_rwf, rs.women_only
  from public.ride_series rs
  join public.drivers dr on dr.user_id = rs.driver_id and dr.status = 'approved'
  cross join generate_series((now() at time zone 'Africa/Kigali')::date,
                             (now() at time zone 'Africa/Kigali')::date + days_ahead,
                             interval '1 day') d
  where rs.is_active
    and extract(isodow from d)::smallint = any (rs.repeat_days)
    and ((d::date + rs.departure_time) at time zone 'Africa/Kigali') > now()
  on conflict (series_id, departure_at) do nothing;
  get diagnostics created = row_count;
  return created;
end;
$$;

-- ---------------------------------------------------------------------------
-- Admin actions (only through these functions)
-- ---------------------------------------------------------------------------
create function public.approve_driver(driver uuid, approve boolean, reason text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.is_admin() then
    raise exception 'Only admins can review drivers' using errcode = 'insufficient_privilege';
  end if;
  if not approve and coalesce(trim(reason), '') = '' then
    raise exception 'A reason is required when rejecting a driver' using errcode = 'check_violation';
  end if;
  update public.drivers
     set status = case when approve then 'approved'::public.driver_status
                       else 'rejected'::public.driver_status end,
         rejection_reason = case when approve then null else reason end,
         reviewed_at = now(),
         reviewed_by = auth.uid()
   where user_id = driver;
  if not found then
    raise exception 'Driver application not found' using errcode = 'no_data_found';
  end if;
end;
$$;

create function public.set_user_suspended(target uuid, suspended boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.is_admin() then
    raise exception 'Only admins can suspend users' using errcode = 'insufficient_privilege';
  end if;
  update public.profiles set is_suspended = suspended where id = target;
end;
$$;

-- ---------------------------------------------------------------------------
-- Row-level security
-- ---------------------------------------------------------------------------
alter table public.settings    enable row level security;
alter table public.profiles    enable row level security;
alter table public.drivers     enable row level security;
alter table public.vehicles    enable row level security;
alter table public.ride_series enable row level security;
alter table public.rides       enable row level security;

-- Start from nothing; grant only what the app needs.
revoke all on public.settings, public.profiles, public.drivers, public.vehicles,
              public.ride_series, public.rides from anon, authenticated;
revoke all on public.public_profiles from anon, authenticated;
revoke execute on function public.generate_series_rides(integer) from public, anon, authenticated;
revoke execute on function public.handle_new_user() from public, anon, authenticated;

-- settings: everyone signed in can read; only admins can change
grant select on public.settings to authenticated;
grant update (base_fare_rwf, per_km_rwf, road_factor, min_per_seat_rwf, driver_fare_min_pct,
              driver_fare_max_pct, seat_price_rounding_rwf, match_radius_m,
              match_window_minutes, price_lock_minutes, commission_pct, updated_at)
  on public.settings to authenticated;
create policy settings_read  on public.settings for select to authenticated using (true);
create policy settings_admin on public.settings for update to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- profiles: you read and edit your own; admins read all. Others use public_profiles.
grant select on public.profiles to authenticated;
grant update (first_name, photo_path, gender, language) on public.profiles to authenticated;
create policy profiles_read_own on public.profiles for select to authenticated
  using (id = auth.uid() or public.is_admin());
create policy profiles_update_own on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());

grant select on public.public_profiles to authenticated;

-- drivers: apply for yourself; read your own application; admins read all.
-- Status changes only through approve_driver().
grant select on public.drivers to authenticated;
grant insert (user_id, licence_number, id_document_path, licence_doc_path) on public.drivers to authenticated;
grant update (licence_number, id_document_path, licence_doc_path, is_busy) on public.drivers to authenticated;
create policy drivers_read on public.drivers for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
create policy drivers_apply on public.drivers for insert to authenticated
  with check (user_id = auth.uid() and public.is_active_user());
create policy drivers_update_own on public.drivers for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Editing your documents after a decision sends the application back to review.
create function public.driver_docs_changed()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if (new.licence_number, new.id_document_path, new.licence_doc_path)
     is distinct from (old.licence_number, old.id_document_path, old.licence_doc_path)
     and not public.is_admin() then
    new.status := 'pending';
    new.reviewed_at := null;
    new.reviewed_by := null;
  end if;
  return new;
end;
$$;
create trigger drivers_docs_changed
  before update on public.drivers
  for each row execute function public.driver_docs_changed();

-- vehicles: drivers manage their own; admins read all.
-- (Phase 3 will let riders see the vehicle of a ride they joined.)
grant select, insert, update on public.vehicles to authenticated;
create policy vehicles_read on public.vehicles for select to authenticated
  using (driver_id = auth.uid() or public.is_admin());
create policy vehicles_insert on public.vehicles for insert to authenticated
  with check (driver_id = auth.uid() and public.is_active_user());
create policy vehicles_update on public.vehicles for update to authenticated
  using (driver_id = auth.uid()) with check (driver_id = auth.uid());

-- ride_series: approved drivers manage their own.
grant select, insert, update on public.ride_series to authenticated;
create policy series_read on public.ride_series for select to authenticated
  using (driver_id = auth.uid() or public.is_admin());
create policy series_insert on public.ride_series for insert to authenticated
  with check (driver_id = auth.uid() and public.is_approved_driver());
create policy series_update on public.ride_series for update to authenticated
  using (driver_id = auth.uid()) with check (driver_id = auth.uid() and public.is_approved_driver());

-- rides: any active signed-in user can see scheduled rides (for search);
-- approved drivers create and edit their own. No deletes: cancel instead.
grant select on public.rides to authenticated;
grant insert (driver_id, vehicle_id, pickup, pickup_label, dropoff, dropoff_label,
              departure_at, seats_offered, trip_fare_rwf, women_only)
  on public.rides to authenticated;
grant update (vehicle_id, pickup, pickup_label, dropoff, dropoff_label, departure_at,
              seats_offered, trip_fare_rwf, women_only, status)
  on public.rides to authenticated;
create policy rides_read on public.rides for select to authenticated
  using (driver_id = auth.uid() or public.is_admin()
         or (status = 'scheduled' and public.is_active_user()));
create policy rides_insert on public.rides for insert to authenticated
  with check (driver_id = auth.uid() and public.is_approved_driver());
create policy rides_update on public.rides for update to authenticated
  using (driver_id = auth.uid())
  with check (driver_id = auth.uid() and status in ('scheduled', 'cancelled'));

-- Functions the app may call
grant execute on function public.suggest_trip_fare(extensions.geography, extensions.geography) to authenticated;
grant execute on function public.price_per_seat(integer, integer) to authenticated;
grant execute on function public.approve_driver(uuid, boolean, text) to authenticated;
grant execute on function public.set_user_suspended(uuid, boolean) to authenticated;
grant execute on function public.is_admin() to authenticated;
