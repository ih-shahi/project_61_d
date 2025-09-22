create table if not exists public.batches (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  owner_id uuid not null default auth.uid(),
  created_at timestamp with time zone default now()
);

create table if not exists public.sections (
  id uuid primary key default gen_random_uuid(),
  batch_id uuid not null references public.batches(id) on delete cascade,
  name text not null,
  owner_id uuid not null default auth.uid(),
  created_at timestamp with time zone default now()
);

create table if not exists public.students (
  id uuid primary key default gen_random_uuid(),
  section_id uuid not null references public.sections(id) on delete cascade,
  name text not null,
  student_code text not null,
  notes text,
  stars int,
  owner_id uuid not null default auth.uid(),
  created_at timestamp with time zone default now()
);

create table if not exists public.attendance_sessions (
  id uuid primary key default gen_random_uuid(),
  batch_id uuid not null references public.batches(id) on delete cascade,
  section_id uuid not null references public.sections(id) on delete cascade,
  owner_id uuid not null default auth.uid(),
  created_at timestamp with time zone default now()
);

create table if not exists public.attendance_entries (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.attendance_sessions(id) on delete cascade,
  student_id uuid not null references public.students(id) on delete cascade,
  status char(1),
  owner_id uuid not null default auth.uid(),
  created_at timestamp with time zone default now()
);

create table if not exists public.marks (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.students(id) on delete cascade,
  title text not null,
  score numeric not null,
  notes text,
  stars int,
  owner_id uuid not null default auth.uid(),
  created_at timestamp with time zone default now()
);

alter table public.batches enable row level security;
alter table public.sections enable row level security;
alter table public.students enable row level security;
alter table public.attendance_sessions enable row level security;
alter table public.attendance_entries enable row level security;
alter table public.marks enable row level security;

-- Drop existing policies if they exist (to avoid conflicts)
drop policy if exists "batches_owner_all" on public.batches;
drop policy if exists "sections_owner_all" on public.sections;
drop policy if exists "students_owner_all" on public.students;
drop policy if exists "att_sess_owner_all" on public.attendance_sessions;
drop policy if exists "att_entries_owner_all" on public.attendance_entries;
drop policy if exists "marks_owner_all" on public.marks;

-- Create RLS policies
create policy "batches_owner_all" on public.batches for all
  using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "sections_owner_all" on public.sections for all
  using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "students_owner_all" on public.students for all
  using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "att_sess_owner_all" on public.attendance_sessions for all
  using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "att_entries_owner_all" on public.attendance_entries for all
  using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "marks_owner_all" on public.marks for all
  using (owner_id = auth.uid()) with check (owner_id = auth.uid());
