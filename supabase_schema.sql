-- ============================================================
-- WARZONE-IO  — Supabase Schema
-- Run this in the Supabase SQL editor
-- ============================================================

-- Enable UUID extension
create extension if not exists "uuid-ossp";

-- ── Matches ──────────────────────────────────────────────────────────────
create table if not exists matches (
  id           bigserial primary key,
  match_id     text        not null unique,
  winner       text,
  player_count int         not null default 0,
  results      jsonb       not null default '[]',
  ended_at     timestamptz not null default now(),
  created_at   timestamptz not null default now()
);

-- ── Player stats (upserted after each match) ─────────────────────────────
create table if not exists player_stats (
  id              bigserial primary key,
  username        text        not null unique,
  wins            int         not null default 0,
  kills           int         not null default 0,
  matches_played  int         not null default 0,
  best_kill_game  int         not null default 0,
  last_played     timestamptz not null default now(),
  created_at      timestamptz not null default now()
);

-- ── Indexes ───────────────────────────────────────────────────────────────
create index if not exists idx_matches_ended_at    on matches (ended_at desc);
create index if not exists idx_player_stats_wins   on player_stats (wins desc);
create index if not exists idx_player_stats_kills  on player_stats (kills desc);

-- ── Leaderboard view ─────────────────────────────────────────────────────
create or replace view leaderboard as
select
  username,
  wins,
  kills,
  matches_played,
  best_kill_game,
  case when matches_played > 0
       then round(kills::numeric / matches_played, 2)
       else 0
  end as kd_ratio,
  last_played
from player_stats
order by wins desc, kills desc;

-- ── Function: upsert player stats after match ────────────────────────────
create or replace function upsert_player_stats(
  p_username       text,
  p_kills          int,
  p_won            boolean
) returns void language plpgsql as $$
begin
  insert into player_stats (username, wins, kills, matches_played, best_kill_game, last_played)
  values (
    p_username,
    case when p_won then 1 else 0 end,
    p_kills,
    1,
    p_kills,
    now()
  )
  on conflict (username) do update set
    wins           = player_stats.wins + (case when p_won then 1 else 0 end),
    kills          = player_stats.kills + p_kills,
    matches_played = player_stats.matches_played + 1,
    best_kill_game = greatest(player_stats.best_kill_game, p_kills),
    last_played    = now();
end;
$$;

-- ── RLS: public read, no direct write (server uses service key) ───────────
alter table matches      enable row level security;
alter table player_stats enable row level security;

create policy "public read matches"
  on matches for select using (true);

create policy "public read player_stats"
  on player_stats for select using (true);
