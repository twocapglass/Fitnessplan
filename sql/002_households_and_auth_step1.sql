-- 002_households_and_auth.sql -- STEP 1 only
-- Fix applied: guarded the plan_entries ALTER because that table does not
-- currently exist in the live database (only plan_ticks does). The guard
-- makes this a no-op for plan_entries until/if that table is created; add
-- household_id to it manually at that point.

create table if not exists households (
  id          uuid primary key default gen_random_uuid(),
  name        text,
  invite_code text unique not null default substr(md5(random()::text), 1, 8),
  created_at  timestamptz not null default now()
);

create table if not exists household_members (
  household_id uuid not null references households(id) on delete cascade,
  user_id      uuid not null references auth.users(id) on delete cascade,
  person_key   text not null,
  joined_at    timestamptz not null default now(),
  primary key (household_id, user_id)
);

alter table households enable row level security;
alter table household_members enable row level security;

create policy "members can read own household" on households for select
  using (id in (select household_id from household_members where user_id = auth.uid()));

create policy "members can read own membership rows" on household_members for select
  using (user_id = auth.uid() or household_id in (select household_id from household_members where user_id = auth.uid()));

create or replace function create_household(p_name text, p_person_key text)
returns households
language plpgsql
security definer
as $$
declare
  h households;
begin
  insert into households (name) values (p_name) returning * into h;
  insert into household_members (household_id, user_id, person_key)
    values (h.id, auth.uid(), p_person_key);
  return h;
end;
$$;

create or replace function join_household(p_invite_code text, p_person_key text)
returns households
language plpgsql
security definer
as $$
declare
  h households;
begin
  select * into h from households where invite_code = p_invite_code;
  if h.id is null then
    raise exception 'No household found for that invite code';
  end if;
  insert into household_members (household_id, user_id, person_key)
    values (h.id, auth.uid(), p_person_key)
    on conflict (household_id, user_id) do nothing;
  return h;
end;
$$;

grant execute on function create_household(text, text) to authenticated;
grant execute on function join_household(text, text) to authenticated;

-- plan_ticks exists in the live DB today -- safe to alter directly.
alter table plan_ticks add column if not exists household_id uuid references households(id);

-- plan_entries does NOT currently exist in the live DB. Guard this so the
-- migration doesn't fail; becomes a real ALTER automatically once/if the
-- table is created (re-run this block, or run the ALTER manually then).
do $$
begin
  if exists (select 1 from information_schema.tables where table_schema = 'public' and table_name = 'plan_entries') then
    alter table plan_entries add column if not exists household_id uuid references households(id);
  end if;
end $$;

-- plan_blocks was just created by 001_plan_blocks.sql -- safe to alter directly.
alter table plan_blocks add column if not exists household_id uuid references households(id);
