import 'package:flutter/material.dart';
import 'core/konstanta.dart';
import 'core/tema.dart';
import 'screens/halaman_masuk.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SiSKAApp());
}

class SiSKAApp extends StatelessWidget {
  const SiSKAApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: Konstanta.namaAplikasi,
        debugShowCheckedModeBanner: false,
        theme: TemaSiSKA.light,
        home: const HalamanMasuk(),
      );
}
