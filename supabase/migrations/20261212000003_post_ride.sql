-- Posting a ride (Prompt 8):
--   1. settings.min_notice_minutes: a ride must leave at least this long after it is posted
--      (default 30), so riders have time to join before the price locks.
--   2. trip_fare_limits(): the allowed fare range, in one place, used by both the check
--      below and the quote the app shows.
--   3. fare_quote(): everything the "Post a ride" screen shows about money, calculated here.

-- 1. Minimum notice -------------------------------------------------------------------
alter table public.settings
  add column min_notice_minutes integer not null default 30 check (min_notice_minutes >= 0);
grant update (min_notice_minutes) on public.settings to authenticated;  -- the RLS policy keeps it admin-only

-- Same as in 20261210000001_phase1_core.sql, plus the minimum notice. Rides created from a
-- repeating series (series_id set) are made days ahead by generate_series_rides(), so the
-- notice applies to rides posted one by one, and to any later change of departure time.
create or replace function public.check_ride_departure()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  notice integer;
begin
  if new.departure_at <= now() and (tg_op = 'INSERT' or new.departure_at is distinct from old.departure_at) then
    raise exception 'Departure time must be in the future' using errcode = 'check_violation';
  end if;
  if (tg_op = 'INSERT' and new.series_id is null)
     or (tg_op = 'UPDATE' and new.departure_at is distinct from old.departure_at) then
    select min_notice_minutes into notice from public.settings;
    if new.departure_at < now() + make_interval(mins => notice) then
      raise exception 'Departure must be at least % minutes from now', notice
        using errcode = 'check_violation';
    end if;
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

-- 2. Allowed fare range -----------------------------------------------------------------
-- Lowest and highest trip fare a driver may set, around the suggested fare.
create function public.trip_fare_limits(suggested integer, out min_fare integer, out max_fare integer)
language sql
stable
set search_path = ''
as $$
  select ceil(suggested * s.driver_fare_min_pct / 100.0)::integer,
         floor(suggested * s.driver_fare_max_pct / 100.0)::integer
  from public.settings s;
$$;

-- Same check as before, now using trip_fare_limits() so the quote and the check can't disagree.
create or replace function public.check_trip_fare()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  lim record;
begin
  select * into lim from public.trip_fare_limits(public.suggest_trip_fare(new.pickup, new.dropoff));
  if new.trip_fare_rwf < lim.min_fare or new.trip_fare_rwf > lim.max_fare then
    raise exception 'Trip fare % RWF is outside the allowed range (% to % RWF)',
      new.trip_fare_rwf, lim.min_fare, lim.max_fare
      using errcode = 'check_violation';
  end if;
  return new;
end;
$$;

-- 3. The quote ------------------------------------------------------------------------
-- For a pickup and destination (longitude/latitude) and, optionally, the fare the driver
-- picked, returns:
--   {"distance_m": 5400, "suggested": 3810, "min": 3048, "max": 4572,
--    "fare": 3810, "per_seat": [3850, 1950, 1300, 1000]}   -- 1, 2, 3, 4 riders
-- "fare" is the driver's fare kept inside the allowed range (the suggested fare if none given).
create function public.fare_quote(
  pickup_lng double precision, pickup_lat double precision,
  dropoff_lng double precision, dropoff_lat double precision,
  trip_fare integer default null
)
returns jsonb
language sql
stable
set search_path = ''
as $$
  with pts as (
    select extensions.st_setsrid(extensions.st_makepoint(pickup_lng, pickup_lat), 4326)::extensions.geography as a,
           extensions.st_setsrid(extensions.st_makepoint(dropoff_lng, dropoff_lat), 4326)::extensions.geography as b
  ), q as (
    select extensions.st_distance(a, b) as distance, public.suggest_trip_fare(a, b) as suggested from pts
  ), r as (
    select q.*, lim.min_fare, lim.max_fare,
           least(greatest(coalesce(trip_fare, q.suggested), lim.min_fare), lim.max_fare) as fare
    from q, public.trip_fare_limits(q.suggested) lim
  )
  select jsonb_build_object(
    'distance_m', round(distance)::integer,
    'suggested', suggested,
    'min', min_fare,
    'max', max_fare,
    'fare', fare,
    'per_seat', jsonb_build_array(public.price_per_seat(fare, 1), public.price_per_seat(fare, 2),
                                  public.price_per_seat(fare, 3), public.price_per_seat(fare, 4)))
  from r;
$$;

revoke execute on function public.trip_fare_limits(integer) from public, anon;
revoke execute on function public.fare_quote(double precision, double precision, double precision, double precision, integer)
  from public, anon;
grant execute on function public.trip_fare_limits(integer) to authenticated;
grant execute on function public.fare_quote(double precision, double precision, double precision, double precision, integer)
  to authenticated;
