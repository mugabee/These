-- Twese — "Become a driver" (Prompt 6)
--
-- 1. submit_driver_application(): saves the driver application AND the car in
--    one step, and always sends it (back) to review.
-- 2. Changing or adding a car sends the driver back to review, like changing
--    documents already does. Approved drivers can't post rides until an admin
--    approves again.
-- 3. A rejection reason is cleared when the application goes back to review.
-- 4. Document paths must point inside the driver's own storage folder.

-- ---------------------------------------------------------------------------
-- Helper: does this storage path sit in this user's own folder?
-- ---------------------------------------------------------------------------
create function public.is_own_document_path(owner uuid, path text)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select path is null or path like owner::text || '/%';
$$;

-- Plates are stored in capitals without spaces: "rab 123 c" -> "RAB123C".
create function public.normalize_plate(plate text)
returns text
language sql
immutable
set search_path = ''
as $$
  select upper(regexp_replace(plate, '[^A-Za-z0-9]', '', 'g'));
$$;

-- ---------------------------------------------------------------------------
-- Drivers: changing documents sends the application back to review
-- (replaces the Phase 1 version: now also clears the old rejection reason
-- and checks the document paths).
-- ---------------------------------------------------------------------------
create or replace function public.driver_docs_changed()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if not public.is_admin() then
    if not public.is_own_document_path(new.user_id, new.id_document_path)
       or not public.is_own_document_path(new.user_id, new.licence_doc_path) then
      raise exception 'Documents must be in your own folder' using errcode = 'check_violation';
    end if;
    if (new.licence_number, new.id_document_path, new.licence_doc_path)
       is distinct from (old.licence_number, old.id_document_path, old.licence_doc_path) then
      new.status := 'pending';
      new.rejection_reason := null;
      new.reviewed_at := null;
      new.reviewed_by := null;
    end if;
  end if;
  return new;
end;
$$;

-- The Phase 1 trigger only ran on update; check paths on insert too.
create function public.driver_docs_on_insert()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if not public.is_admin()
     and (not public.is_own_document_path(new.user_id, new.id_document_path)
          or not public.is_own_document_path(new.user_id, new.licence_doc_path)) then
    raise exception 'Documents must be in your own folder' using errcode = 'check_violation';
  end if;
  return new;
end;
$$;
create trigger drivers_docs_on_insert
  before insert on public.drivers
  for each row execute function public.driver_docs_on_insert();

-- ---------------------------------------------------------------------------
-- Vehicles: adding a car, or changing what riders rely on, needs a new review.
-- security definer: drivers may not change their own status directly, so this
-- trigger does it for them.
-- ---------------------------------------------------------------------------
create function public.vehicle_changed()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  new.plate := public.normalize_plate(new.plate);

  if public.is_admin() then
    return new;
  end if;

  if not public.is_own_document_path(new.driver_id, new.registration_doc_path)
     or not public.is_own_document_path(new.driver_id, new.photo_path) then
    raise exception 'Documents must be in your own folder' using errcode = 'check_violation';
  end if;

  if tg_op = 'INSERT'
     or (new.plate, new.make_model, new.colour, new.passenger_seats, new.registration_doc_path)
        is distinct from
        (old.plate, old.make_model, old.colour, old.passenger_seats, old.registration_doc_path) then
    update public.drivers
       set status = 'pending', rejection_reason = null, reviewed_at = null, reviewed_by = null
     where user_id = new.driver_id;
  end if;
  return new;
end;
$$;
create trigger vehicles_changed
  before insert or update on public.vehicles
  for each row execute function public.vehicle_changed();
revoke execute on function public.vehicle_changed() from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- submit_driver_application(): the app calls this when the user taps "Send".
-- Saves the driver row and their car together (all or nothing), and always
-- puts the application in review: photos keep the same file name when they
-- are replaced, so the database can't tell on its own that they changed.
-- ---------------------------------------------------------------------------
create function public.submit_driver_application(
  licence_number        text,
  id_document_path      text,
  licence_doc_path      text,
  plate                 text,
  make_model            text,
  colour                text,
  passenger_seats       integer,
  registration_doc_path text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := auth.uid();
  car_id uuid;
begin
  if me is null or not public.is_active_user() then
    raise exception 'You must be signed in and not suspended' using errcode = 'insufficient_privilege';
  end if;
  -- Every document is required, and must be the user's own.
  if id_document_path is null or licence_doc_path is null or registration_doc_path is null then
    raise exception 'All three document photos are required' using errcode = 'not_null_violation';
  end if;
  if not public.is_own_document_path(me, id_document_path)
     or not public.is_own_document_path(me, licence_doc_path)
     or not public.is_own_document_path(me, registration_doc_path) then
    raise exception 'Documents must be in your own folder' using errcode = 'check_violation';
  end if;

  insert into public.drivers as d (user_id, licence_number, id_document_path, licence_doc_path)
  values (me, trim(licence_number), id_document_path, licence_doc_path)
  on conflict (user_id) do update
     set licence_number   = excluded.licence_number,
         id_document_path = excluded.id_document_path,
         licence_doc_path = excluded.licence_doc_path,
         status           = 'pending',
         rejection_reason = null,
         reviewed_at      = null,
         reviewed_by      = null,
         submitted_at     = now();

  -- One car per driver for now: update it if there is one, otherwise add it.
  select id into car_id from public.vehicles
   where driver_id = me and is_active
   order by created_at desc
   limit 1;

  if car_id is null then
    insert into public.vehicles (driver_id, plate, make_model, colour, passenger_seats, registration_doc_path)
    values (me, plate, trim(make_model), trim(colour), passenger_seats, registration_doc_path);
  else
    update public.vehicles v
       set plate = submit_driver_application.plate,
           make_model = trim(submit_driver_application.make_model),
           colour = trim(submit_driver_application.colour),
           passenger_seats = submit_driver_application.passenger_seats,
           registration_doc_path = submit_driver_application.registration_doc_path
     where v.id = car_id;
  end if;
end;
$$;
revoke execute on function public.submit_driver_application(text, text, text, text, text, text, integer, text)
  from public, anon;
grant execute on function public.submit_driver_application(text, text, text, text, text, text, integer, text)
  to authenticated;
