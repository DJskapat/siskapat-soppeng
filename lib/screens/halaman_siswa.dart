import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/pengguna.dart';

class HalamanRiwayatSiswa extends StatefulWidget {
  final Pengguna pengguna;
  const HalamanRiwayatSiswa({super.key,required this.pengguna});
  @override
  State<HalamanRiwayatSiswa> createState()=>_HalamanRiwayatSiswaState();
}

class _HalamanRiwayatSiswaState extends State<HalamanRiwayatSiswa> {
  late Future<List<Map<String,dynamic>>> data;
  @override
  void initState(){super.initState();data=_muat();}
  Future<List<Map<String,dynamic>>> _muat() async {
    final db=Supabase.instance.client;
    final siswa=await db.from('siswa').select('id').eq('pengguna_id',widget.pengguna.id).maybeSingle();
    if(siswa==null)return [];
    final rows=await db.from('kehadiran_siswa')
      .select('tanggal,jam_mengajar,kode,keterangan')
      .eq('siswa_id',siswa['id']).order('tanggal',ascending:false).limit(100);
    return List<Map<String,dynamic>>.from(rows);
  }
  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Riwayat Kehadiran')),
    body:FutureBuilder<List<Map<String,dynamic>>>(future:data,builder:(context,snapshot){
      if(snapshot.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
      if(snapshot.hasError)return const Center(child:Text('Riwayat belum dapat dimuat.'));
      final rows=snapshot.data??[];
      if(rows.isEmpty)return const Center(child:Text('Belum ada catatan kehadiran.'));
      return ListView.builder(itemCount:rows.length,itemBuilder:(context,index){
        final r=rows[index]; final kode=r['kode'].toString();
        final date=DateTime.tryParse(r['tanggal'].toString());
        return Card(child:ListTile(
          leading:CircleAvatar(child:Text(kode)),
          title:Text(_label[kode]??kode),
          subtitle:Text('${date==null?r['tanggal']:DateFormat('dd MMM yyyy','id_ID').format(date)} • Jam ${r['jam_mengajar']}\n${r['keterangan']??''}'),
          isThreeLine:true,
        ));
      });
    }),
  );
}

const _label={'H':'Hadir','B':'Bolos','A':'Alpa','S':'Sakit','I':'Izin'};

class HalamanRiwayatBk extends StatefulWidget {
  final Pengguna pengguna;
  const HalamanRiwayatBk({super.key,required this.pengguna});
  @override
  State<HalamanRiwayatBk> createState()=>_HalamanRiwayatBkState();
}
class _HalamanRiwayatBkState extends State<HalamanRiwayatBk>{
  late Future<List<Map<String,dynamic>>> data;
  @override
  void initState(){super.initState();data=_muat();}
  Future<List<Map<String,dynamic>>> _muat() async {
    final db=Supabase.instance.client;
    final siswa=await db.from('siswa').select('id').eq('pengguna_id',widget.pengguna.id).maybeSingle();
    if(siswa==null)return [];
    final rows=await db.from('pelanggaran_bk')
      .select('tanggal,jenis,poin,keterangan')
      .eq('siswa_id',siswa['id']).order('tanggal',ascending:false);
    return List<Map<String,dynamic>>.from(rows);
  }
  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Riwayat Bimbingan Konseling')),
    body:FutureBuilder<List<Map<String,dynamic>>>(future:data,builder:(context,snapshot){
      if(snapshot.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
      if(snapshot.hasError)return const Center(child:Text('Data BK belum dapat dimuat.'));
      final rows=snapshot.data??[];
      if(rows.isEmpty)return const Center(child:Text('Tidak ada catatan BK untuk akun ini.'));
      return ListView.builder(itemCount:rows.length,itemBuilder:(context,index){
        final r=rows[index];
        return Card(child:ListTile(
          leading:const CircleAvatar(child:Icon(Icons.gavel)),
          title:Text(r['jenis'].toString()),
          subtitle:Text('${r['tanggal']} • ${r['poin']} poin\n${r['keterangan']??''}'),
          isThreeLine:true,
        ));
      });
    }),
  );
}
