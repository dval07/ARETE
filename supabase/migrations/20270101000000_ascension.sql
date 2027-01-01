-- ARETE: ASCENSION schema (Development Loop 02).
--
-- Status: staged, not applied. This repository has no linked Supabase project
-- yet and the Flutter app does not call Supabase. The app stores the same data
-- locally first. Apply this migration when the Supabase project is linked
-- (Milestone 07 sync):
--
--   supabase link --project-ref <ref>
--   supabase db push
--
-- Current rank and current strength score are NOT stored. They are recalculated
-- from strength records and the app's AscensionConfig thresholds, so changing
-- thresholds never leaves stale statistics in the database. Estimated one-rep
-- max is a generated column, so it is not written by the client.

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

create table if not exists public.strength_assessments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  body_weight_kg numeric(5, 1) not null
    check (body_weight_kg between 30 and 300),
  experience text not null default '',
  completed_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint strength_assessments_one_per_user unique (user_id)
);

create table if not exists public.strength_assessment_lifts (
  id uuid primary key default gen_random_uuid(),
  assessment_id uuid not null
    references public.strength_assessments (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  exercise_id text not null,
  weight_kg numeric(6, 2) not null check (weight_kg between 1 and 500),
  reps smallint not null check (reps between 1 and 12),
  is_verified_pr boolean not null default false,
  estimated_one_rep_max_kg numeric(7, 2) generated always as (
    case
      when reps = 1 then weight_kg
      else round(weight_kg * (1 + reps / 30.0), 2)
    end
  ) stored,
  created_at timestamptz not null default now(),
  constraint strength_assessment_lifts_unique
    unique (assessment_id, exercise_id)
);

create table if not exists public.strength_records (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  client_id text,
  exercise_id text not null,
  weight_kg numeric(6, 2) not null check (weight_kg between 1 and 500),
  reps smallint not null check (reps between 1 and 12),
  is_verified_pr boolean not null default false,
  source text not null check (source in ('assessment', 'workout', 'manual')),
  workout_session_id text,
  achieved_at timestamptz not null,
  estimated_one_rep_max_kg numeric(7, 2) generated always as (
    case
      when reps = 1 then weight_kg
      else round(weight_kg * (1 + reps / 30.0), 2)
    end
  ) stored,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.rank_history (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  client_id text,
  rank text not null check (
    rank in (
      'mortal', 'acolyte', 'spartan', 'gladiator',
      'centurion', 'demigod', 'olympian', 'titan'
    )
  ),
  strength_score numeric(5, 2) not null
    check (strength_score between 0 and 100),
  reason text not null default 'promotion',
  achieved_at timestamptz not null,
  created_at timestamptz not null default now()
);

-- Idempotent sync keys for device-generated IDs (Milestone 07).
create unique index if not exists strength_records_user_client_idx
  on public.strength_records (user_id, client_id)
  where client_id is not null;

create unique index if not exists rank_history_user_client_idx
  on public.rank_history (user_id, client_id)
  where client_id is not null;

create index if not exists strength_records_user_exercise_idx
  on public.strength_records (user_id, exercise_id, achieved_at desc);

create index if not exists strength_records_user_achieved_idx
  on public.strength_records (user_id, achieved_at desc);

create index if not exists rank_history_user_achieved_idx
  on public.rank_history (user_id, achieved_at desc);

create index if not exists strength_assessment_lifts_assessment_idx
  on public.strength_assessment_lifts (assessment_id);

-- ---------------------------------------------------------------------------
-- updated_at trigger
-- ---------------------------------------------------------------------------

create or replace function public.arete_set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists strength_assessments_set_updated_at
  on public.strength_assessments;
create trigger strength_assessments_set_updated_at
  before update on public.strength_assessments
  for each row execute function public.arete_set_updated_at();

drop trigger if exists strength_records_set_updated_at
  on public.strength_records;
create trigger strength_records_set_updated_at
  before update on public.strength_records
  for each row execute function public.arete_set_updated_at();

-- ---------------------------------------------------------------------------
-- Row Level Security: each user sees and writes only their own rows.
-- ---------------------------------------------------------------------------

alter table public.strength_assessments enable row level security;
alter table public.strength_assessment_lifts enable row level security;
alter table public.strength_records enable row level security;
alter table public.rank_history enable row level security;

-- strength_assessments
create policy "Users select own strength assessments"
  on public.strength_assessments for select
  using (auth.uid() = user_id);

create policy "Users insert own strength assessments"
  on public.strength_assessments for insert
  with check (auth.uid() = user_id);

create policy "Users update own strength assessments"
  on public.strength_assessments for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Users delete own strength assessments"
  on public.strength_assessments for delete
  using (auth.uid() = user_id);

-- strength_assessment_lifts. The assessment must also belong to the user.
create policy "Users select own assessment lifts"
  on public.strength_assessment_lifts for select
  using (auth.uid() = user_id);

create policy "Users insert own assessment lifts"
  on public.strength_assessment_lifts for insert
  with check (
    auth.uid() = user_id
    and exists (
      select 1 from public.strength_assessments a
      where a.id = assessment_id and a.user_id = auth.uid()
    )
  );

create policy "Users update own assessment lifts"
  on public.strength_assessment_lifts for update
  using (auth.uid() = user_id)
  with check (
    auth.uid() = user_id
    and exists (
      select 1 from public.strength_assessments a
      where a.id = assessment_id and a.user_id = auth.uid()
    )
  );

create policy "Users delete own assessment lifts"
  on public.strength_assessment_lifts for delete
  using (auth.uid() = user_id);

-- strength_records
create policy "Users select own strength records"
  on public.strength_records for select
  using (auth.uid() = user_id);

create policy "Users insert own strength records"
  on public.strength_records for insert
  with check (auth.uid() = user_id);

create policy "Users update own strength records"
  on public.strength_records for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Users delete own strength records"
  on public.strength_records for delete
  using (auth.uid() = user_id);

-- rank_history
create policy "Users select own rank history"
  on public.rank_history for select
  using (auth.uid() = user_id);

create policy "Users insert own rank history"
  on public.rank_history for insert
  with check (auth.uid() = user_id);

create policy "Users update own rank history"
  on public.rank_history for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Users delete own rank history"
  on public.rank_history for delete
  using (auth.uid() = user_id);
