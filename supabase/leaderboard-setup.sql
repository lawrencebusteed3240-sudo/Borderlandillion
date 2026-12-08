-- Borderlandillion leaderboard: paste this whole thing into Supabase > SQL Editor and click Run.
create table if not exists public.scores (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  mode text not null check (mode in ('daily', 'endless')),
  day date not null,
  name text not null check (char_length(btrim(name)) between 1 and 16),
  score int not null check (score >= 0 and score % 5 = 0),
  prompts int not null check (prompts between 1 and 300),
  constraint score_cap check (
    (mode = 'daily' and prompts = 7 and score <= 700)
    or (mode = 'endless' and score <= prompts * 100)
  )
);

alter table public.scores enable row level security;

drop policy if exists "anyone can read scores" on public.scores;
create policy "anyone can read scores" on public.scores
  for select to anon, authenticated using (true);

drop policy if exists "anyone can add a score" on public.scores;
create policy "anyone can add a score" on public.scores
  for insert to anon, authenticated
  with check (day between current_date - 1 and current_date + 1);

grant select, insert on public.scores to anon, authenticated;

create index if not exists scores_board on public.scores (mode, day, score desc);
