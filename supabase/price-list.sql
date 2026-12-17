-- Run once in Supabase (SQL Editor → New query → paste → Run), after
-- scheduler.sql. Safe to run again.
--
-- The price list of "PDF combine & PO" (the Tasman PO checker): one list that
-- every PM shares. PM accounts can read and change it; nobody else sees it.

create table if not exists public.price_list (
  id integer primary key default 1 check (id = 1),     -- there is only one list
  rows jsonb not null default '[]'::jsonb,             -- [{ code, item, price }]
  version integer not null default 1,                  -- +1 on every save
  updated_at timestamptz not null default now(),
  updated_by uuid default auth.uid() references auth.users (id) on delete set null
);
alter table public.price_list enable row level security;
revoke all on public.price_list from anon;
grant select, insert, update on public.price_list to authenticated;

drop policy if exists "price list: PMs read" on public.price_list;
create policy "price list: PMs read" on public.price_list for select to authenticated
  using (public.is_pm());
drop policy if exists "price list: PMs add" on public.price_list;
create policy "price list: PMs add" on public.price_list for insert to authenticated
  with check (public.is_pm());
drop policy if exists "price list: PMs change" on public.price_list;
create policy "price list: PMs change" on public.price_list for update to authenticated
  using (public.is_pm()) with check (public.is_pm());

-- who changed it last, and when, are set here rather than trusted from the browser
create or replace function public.price_list_stamp() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := now();
  new.updated_by := auth.uid();
  return new;
end;
$$;
drop trigger if exists price_list_stamp on public.price_list;
create trigger price_list_stamp before insert or update on public.price_list
  for each row execute function public.price_list_stamp();

insert into public.price_list (id) values (1) on conflict (id) do nothing;
