import 'package:flutter/material.dart';
import '../core/konstanta.dart';
import '../models/pengguna.dart';
import '../services/layanan_autentikasi.dart';
import 'halaman_utama.dart';

class HalamanMasuk extends StatefulWidget {
  const HalamanMasuk({super.key});
  @override
  State<HalamanMasuk> createState() => _HalamanMasukState();
}

class _HalamanMasukState extends State<HalamanMasuk> {
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  bool _sembunyi = true;
  bool _sibuk = false;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _pulihkanSesi();
  }

  Future<void> _pulihkanSesi() async {
    if (!Konstanta.supabaseConfigured) return;
    try {
      final profile = await LayananAutentikasi().pulihkanSesi();
      if (!mounted || profile == null) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => HalamanUtama(pengguna: profile),
      ));
    } catch (_) {
      // If session restoration fails, allow a manual sign-in.
    }
  }

  @override
  void dispose() { _email.dispose(); _sandi.dispose(); super.dispose(); }

  Future<void> _masuk() async {
    if (!Konstanta.supabaseConfigured) {
      setState(() => _galat = 'Supabase belum dikonfigurasi melalui dart-define.');
      return;
    }
    if (_email.text.trim().isEmpty || _sandi.text.isEmpty) {
      setState(() => _galat = 'Email dan kata sandi wajib diisi.');
      return;
    }
    setState(() { _sibuk = true; _galat = null; });
    try {
      final profile = await LayananAutentikasi().masuk(email: _email.text, kataSandi: _sandi.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => HalamanUtama(pengguna: profile)));
    } catch (e) {
      if (mounted) {
        final m = e.toString();
        setState(() => _galat = m.contains('Invalid login credentials')
            ? 'Email atau kata sandi salah.'
            : m.contains('AuthException') ? m : 'Gagal masuk. Periksa koneksi atau hubungi operator.');
      }
    } finally { if (mounted) setState(() => _sibuk = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0xFFEAF2FF), Color(0xFFE2E8F0), Color(0xFF0F294A)],
        stops: [0, .6, 1],
      )),
      child: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440),
          child: Card(child: Padding(padding: const EdgeInsets.all(24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Icon(Icons.school_rounded, size: 68, color: Color(0xFF0B1440)),
              const SizedBox(height: 12),
              Text('SiSKA', textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold, color: const Color(0xFF0B1440))),
              const Text('Sistem Informasi SKAPAT', textAlign: TextAlign.center),
              const Text('SMKN 4 Soppeng • Cepat, Akurat, Terintegrasi', textAlign: TextAlign.center),
              const SizedBox(height: 28),
              TextField(controller: _email, keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email terdaftar', prefixIcon: Icon(Icons.person_outline))),
              const SizedBox(height: 14),
              TextField(controller: _sandi, obscureText: _sembunyi, onSubmitted: (_) => _masuk(),
                decoration: InputDecoration(labelText: 'Kata sandi', prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(onPressed: () => setState(() => _sembunyi = !_sembunyi),
                    icon: Icon(_sembunyi ? Icons.visibility : Icons.visibility_off)))),
              if (_galat != null) Padding(padding: const EdgeInsets.only(top: 12),
                child: Text(_galat!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
              const SizedBox(height: 22),
              FilledButton(onPressed: _sibuk ? null : _masuk,
                child: Padding(padding: const EdgeInsets.symmetric(vertical: 14),
                  child: _sibuk ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('MASUK'))),
              const SizedBox(height: 14),
              Text(Konstanta.supabaseConfigured ? 'Konfigurasi Supabase terdeteksi.' : 'Supabase belum dikonfigurasi.',
                textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
              const Text('Akun disiapkan dan diaktifkan oleh operator sekolah.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black54)),
            ]),
          )),
        ),
      ))),
    ),
  );
}