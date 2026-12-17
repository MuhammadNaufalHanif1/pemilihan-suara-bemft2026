-- Jalankan di Supabase: SQL Editor → New query → Run

-- Setiap suara dicatat sebagai satu baris (ledger), jadi ada jejak audit.
-- paslon: 1, 2, atau 3 (suara tidak sah). delta: +1 menambah, -1 mengoreksi.
create table public.votes (
  id         bigint generated always as identity primary key,
  paslon     smallint not null check (paslon in (1,2,3)),
  delta      smallint not null default 1 check (delta in (1,-1)),
  tps        text not null default 'TPS 1',
  created_by uuid not null default auth.uid() references auth.users(id),
  created_at timestamptz not null default now()
);

-- Daftar admin (boleh mereset data)
create table public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);

alter table public.votes  enable row level security;
alter table public.admins enable row level security;

-- Hanya user yang sudah login (panitia) yang boleh baca dan input.
create policy "panitia baca"  on public.votes for select to authenticated using (true);
create policy "panitia input" on public.votes for insert to authenticated with check (created_by = auth.uid());
-- Hanya admin yang boleh menghapus (reset).
create policy "admin hapus" on public.votes for delete to authenticated
  using (exists (select 1 from public.admins a where a.user_id = auth.uid()));
create policy "cek admin sendiri" on public.admins for select to authenticated using (user_id = auth.uid());

-- Rekap per TPS dan paslon
create view public.vote_summary with (security_invoker = true) as
  select tps, paslon, sum(delta)::int as total
  from public.votes group by tps, paslon;

-- Update langsung (realtime) antar perangkat
alter publication supabase_realtime add table public.votes;

-- Setelah membuat user di Authentication → Users, jadikan admin dengan:
-- insert into public.admins (user_id) select id from auth.users where email = 'EMAIL_ADMIN@contoh.com';
