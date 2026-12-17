-- Run once in Supabase (SQL Editor → New query → paste → Run), after
-- scheduler.sql. (Already included at the end of scheduler.sql for a new setup.)
--
-- The admin empties a PM's schedule from the SSSP Admin page. The admin never
-- sees what is in it. The schedule as it was is kept as that day's copy in the
-- PM's History, so the PM can go back to it.
create or replace function public.admin_reset_schedule(p_user uuid) returns boolean
language plpgsql security definer set search_path = '' as $$
declare
  old jsonb;
begin
  if not public.is_admin() then raise exception 'Admins only.'; end if;
  select data into old from public.schedules where user_id = p_user for update;
  if old is null then return false; end if;   -- nothing saved yet
  insert into public.schedule_history (user_id, day, data, saved_at)
    values (p_user, (now() at time zone 'Pacific/Auckland')::date, old, now())
    on conflict (user_id, day) do update set data = excluded.data, saved_at = excluded.saved_at;
  update public.schedules
    set data = '{"jobs":[],"people":[],"cells":{},"nextColor":0,"drafts":{"job":"","person":""},"backlog":{"urgent":[],"new":[]},"comments":{}}'::jsonb,
        version = version + 1,
        updated_at = now()
    where user_id = p_user;
  return true;
end;
$$;
revoke execute on function public.admin_reset_schedule from public, anon;
grant execute on function public.admin_reset_schedule to authenticated;
