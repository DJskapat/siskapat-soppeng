-- SiSKA security hardening and identity linking.
-- Apply only after reviewing the existing schema and taking a backup.
-- All changes are additive; existing school records are retained.

alter table public.siswa
  add column if not exists pengguna_id uuid references public.pengguna(id) on delete set null;

create unique index if not exists siswa_pengguna_id_uidx
  on public.siswa(pengguna_id) where pengguna_id is not null;
create index if not exists presensi_pengguna_waktu_idx
  on public.presensi(pengguna_id, waktu desc);
create index if not exists kehadiran_kelas_tanggal_idx
  on public.kehadiran_siswa(kelas_id, tanggal desc, jam_mengajar);
create index if not exists jurnal_guru_tanggal_idx
  on public.jurnal_mengajar(guru_id, tanggal desc);
create index if not exists pelanggaran_siswa_tanggal_idx
  on public.pelanggaran_bk(siswa_id, tanggal desc);

-- SECURITY DEFINER helpers avoid recursive RLS lookups.
create or replace function public.siska_pengguna_id()
returns uuid
language sql stable security definer
set search_path = public
as $$
  select ap.pengguna_id
  from public.auth_pengguna ap
  where ap.auth_user_id = auth.uid()
  limit 1
$$;

create or replace function public.siska_peran()
returns text
language sql stable security definer
set search_path = public
as $$
  select p.peran
  from public.pengguna p
  where p.id = public.siska_pengguna_id()
  limit 1
$$;

create or replace function public.siska_kelas_id()
returns uuid
language sql stable security definer
set search_path = public
as $$
  select p.kelas_id
  from public.pengguna p
  where p.id = public.siska_pengguna_id()
  limit 1
$$;

revoke all on function public.siska_pengguna_id() from public;
revoke all on function public.siska_peran() from public;
revoke all on function public.siska_kelas_id() from public;
grant execute on function public.siska_pengguna_id() to authenticated;
grant execute on function public.siska_peran() to authenticated;
grant execute on function public.siska_kelas_id() to authenticated;

-- Profile: users can only read their own linked record.
drop policy if exists pengguna_select_own on public.pengguna;
create policy pengguna_select_own on public.pengguna
for select to authenticated
using (id = public.siska_pengguna_id());

-- The Auth-to-school mapping is readable only by its owner.
drop policy if exists auth_pengguna_select_own on public.auth_pengguna;
create policy auth_pengguna_select_own on public.auth_pengguna
for select to authenticated
using (auth_user_id = auth.uid());

-- QR metadata is readable to authenticated users; write access remains server/admin only.
drop policy if exists qr_titik_select_authenticated on public.qr_titik;
create policy qr_titik_select_authenticated on public.qr_titik
for select to authenticated using (true);

-- Users see their own presence records only.
drop policy if exists presensi_select_own on public.presensi;
create policy presensi_select_own on public.presensi
for select to authenticated
using (pengguna_id = public.siska_pengguna_id());

drop policy if exists presensi_insert_own on public.presensi;
create policy presensi_insert_own on public.presensi
for insert to authenticated
with check (pengguna_id = public.siska_pengguna_id());

-- Students are linked explicitly through siswa.pengguna_id.
drop policy if exists siswa_select_self_or_class on public.siswa;
create policy siswa_select_self_or_class on public.siswa
for select to authenticated
using (
  pengguna_id = public.siska_pengguna_id()
  or (kelas_id = public.siska_kelas_id())
  or public.siska_peran() in ('kepsek','wakasek','ops')
);

-- Attendance: teachers see/write their own entries; students read their own entries.
drop policy if exists kehadiran_select_scoped on public.kehadiran_siswa;
create policy kehadiran_select_scoped on public.kehadiran_siswa
for select to authenticated
using (
  guru_id = public.siska_pengguna_id()
  or exists (select 1 from public.siswa s
             where s.id = siswa_id and s.pengguna_id = public.siska_pengguna_id())
  or public.siska_peran() in ('kepsek','wakasek','ops','wali_kelas','guru_wali')
);

drop policy if exists kehadiran_insert_teacher on public.kehadiran_siswa;
create policy kehadiran_insert_teacher on public.kehadiran_siswa
for insert to authenticated
with check (
  guru_id = public.siska_pengguna_id()
  and public.siska_peran() = 'guru_mapel'
);

drop policy if exists kehadiran_update_teacher on public.kehadiran_siswa;
create policy kehadiran_update_teacher on public.kehadiran_siswa
for update to authenticated
using (guru_id = public.siska_pengguna_id() and public.siska_peran() = 'guru_mapel')
with check (guru_id = public.siska_pengguna_id() and public.siska_peran() = 'guru_mapel');

-- Journals are owned by the submitting teacher; leadership may read all.
drop policy if exists jurnal_select_scoped on public.jurnal_mengajar;
create policy jurnal_select_scoped on public.jurnal_mengajar
for select to authenticated
using (guru_id = public.siska_pengguna_id() or public.siska_peran() in ('kepsek','wakasek','ops'));

drop policy if exists jurnal_insert_teacher on public.jurnal_mengajar;
create policy jurnal_insert_teacher on public.jurnal_mengajar
for insert to authenticated
with check (guru_id = public.siska_pengguna_id() and public.siska_peran() = 'guru_mapel');

-- BK notes: assigned BK staff manage records; students can read their own notes.
drop policy if exists pelanggaran_select_scoped on public.pelanggaran_bk;
create policy pelanggaran_select_scoped on public.pelanggaran_bk
for select to authenticated
using (
  guru_bk_id = public.siska_pengguna_id()
  or exists (select 1 from public.siswa s
             where s.id = siswa_id and s.pengguna_id = public.siska_pengguna_id())
  or public.siska_peran() in ('kepsek','wakasek')
);

drop policy if exists pelanggaran_insert_bk on public.pelanggaran_bk;
create policy pelanggaran_insert_bk on public.pelanggaran_bk
for insert to authenticated
with check (guru_bk_id = public.siska_pengguna_id() and public.siska_peran() = 'guru_bk');

-- The app intentionally has no public self-registration or client-side role assignment.
comment on column public.siswa.pengguna_id is
  'Optional link to public.pengguna for authenticated student self-service; populate through trusted admin workflow.';
