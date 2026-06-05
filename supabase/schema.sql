create extension if not exists pgcrypto;

create table if not exists public.golf_courses (
  id text primary key,
  name text not null,
  location text not null default '',
  hole_count integer not null default 18 check (hole_count > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.course_sections (
  id uuid primary key default gen_random_uuid(),
  course_id text not null references public.golf_courses(id) on delete cascade,
  name text not null,
  display_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (course_id, name),
  unique (course_id, display_order)
);

create table if not exists public.holes (
  id uuid primary key default gen_random_uuid(),
  section_id uuid not null references public.course_sections(id) on delete cascade,
  hole_number integer not null check (hole_number > 0),
  par integer not null check (par between 3 and 6),
  distance_meters integer not null check (distance_meters > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (section_id, hole_number)
);

create table if not exists public.tee_positions (
  id uuid primary key default gen_random_uuid(),
  hole_id uuid not null references public.holes(id) on delete cascade,
  label text not null,
  latitude double precision not null,
  longitude double precision not null,
  display_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (hole_id, label)
);

create table if not exists public.green_targets (
  id uuid primary key default gen_random_uuid(),
  hole_id uuid not null references public.holes(id) on delete cascade,
  target_type text not null check (target_type in ('front', 'center', 'back')),
  latitude double precision not null,
  longitude double precision not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (hole_id, target_type)
);

create index if not exists idx_course_sections_course_id
  on public.course_sections(course_id, display_order);

create index if not exists idx_holes_section_id
  on public.holes(section_id, hole_number);

create index if not exists idx_tee_positions_hole_id
  on public.tee_positions(hole_id, display_order);

create index if not exists idx_green_targets_hole_id
  on public.green_targets(hole_id, target_type);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists set_golf_courses_updated_at on public.golf_courses;
create trigger set_golf_courses_updated_at
before update on public.golf_courses
for each row execute function public.set_updated_at();

drop trigger if exists set_course_sections_updated_at on public.course_sections;
create trigger set_course_sections_updated_at
before update on public.course_sections
for each row execute function public.set_updated_at();

drop trigger if exists set_holes_updated_at on public.holes;
create trigger set_holes_updated_at
before update on public.holes
for each row execute function public.set_updated_at();

drop trigger if exists set_tee_positions_updated_at on public.tee_positions;
create trigger set_tee_positions_updated_at
before update on public.tee_positions
for each row execute function public.set_updated_at();

drop trigger if exists set_green_targets_updated_at on public.green_targets;
create trigger set_green_targets_updated_at
before update on public.green_targets
for each row execute function public.set_updated_at();

alter table public.golf_courses enable row level security;
alter table public.course_sections enable row level security;
alter table public.holes enable row level security;
alter table public.tee_positions enable row level security;
alter table public.green_targets enable row level security;

do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'golf_courses' and policyname = 'Allow authenticated read golf_courses'
  ) then
    create policy "Allow authenticated read golf_courses"
      on public.golf_courses for select
      to authenticated
      using (true);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'course_sections' and policyname = 'Allow authenticated read course_sections'
  ) then
    create policy "Allow authenticated read course_sections"
      on public.course_sections for select
      to authenticated
      using (true);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'holes' and policyname = 'Allow authenticated read holes'
  ) then
    create policy "Allow authenticated read holes"
      on public.holes for select
      to authenticated
      using (true);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'tee_positions' and policyname = 'Allow authenticated read tee_positions'
  ) then
    create policy "Allow authenticated read tee_positions"
      on public.tee_positions for select
      to authenticated
      using (true);
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'green_targets' and policyname = 'Allow authenticated read green_targets'
  ) then
    create policy "Allow authenticated read green_targets"
      on public.green_targets for select
      to authenticated
      using (true);
  end if;
end $$;
