import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/konstanta.dart';
import 'core/tema.dart';
import 'screens/halaman_masuk.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  if (Konstanta.supabaseConfigured) {
    await Supabase.initialize(url: Konstanta.supabaseUrl, publishableKey: Konstanta.supabasePublishableKey);
  }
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