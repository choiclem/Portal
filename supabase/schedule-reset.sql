-- Run once in Supabase (SQL Editor → New query → paste → Run), after
-- scheduler.sql. Safe to run again. (Also at the end of scheduler.sql for a new setup.)
--
-- The admin clears a PM's schedule from the SSSP Admin page, without ever
-- seeing it: everything, or only the calendar days before a date (and their
-- comments; projects, technicians and the Urgent/New lists stay). The schedule
-- as it was is kept as that day's copy in the PM's History, so the PM can go
-- back to it.

-- A schedule without its calendar days (and comments) before p_cutoff (YYYY-MM-DD).
-- Touches no table.
create or replace function public.schedule_drop_before(p_data jsonb, p_cutoff text) returns jsonb
language sql immutable set search_path = '' as $$
  select jsonb_set(jsonb_set(p_data,
    '{cells}', coalesce((select jsonb_object_agg(e.key, e.value)
                         from jsonb_each(coalesce(p_data->'cells', '{}'::jsonb)) e
                         where e.key >= p_cutoff), '{}'::jsonb)),
    '{comments}', coalesce((select jsonb_object_agg(e.key, e.value)
                            from jsonb_each(coalesce(p_data->'comments', '{}'::jsonb)) e
                            where split_part(e.key, '|', 1) >= p_cutoff), '{}'::jsonb));
$$;

-- check it on a small sample: stops here with an error if it is wrong
do $$
declare r jsonb := public.schedule_drop_before(
  '{"jobs":[{"id":"j1"}],"cells":{"2026-11-30":{"a":1},"2026-12-01":{"b":2}},"comments":{"2026-11-30|all|j1":"old","2026-12-01|day|j1":"new"},"backlog":{"urgent":["j1"]}}'::jsonb,
  '2026-12-01');
begin
  if r <> '{"jobs":[{"id":"j1"}],"cells":{"2026-12-01":{"b":2}},"comments":{"2026-12-01|day|j1":"new"},"backlog":{"urgent":["j1"]}}'::jsonb then
    raise exception 'schedule_drop_before check failed: %', r;
  end if;
end $$;

-- p_before null: empty the whole schedule. A date: remove the calendar days
-- before it. Returns how many calendar days were removed, or -1 when the PM
-- has no saved schedule yet.
drop function if exists public.admin_reset_schedule(uuid);
create or replace function public.admin_reset_schedule(p_user uuid, p_before date default null) returns integer
language plpgsql security definer set search_path = '' as $$
declare
  old jsonb;
  cutoff text := to_char(p_before, 'YYYY-MM-DD');
  removed integer;
begin
  if not public.is_admin() then raise exception 'Admins only.'; end if;
  select data into old from public.schedules where user_id = p_user for update;
  if old is null then return -1; end if;   -- nothing saved yet
  select count(*) into removed
    from jsonb_object_keys(coalesce(old->'cells', '{}'::jsonb)) k
    where p_before is null or k < cutoff;
  if p_before is not null and removed = 0 then return 0; end if;   -- nothing that old
  insert into public.schedule_history (user_id, day, data, saved_at)
    values (p_user, (now() at time zone 'Pacific/Auckland')::date, old, now())
    on conflict (user_id, day) do update set data = excluded.data, saved_at = excluded.saved_at;
  update public.schedules
    set data = case when p_before is null
                 then '{"jobs":[],"people":[],"cells":{},"nextColor":0,"drafts":{"job":"","person":""},"backlog":{"urgent":[],"new":[]},"comments":{}}'::jsonb
                 else public.schedule_drop_before(old, cutoff) end,
        version = version + 1,
        updated_at = now()
    where user_id = p_user;
  return removed;
end;
$$;
revoke execute on function public.admin_reset_schedule, public.schedule_drop_before from public, anon;
grant execute on function public.admin_reset_schedule, public.schedule_drop_before to authenticated;
