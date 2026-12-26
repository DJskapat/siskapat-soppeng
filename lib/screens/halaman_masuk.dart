import 'package:flutter/material.dart';
import '../core/konstanta.dart';
import '../core/tema.dart';

class HalamanMasuk extends StatefulWidget {
  const HalamanMasuk({super.key});
  @override
  State<HalamanMasuk> createState() => _HalamanMasukState();
}

class _HalamanMasukState extends State<HalamanMasuk> {
  final _identitas = TextEditingController();
  final _sandi = TextEditingController();
  bool _sembunyikan = true;

  @override
  void dispose() {
    _identitas.dispose();
    _sandi.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFFEAF2FF), Color(0xFFE2E8F0), Color(0xFF0F294A)],
              stops: [0, .6, 1],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Icon(Icons.school_rounded,
                              size: 64, color: TemaSiSKA.navy),
                          const SizedBox(height: 12),
                          Text(Konstanta.namaAplikasi,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                          Text(Konstanta.namaSekolah,
                              textAlign: TextAlign.center),
                          const SizedBox(height: 28),
                          TextField(
                            controller: _identitas,
                            decoration: const InputDecoration(
                              labelText: 'NIS / NIP / Email',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _sandi, obscureText: _sembunyikan,
                            decoration: InputDecoration(
                              labelText: 'Kata sandi',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                    () => _sembunyikan = !_sembunyikan),
                                icon: Icon(_sembunyikan
                                    ? Icons.visibility
                                    : Icons.visibility_off),
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          FilledButton(
                            onPressed: () => ScaffoldMessenger.of(context)
                                .showSnackBar(const SnackBar(
                              content: Text('Integrasi autentikasi sedang disiapkan.'),
                            )),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 14),
                              child: Text('Masuk'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            Konstanta.supabaseConfigured
                                ? 'Konfigurasi Supabase terdeteksi.'
                                : 'Mode tampilan: Supabase belum dikonfigurasi.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
