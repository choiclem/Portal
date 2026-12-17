-- Run once in Supabase (SQL Editor → New query → paste → Run), after the SSSP
-- schema (SSSP-online: supabase/schema.sql and supabase/pm-link.sql).
--
-- The scheduler (Portal): every PM has their own schedule, and nobody else can
-- see it, the admin included. A PM account is a login the admin linked to a PM
-- on the SSSP Admin page (profiles.manager_id).

-- the logged-in user is a PM account
create or replace function public.is_pm() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.profiles where id = auth.uid() and manager_id is not null);
$$;
revoke execute on function public.is_pm from public, anon;
grant execute on function public.is_pm to authenticated;

-- One row per PM: the whole schedule (projects, technicians, calendar, notes).
-- version goes up by one on every save: a save from a computer or tab that
-- has an older copy is refused instead of overwriting newer work.
create table if not exists public.schedules (
  user_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  data jsonb not null,
  version integer not null default 1,
  updated_at timestamptz not null default now()
);
alter table public.schedules enable row level security;
drop policy if exists "own schedule: read" on public.schedules;
create policy "own schedule: read" on public.schedules for select to authenticated
  using (user_id = auth.uid());
drop policy if exists "own schedule: add" on public.schedules;
create policy "own schedule: add" on public.schedules for insert to authenticated
  with check (user_id = auth.uid() and public.is_pm());
drop policy if exists "own schedule: change" on public.schedules;
create policy "own schedule: change" on public.schedules for update to authenticated
  using (user_id = auth.uid() and public.is_pm()) with check (user_id = auth.uid() and public.is_pm());

-- The schedule as it was at the start of each day, kept for 30 days, so a big
-- mistake ("Reset everything", a wrong delete) can be undone.
create table if not exists public.schedule_history (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  day date not null,
  data jsonb not null,
  saved_at timestamptz not null default now(),
  primary key (user_id, day)
);
alter table public.schedule_history enable row level security;
drop policy if exists "own history: read" on public.schedule_history;
create policy "own history: read" on public.schedule_history for select to authenticated
  using (user_id = auth.uid());
drop policy if exists "own history: add" on public.schedule_history;
create policy "own history: add" on public.schedule_history for insert to authenticated
  with check (user_id = auth.uid() and public.is_pm());
drop policy if exists "own history: remove old" on public.schedule_history;
create policy "own history: remove old" on public.schedule_history for delete to authenticated
  using (user_id = auth.uid());

-- Logged-in users only (the row rules above still apply); visitors get nothing.
grant select, insert, update on public.schedules to authenticated;
grant select, insert, delete on public.schedule_history to authenticated;
revoke all on public.schedules, public.schedule_history from anon;

-- The scheduler's public holidays, kept with the other settings: the admin
-- changes them on the SSSP Admin page (Scheduler settings), along with the
-- Business Central job page. Filled in here only while they are not set yet.
update public.settings
set data = jsonb_set(data, '{scheduler}',
  coalesce(data->'scheduler', '{}'::jsonb) || jsonb_build_object('holidays', '[{"date":"2026-01-01","name":"New Year''s Day"},
  {"date":"2026-01-02","name":"Day after New Year"},
  {"date":"2026-01-26","name":"Auckland Anniv.","note":"Auckland Anniversary Day"},
  {"date":"2026-02-06","name":"Waitangi Day"},
  {"date":"2026-04-03","name":"Good Friday"},
  {"date":"2026-04-06","name":"Easter Monday"},
  {"date":"2026-04-27","name":"Anzac Day","note":"observed — Anzac Day falls on Sat 25 Apr"},
  {"date":"2026-06-01","name":"King''s Birthday"},
  {"date":"2026-07-10","name":"Matariki"},
  {"date":"2026-10-26","name":"Labour Day"},
  {"date":"2026-12-25","name":"Christmas Day"},
  {"date":"2026-12-28","name":"Boxing Day","note":"observed — Boxing Day falls on Sat 26 Dec"},
  {"date":"2027-01-01","name":"New Year''s Day"},
  {"date":"2027-01-04","name":"Day after New Year","note":"observed — falls on Sat 2 Jan"},
  {"date":"2027-02-01","name":"Auckland Anniv.","note":"Auckland Anniversary Day"},
  {"date":"2027-02-08","name":"Waitangi Day","note":"observed — Waitangi Day falls on Sat 6 Feb"},
  {"date":"2027-03-26","name":"Good Friday"},
  {"date":"2027-03-29","name":"Easter Monday"},
  {"date":"2027-04-26","name":"Anzac Day","note":"observed — Anzac Day falls on Sun 25 Apr"},
  {"date":"2027-06-07","name":"King''s Birthday"},
  {"date":"2027-06-25","name":"Matariki"},
  {"date":"2027-10-25","name":"Labour Day"},
  {"date":"2027-12-27","name":"Christmas Day","note":"observed — Christmas Day falls on Sat 25 Dec"},
  {"date":"2027-12-28","name":"Boxing Day","note":"observed — Boxing Day falls on Sun 26 Dec"}]'::jsonb))
where id = 1 and data->'scheduler'->'holidays' is null;

-- =========================================================================
-- Reset a PM's schedule (SSSP Admin page). Same as supabase/schedule-reset.sql
-- =========================================================================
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
