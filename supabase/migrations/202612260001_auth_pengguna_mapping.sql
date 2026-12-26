-- Pemetaan akun Supabase Auth ke data pengguna lama.
-- Non-destruktif; verifikasi tipe public.pengguna.id dan backup sebelum menjalankan.
create table if not exists public.auth_pengguna (
  auth_user_id uuid primary key references auth.users(id) on delete cascade,
  pengguna_id uuid not null unique references public.pengguna(id) on delete cascade,
  dibuat_pada timestamptz not null default now()
);

alter table public.auth_pengguna enable row level security;

drop policy if exists "auth_pengguna_select_own" on public.auth_pengguna;
create policy "auth_pengguna_select_own"
  on public.auth_pengguna
  for select to authenticated
  using (auth.uid() = auth_user_id);

comment on table public.auth_pengguna is
  'Pemetaan akun Auth ke public.pengguna; tulis hanya melalui proses admin tepercaya.';
