-- Run this SQL in your Supabase Dashboard -> SQL Editor -> New query

create table if not exists public.rsvps (
    id bigint generated always as identity primary key,
    created_at timestamptz not null default now(),
    name text not null check (char_length(trim(name)) between 1 and 80),
    note text not null default '' check (char_length(note) <= 200),
    source text not null default 'open-link'
);

alter table public.rsvps enable row level security;

-- Explicit table & sequence privileges (required in addition to RLS policies)
grant usage on schema public to anon, authenticated;
grant insert on table public.rsvps to anon;
grant select, insert, delete on table public.rsvps to authenticated;
grant usage, select on all sequences in schema public to anon, authenticated;

-- Guests (anonymous visitors) can submit RSVPs, but CANNOT read anyone else's RSVP
drop policy if exists "Allow guests to submit RSVP" on public.rsvps;
create policy "Allow guests to submit RSVP"
    on public.rsvps
    for insert
    to anon, authenticated
    with check (char_length(trim(name)) between 1 and 80);

-- Only signed-in admin users can read RSVPs
drop policy if exists "Allow admin to read RSVPs" on public.rsvps;
create policy "Allow admin to read RSVPs"
    on public.rsvps
    for select
    to authenticated
    using (true);

-- Only signed-in admin users can delete RSVPs (e.g. test entries)
drop policy if exists "Allow admin to delete RSVPs" on public.rsvps;
create policy "Allow admin to delete RSVPs"
    on public.rsvps
    for delete
    to authenticated
    using (true);
