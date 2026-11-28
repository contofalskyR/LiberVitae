-- Vitapedia database setup. Paste all of this into Supabase → SQL Editor → New query → Run.

create table if not exists public.entries (
  user_id    uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  slug       text not null unique check (slug ~ '^[a-z0-9-]{1,80}$'),
  name       text not null check (char_length(name) between 1 and 120),
  data       jsonb not null default '{}'::jsonb check (pg_column_size(data) < 200000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);

alter table public.entries enable row level security;
alter table public.admins  enable row level security;

-- Anyone, signed in or not, can read articles.
drop policy if exists "Articles are public" on public.entries;
create policy "Articles are public" on public.entries for select using (true);

-- Each signed-in person can create, edit and delete only their own article.
drop policy if exists "Write own article" on public.entries;
create policy "Write own article" on public.entries for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Edit own article" on public.entries;
create policy "Edit own article" on public.entries for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- People can delete their own article; admins can remove any article.
drop policy if exists "Delete own or moderate" on public.entries;
create policy "Delete own or moderate" on public.entries for delete to authenticated
  using (auth.uid() = user_id or exists (select 1 from public.admins a where a.user_id = auth.uid()));

-- Signed-in people can only check whether they themselves are an admin.
drop policy if exists "See own admin row" on public.admins;
create policy "See own admin row" on public.admins for select to authenticated using (user_id = auth.uid());

-- Keep created_at honest and updated_at current, whatever the browser sends.
create or replace function public.vitapedia_stamp() returns trigger language plpgsql as $$
begin
  if tg_op = 'UPDATE' then new.created_at := old.created_at; else new.created_at := now(); end if;
  new.updated_at := now();
  return new;
end $$;
drop trigger if exists vitapedia_stamp on public.entries;
create trigger vitapedia_stamp before insert or update on public.entries
  for each row execute function public.vitapedia_stamp();

-- To make yourself a moderator, first create your account on the site, then run
-- (with your own email):
--   insert into public.admins (user_id) select id from auth.users where email = 'you@example.com';
