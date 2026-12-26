class Konstanta {
  static const namaAplikasi = 'SiSKA';
  static const namaSekolah = 'SMKN 4 Soppeng';
  static const alamatSekolah =
      'Jl. Kayangan Lr. Teratai No. 121, Botto, Lalabata, Soppeng, Sulawesi Selatan';
  static const latitudeSekolah = -4.3589;
  static const longitudeSekolah = 119.8827;
  static const radiusPresensiMeter = 50.0;
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');
  static bool get supabaseConfigured =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}

enum PeranPengguna {
  guruMapel, waliKelas, guruWali, guruBk,
  kepalaSekolah, wakilKepalaSekolah, operator, siswa,
}

enum KodeKehadiran { bolos, alpa, sakit, izin, hadir }
