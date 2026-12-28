import 'package:material_ui/material_ui.dart';
import '../core/konstanta.dart';
import '../models/pengguna.dart';
import '../services/layanan_autentikasi.dart';
import 'halaman_masuk.dart';
import 'halaman_presensi.dart';
import 'halaman_guru.dart';
import 'halaman_siswa.dart';

class HalamanUtama extends StatelessWidget {
  final Pengguna pengguna;
  const HalamanUtama({super.key, required this.pengguna});

  @override
  Widget build(BuildContext context) {
    final menu = <(IconData,String,String)>[
      (Icons.qr_code_scanner, 'Presensi QR', 'Presensi tiba atau pulang'),
      if (pengguna.peran == PeranPengguna.guruMapel)
        (Icons.fact_check, 'Kehadiran Siswa', 'Pengisian B/A/S/I/H per jam pelajaran'),
      if (pengguna.peran == PeranPengguna.guruMapel)
        (Icons.menu_book, 'Jurnal Mengajar', 'Materi dan tujuan pembelajaran'),
      if (pengguna.peran == PeranPengguna.siswa)
        (Icons.calendar_month, 'Riwayat Kehadiran', 'Rekap kehadiran pribadi'),
      if (pengguna.peran == PeranPengguna.siswa)
        (Icons.school, 'Rapor & Capaian', 'Informasi akademik'),
      if (pengguna.peran == PeranPengguna.guruBk || pengguna.peran == PeranPengguna.siswa)
        (Icons.gavel, 'Bimbingan Konseling', 'Catatan BK sesuai hak akses'),
      if (pengguna.peran == PeranPengguna.waliKelas || pengguna.peran == PeranPengguna.guruWali)
        (Icons.groups, 'Data Binaan', 'Pantau siswa sesuai penugasan'),
      if (pengguna.peran == PeranPengguna.kepsek || pengguna.peran == PeranPengguna.wakasek)
        (Icons.analytics, 'Ringkasan Sekolah', 'Statistik sekolah'),
      if (pengguna.peran == PeranPengguna.ops)
        (Icons.settings, 'Administrasi Data', 'Pengelolaan master data'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('SiSKA'), actions: [
        IconButton(tooltip: 'Keluar', icon: const Icon(Icons.logout), onPressed: () async {
          await LayananAutentikasi().keluar();
          if (context.mounted) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const HalamanMasuk()), (route) => false);
          }
        }),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF0B1440), Color(0xFF1E2BD8)]),
            borderRadius: BorderRadius.circular(20)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text(Konstanta.namaSekolah, style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 8),
            Text('Halo, ${pengguna.nama}', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            Text(pengguna.peran.label, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 12),
            const Text('Cepat, Akurat, Terintegrasi', style: TextStyle(color: Color(0xFFFFC400))),
          ])),
        const SizedBox(height: 20),
        Text('Layanan', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        for (final item in menu)
          Card(child: ListTile(
            leading: CircleAvatar(child: Icon(item.$1)),
            title: Text(item.$2), subtitle: Text(item.$3),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              if (item.$2 == 'Presensi QR') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => HalamanPresensi(pengguna: pengguna)));
              } else if (item.$2 == 'Kehadiran Siswa') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => HalamanKehadiranGuru(pengguna: pengguna)));
              } else if (item.$2 == 'Jurnal Mengajar') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => HalamanJurnalGuru(pengguna: pengguna)));
              } else if (item.$2 == 'Riwayat Kehadiran') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => HalamanRiwayatSiswa(pengguna: pengguna)));
              } else if (item.$2 == 'Bimbingan Konseling' && pengguna.peran == PeranPengguna.siswa) {
                Navigator.push(context, MaterialPageRoute(builder: (_) => HalamanRiwayatBk(pengguna: pengguna)));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${item.$2} disiapkan pada tahap modul berikutnya.')));
              }
            },
          )),
      ]),
    );
  }
}