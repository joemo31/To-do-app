-- Life OS production database design for Supabase/Postgres.
-- Every user-owned table must have Row Level Security enabled before launch.

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  locale text not null default 'ar',
  timezone text not null default 'Africa/Cairo',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.sections (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title_en text not null,
  title_ar text not null,
  icon text not null,
  color_hex integer not null,
  order_index integer not null default 0,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create type public.task_kind as enum ('check', 'plan', 'habit', 'project_task');
create type public.task_priority as enum ('low', 'medium', 'high');
create type public.repeat_cadence as enum ('none', 'daily', 'weekly', 'monthly', 'custom');

create table public.tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  section_id uuid not null references public.sections(id) on delete cascade,
  project_id uuid,
  branch_id uuid,
  title text not null,
  title_en text,
  notes text not null default '',
  kind public.task_kind not null default 'check',
  priority public.task_priority not null default 'medium',
  repeat_cadence public.repeat_cadence not null default 'none',
  repeat_rule jsonb not null default '{}'::jsonb,
  estimated_minutes integer not null default 15,
  due_at timestamptz,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.task_steps (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  task_id uuid not null references public.tasks(id) on delete cascade,
  title text not null,
  order_index integer not null default 0,
  completed_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.task_completions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  task_id uuid not null references public.tasks(id) on delete cascade,
  completed_on date not null,
  created_at timestamptz not null default now(),
  unique (user_id, task_id, completed_on)
);

create table public.reminders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  task_id uuid references public.tasks(id) on delete cascade,
  label text not null,
  local_time time not null,
  cadence public.repeat_cadence not null default 'none',
  smart boolean not null default false,
  enabled boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  section_id uuid not null references public.sections(id) on delete cascade,
  title text not null,
  description text not null default '',
  due_at timestamptz,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.tasks
  add constraint tasks_project_fk
  foreign key (project_id) references public.projects(id) on delete set null;

create table public.project_branches (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid not null references public.projects(id) on delete cascade,
  title text not null,
  order_index integer not null default 0,
  created_at timestamptz not null default now()
);

alter table public.tasks
  add constraint tasks_branch_fk
  foreign key (branch_id) references public.project_branches(id) on delete set null;

create type public.resource_type as enum ('article', 'video', 'course', 'book', 'tool');

create table public.resources (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  task_id uuid references public.tasks(id) on delete cascade,
  ai_plan_id uuid,
  title text not null,
  url text not null,
  type public.resource_type not null default 'article',
  description text not null default '',
  created_at timestamptz not null default now()
);

create table public.attachments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  task_id uuid references public.tasks(id) on delete cascade,
  storage_path text not null,
  file_name text not null,
  mime_type text not null,
  size_bytes bigint not null default 0,
  created_at timestamptz not null default now()
);

create table public.ai_plans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  source_task_id uuid references public.tasks(id) on delete set null,
  title text not null,
  summary text not null,
  roadmap jsonb not null default '[]'::jsonb,
  schedule jsonb not null default '[]'::jsonb,
  recommended_habits jsonb not null default '[]'::jsonb,
  estimated_minutes integer not null default 30,
  provider text,
  model text,
  created_at timestamptz not null default now()
);

alter table public.resources
  add constraint resources_ai_plan_fk
  foreign key (ai_plan_id) references public.ai_plans(id) on delete cascade;

create table public.sync_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  entity_table text not null,
  entity_id uuid not null,
  operation text not null check (operation in ('insert', 'update', 'delete')),
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index sections_user_order_idx on public.sections(user_id, order_index);
create index tasks_user_due_idx on public.tasks(user_id, due_at);
create index tasks_user_section_idx on public.tasks(user_id, section_id);
create index task_completions_task_day_idx on public.task_completions(task_id, completed_on);
create index project_branches_project_order_idx on public.project_branches(project_id, order_index);
create index resources_task_idx on public.resources(task_id);
create index ai_plans_user_created_idx on public.ai_plans(user_id, created_at desc);

alter table public.profiles enable row level security;
alter table public.sections enable row level security;
alter table public.tasks enable row level security;
alter table public.task_steps enable row level security;
alter table public.task_completions enable row level security;
alter table public.reminders enable row level security;
alter table public.projects enable row level security;
alter table public.project_branches enable row level security;
alter table public.resources enable row level security;
alter table public.attachments enable row level security;
alter table public.ai_plans enable row level security;
alter table public.sync_events enable row level security;

-- Example RLS policy pattern:
-- create policy "Users can manage own tasks"
-- on public.tasks for all
-- using (auth.uid() = user_id)
-- with check (auth.uid() = user_id);
