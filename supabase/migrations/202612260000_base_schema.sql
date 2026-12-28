-- Skema awal Supabase Mobile App Administrasi Sekolah SMKN 4 Soppeng
create extension if not exists pgcrypto;

create table if not exists pengguna (
  id uuid primary key default gen_random_uuid(),
  nama text not null,
  peran text not null check (peran in
    ('guru_mapel','wali_kelas','guru_wali','guru_bk','kepsek','wakasek','ops','siswa')),
  foto_id_url text,
  kelas_id uuid,
  aktif boolean not null default true
);

create table if not exists kelas (
  id uuid primary key default gen_random_uuid(),
  nama text not null,
  tahun_ajaran text not null,
  semester text not null
);

create table if not exists siswa (
  id uuid primary key default gen_random_uuid(),
  nama text not null,
  nis text unique,
  nisn text unique,
  kelas_id uuid references kelas(id),
  status text not null default 'aktif'
    check (status in ('aktif','pindah_kelas','pindah_sekolah','lulus','keluar')),
  nama_orang_tua text,
  wa_orang_tua text
);

create table if not exists qr_titik (
  id text primary key,               -- isi QR code
  lokasi text not null,              -- ruang_kepsek/ruang_wakasek/ruang_tu/ruang_guru/kelas
  kelas_id uuid references kelas(id),
  untuk_siswa boolean not null default false
);

create table if not exists presensi (
  id uuid primary key default gen_random_uuid(),
  pengguna_id uuid references pengguna(id),
  jenis text not null check (jenis in
    ('tiba','pulang','mulai_mengajar','selesai_mengajar')),
  qr_id text references qr_titik(id),
  jarak_meter double precision,
  waktu timestamptz not null default now(),
  terkirim_ke_orang_tua boolean not null default false
);

create table if not exists kehadiran_siswa (
  id uuid primary key default gen_random_uuid(),
  guru_id uuid references pengguna(id),
  kelas_id uuid references kelas(id),
  siswa_id uuid references siswa(id),
  tanggal date not null,
  jam_mengajar text not null,
  kode text not null check (kode in ('B','A','S','I','H')),
  keterangan text,
  diperbarui_pada timestamptz not null default now(),
  unique (kelas_id, siswa_id, tanggal, jam_mengajar)
);

create table if not exists jurnal_mengajar (
  id uuid primary key default gen_random_uuid(),
  guru_id uuid references pengguna(id),
  kelas_id uuid references kelas(id),
  tanggal date not null,
  jam_mengajar text not null,
  materi text not null,
  nomor_modul_ajar text,
  total_hadir int not null,
  total_siswa_aktif int not null,
  dibuat_pada timestamptz not null default now()
);

create table if not exists pelanggaran_bk (
  id uuid primary key default gen_random_uuid(),
  siswa_id uuid references siswa(id),
  guru_bk_id uuid references pengguna(id),
  tanggal date not null default current_date,
  jenis text not null,
  poin int not null default 0,
  keterangan text
);

-- Aktifkan Row Level Security; kebijakan per peran disusun bertahap.
alter table pengguna enable row level security;
alter table kelas enable row level security;
alter table siswa enable row level security;
alter table qr_titik enable row level security;
alter table presensi enable row level security;
alter table kehadiran_siswa enable row level security;
alter table jurnal_mengajar enable row level security;
alter table pelanggaran_bk enable row level security;
