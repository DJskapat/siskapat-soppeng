import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/pengguna.dart';

class LayananAutentikasi {
  SupabaseClient get _db => Supabase.instance.client;

  Future<Pengguna> masuk({required String email, required String kataSandi}) async {
    final auth = await _db.auth.signInWithPassword(email: email.trim(), password: kataSandi);
    final authId = auth.user?.id;
    if (authId == null) throw const AuthException('Akun tidak ditemukan.');

    final mapping = await _db.from('auth_pengguna')
        .select('pengguna_id').eq('auth_user_id', authId).maybeSingle();
    if (mapping == null) {
      await _db.auth.signOut();
      throw const AuthException('Akun belum dihubungkan ke profil sekolah. Hubungi operator.');
    }
    final profile = await _db.from('pengguna')
        .select('id,nama,peran,foto_id_url,kelas_id,aktif')
        .eq('id', mapping['pengguna_id']).maybeSingle();
    if (profile == null || profile['aktif'] != true) {
      await _db.auth.signOut();
      throw const AuthException('Profil tidak aktif atau tidak ditemukan.');
    }
    return Pengguna.fromMap(profile);
  }

  Future<Pengguna?> pulihkanSesi() async {
    final authUser = _db.auth.currentUser;
    if (authUser == null) return null;
    final mapping = await _db.from('auth_pengguna')
        .select('pengguna_id').eq('auth_user_id', authUser.id).maybeSingle();
    if (mapping == null) {
      await _db.auth.signOut();
      return null;
    }
    final profile = await _db.from('pengguna')
        .select('id,nama,peran,foto_id_url,kelas_id,aktif')
        .eq('id', mapping['pengguna_id']).maybeSingle();
    if (profile == null || profile['aktif'] != true) {
      await _db.auth.signOut();
      return null;
    }
    return Pengguna.fromMap(profile);
  }

  Future<void> keluar() => _db.auth.signOut();
}