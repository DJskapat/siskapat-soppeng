-- Tighten class-scoped teacher access and validate QR role at database layer.
drop policy if exists kehadiran_select_scoped on public.kehadiran_siswa;
create policy kehadiran_select_scoped on public.kehadiran_siswa
for select to authenticated
using (
  guru_id = public.siska_pengguna_id()
  or exists (
    select 1 from public.siswa s
    where s.id = siswa_id and s.pengguna_id = public.siska_pengguna_id()
  )
  or (
    kelas_id = public.siska_kelas_id()
    and public.siska_peran() in ('wali_kelas','guru_wali')
  )
  or public.siska_peran() in ('kepsek','wakasek','ops')
);

drop policy if exists kehadiran_insert_teacher on public.kehadiran_siswa;
create policy kehadiran_insert_teacher on public.kehadiran_siswa
for insert to authenticated
with check (
  guru_id = public.siska_pengguna_id()
  and public.siska_peran() = 'guru_mapel'
  and kelas_id = public.siska_kelas_id()
);

drop policy if exists kehadiran_update_teacher on public.kehadiran_siswa;
create policy kehadiran_update_teacher on public.kehadiran_siswa
for update to authenticated
using (
  guru_id = public.siska_pengguna_id()
  and public.siska_peran() = 'guru_mapel'
  and kelas_id = public.siska_kelas_id()
)
with check (
  guru_id = public.siska_pengguna_id()
  and public.siska_peran() = 'guru_mapel'
  and kelas_id = public.siska_kelas_id()
);

drop policy if exists jurnal_select_scoped on public.jurnal_mengajar;
create policy jurnal_select_scoped on public.jurnal_mengajar
for select to authenticated
using (
  guru_id = public.siska_pengguna_id()
  or (kelas_id = public.siska_kelas_id() and public.siska_peran() in ('wali_kelas','guru_wali'))
  or public.siska_peran() in ('kepsek','wakasek','ops')
);

drop policy if exists jurnal_insert_teacher on public.jurnal_mengajar;
create policy jurnal_insert_teacher on public.jurnal_mengajar
for insert to authenticated
with check (
  guru_id = public.siska_pengguna_id()
  and public.siska_peran() = 'guru_mapel'
  and kelas_id = public.siska_kelas_id()
);

drop policy if exists presensi_insert_own on public.presensi;
create policy presensi_insert_own on public.presensi
for insert to authenticated
with check (
  pengguna_id = public.siska_pengguna_id()
  and exists (
    select 1 from public.qr_titik q
    where q.id = qr_id
      and (
        (public.siska_peran() = 'siswa' and q.untuk_siswa = true and q.lokasi = 'kelas')
        or (public.siska_peran() = 'guru_mapel' and q.lokasi = 'kelas')
        or (public.siska_peran() not in ('siswa','guru_mapel') and q.untuk_siswa = false)
      )
  )
);
