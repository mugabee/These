-- Admins may not review their own driver application: another admin must do it.
-- Same function as in 20261210000001_phase1_core.sql, with one extra check.
-- "create or replace" keeps the existing grants (authenticated only).

create or replace function public.approve_driver(driver uuid, approve boolean, reason text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.is_admin() then
    raise exception 'Only admins can review drivers' using errcode = 'insufficient_privilege';
  end if;
  if driver = auth.uid() then
    raise exception 'Admins cannot review their own driver application' using errcode = 'insufficient_privilege';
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

-- Admin actions are for signed-in users only. Postgres lets everyone call new
-- functions by default (PUBLIC), so close that for anon; is_admin() inside
-- already refused them, this just shuts the door earlier.
revoke execute on function public.approve_driver(uuid, boolean, text) from public, anon;
revoke execute on function public.set_user_suspended(uuid, boolean) from public, anon;
grant execute on function public.approve_driver(uuid, boolean, text) to authenticated;
grant execute on function public.set_user_suspended(uuid, boolean) to authenticated;
