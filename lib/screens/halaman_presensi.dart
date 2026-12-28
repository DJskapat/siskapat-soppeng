import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/konstanta.dart';
import '../models/pengguna.dart';

class HalamanPresensi extends StatefulWidget {
  final Pengguna pengguna;
  const HalamanPresensi({super.key, required this.pengguna});
  @override
  State<HalamanPresensi> createState() => _HalamanPresensiState();
}

class _HalamanPresensiState extends State<HalamanPresensi> {
  bool _sibuk = false;
  bool _terkunci = false;
  String? _pesan;

  Future<void> _scan(String raw) async {
    if (_sibuk || _terkunci) return;
    setState(() { _sibuk = true; _terkunci = true; _pesan = 'Memeriksa QR dan lokasi…'; });
    try {
      final db = Supabase.instance.client;
      final qr = await db.from('qr_titik').select('id,lokasi,kelas_id,untuk_siswa').eq('id', raw).maybeSingle();
      if (qr == null) throw Exception('QR tidak terdaftar di sistem sekolah.');
      final isStudent = widget.pengguna.peran == PeranPengguna.siswa;
      if (isStudent && qr['untuk_siswa'] != true) throw Exception('QR ini bukan titik presensi siswa.');
      if (!isStudent && qr['untuk_siswa'] == true) throw Exception('QR ini khusus untuk siswa.');
      final isClassQr = qr['lokasi'] == 'kelas';
      if (isStudent && !isClassQr) throw Exception('Siswa hanya dapat menggunakan QR di dalam kelas.');
      if (widget.pengguna.peran == PeranPengguna.guruMapel && !isClassQr) {
        throw Exception('Guru mata pelajaran harus menggunakan QR ruang kelas untuk presensi mengajar.');
      }

      final position = await _cekLokasi();
      final jenis = await _pilihJenis(isStudent, widget.pengguna.peran == PeranPengguna.guruMapel);
      if (jenis == null) return;
      final saved = await db.from('presensi').insert({
        'pengguna_id': widget.pengguna.id,
        'jenis': jenis,
        'qr_id': qr['id'],
        'jarak_meter': position.distance,
      }).select('id,waktu').single();

      if (!mounted) return;
      await showDialog<void>(context: context, barrierDismissible: false, builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 64),
        title: const Text('Presensi berhasil'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          CircleAvatar(radius: 32, backgroundImage: widget.pengguna.fotoIdUrl == null ? null : NetworkImage(widget.pengguna.fotoIdUrl!),
            child: widget.pengguna.fotoIdUrl == null ? const Icon(Icons.person, size: 32) : null),
          const SizedBox(height: 10),
          Text(widget.pengguna.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(DateTime.parse(saved['waktu'].toString()).toLocal().toString()),
          Text('Jarak GPS: ${position.distance.toStringAsFixed(1)} meter'),
        ]),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
      ));
      if (isStudent) {
        try {
          await db.functions.invoke('kirim-presensi-ortu', body: {'presensi_id': saved['id']});
        } catch (_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Presensi tersimpan. Notifikasi orang tua belum terkirim.')));
          }
        }
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() { _pesan = e.toString().replaceFirst('Exception: ', ''); _terkunci = false; });
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  Future<({double distance})> _cekLokasi() async {
    if (!await Geolocator.isLocationServiceEnabled()) throw Exception('Aktifkan GPS terlebih dahulu.');
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      throw Exception('Izin lokasi diperlukan untuk presensi.');
    }
    final p = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.best));
    if (p.isMocked) throw Exception('Lokasi tiruan terdeteksi. Presensi ditolak.');
    if (p.accuracy > 50) throw Exception('Akurasi GPS terlalu rendah (${p.accuracy.toStringAsFixed(0)} m). Coba di area terbuka.');
    final d = Geolocator.distanceBetween(p.latitude, p.longitude, Konstanta.latitudeSekolah, Konstanta.longitudeSekolah);
    if (d > Konstanta.radiusPresensiMeter) throw Exception('Di luar radius presensi 50 meter (${d.toStringAsFixed(0)} m).');
    return (distance: d);
  }

  Future<String?> _pilihJenis(bool siswa, bool guruMapel) => showModalBottomSheet<String>(
    context: context,
    builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const ListTile(title: Text('Pilih jenis presensi')),
      if (!guruMapel) ListTile(title: const Text('Presensi Tiba'), onTap: () => Navigator.pop(ctx, 'tiba')),
      if (!guruMapel) ListTile(title: const Text('Presensi Pulang'), onTap: () => Navigator.pop(ctx, 'pulang')),
      if (guruMapel) ListTile(title: const Text('Mulai Mengajar'), onTap: () => Navigator.pop(ctx, 'mulai_mengajar')),
      if (guruMapel) ListTile(title: const Text('Selesai Mengajar'), onTap: () => Navigator.pop(ctx, 'selesai_mengajar')),
    ])));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Presensi QR')),
    body: Column(children: [
      Expanded(child: MobileScanner(onDetect: (capture) {
        final raw = capture.barcodes.firstOrNull?.rawValue;
        if (raw != null) _scan(raw);
      })),
      if (_sibuk) const LinearProgressIndicator(),
      if (_pesan != null) Padding(padding: const EdgeInsets.all(12), child: Text(_pesan!, textAlign: TextAlign.center)),
      const Padding(padding: EdgeInsets.all(16), child: Text(
        'Pindai QR resmi menggunakan kamera aplikasi. Pemilihan dari galeri tidak tersedia. Radius GPS maksimal 50 meter.',
        textAlign: TextAlign.center)),
    ]),
  );
}