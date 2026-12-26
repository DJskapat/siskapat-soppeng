enum PeranPengguna { guruMapel, waliKelas, guruWali, guruBk, kepsek, wakasek, ops, siswa }

extension PeranLabel on PeranPengguna {
  String get label => switch (this) {
    PeranPengguna.guruMapel => 'Guru Mata Pelajaran',
    PeranPengguna.waliKelas => 'Wali Kelas',
    PeranPengguna.guruWali => 'Guru Wali',
    PeranPengguna.guruBk => 'Guru BK',
    PeranPengguna.kepsek => 'Kepala Sekolah',
    PeranPengguna.wakasek => 'Wakil Kepala Sekolah',
    PeranPengguna.ops => 'Operator',
    PeranPengguna.siswa => 'Siswa',
  };
  static PeranPengguna parse(String value) => switch (value) {
    'guru_mapel' => PeranPengguna.guruMapel,
    'wali_kelas' => PeranPengguna.waliKelas,
    'guru_wali' => PeranPengguna.guruWali,
    'guru_bk' => PeranPengguna.guruBk,
    'kepsek' => PeranPengguna.kepsek,
    'wakasek' => PeranPengguna.wakasek,
    'ops' => PeranPengguna.ops,
    'siswa' => PeranPengguna.siswa,
    _ => throw FormatException('Peran tidak dikenal: $value'),
  };
}

class Pengguna {
  final String id;
  final String nama;
  final PeranPengguna peran;
  final String? fotoIdUrl;
  final String? kelasId;
  const Pengguna({required this.id, required this.nama, required this.peran, this.fotoIdUrl, this.kelasId});
  factory Pengguna.fromMap(Map<String, dynamic> row) => Pengguna(
    id: row['id'].toString(),
    nama: row['nama'] as String? ?? 'Pengguna',
    peran: PeranLabel.parse(row['peran'] as String),
    fotoIdUrl: row['foto_id_url'] as String?,
    kelasId: row['kelas_id']?.toString(),
  );
}