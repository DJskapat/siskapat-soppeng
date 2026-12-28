import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/pengguna.dart';

const _kode = ['H', 'B', 'A', 'S', 'I'];
const _labelKode = {'H':'Hadir', 'B':'Bolos', 'A':'Alpa', 'S':'Sakit', 'I':'Izin'};

class HalamanKehadiranGuru extends StatefulWidget {
  final Pengguna pengguna;
  const HalamanKehadiranGuru({super.key, required this.pengguna});
  @override
  State<HalamanKehadiranGuru> createState() => _HalamanKehadiranGuruState();
}

class _HalamanKehadiranGuruState extends State<HalamanKehadiranGuru> {
  DateTime tanggal = DateTime.now();
  String jam = '1-2';
  bool sibuk = false;
  late Future<List<Map<String,dynamic>>> siswaFuture;
  final Map<String,String> status = {};
  final Map<String,String> catatan = {};

  @override
  void initState() { super.initState(); siswaFuture = _muatSiswa(); }

  Future<List<Map<String,dynamic>>> _muatSiswa() async {
    final kelasId = widget.pengguna.kelasId;
    if (kelasId == null || kelasId.isEmpty) return [];
    final rows = await Supabase.instance.client.from('siswa')
      .select('id,nama,nis,status').eq('kelas_id', kelasId).eq('status','aktif').order('nama');
    for (final row in rows) { status.putIfAbsent(row['id'].toString(), () => 'H'); }
    return List<Map<String,dynamic>>.from(rows);
  }

  Future<void> _simpan(List<Map<String,dynamic>> siswa) async {
    if (siswa.isEmpty) return;
    setState(() => sibuk = true);
    try {
      final rows = siswa.map((s) => {
        'guru_id': widget.pengguna.id,
        'kelas_id': widget.pengguna.kelasId,
        'siswa_id': s['id'],
        'tanggal': DateFormat('yyyy-MM-dd').format(tanggal),
        'jam_mengajar': jam,
        'kode': status[s['id'].toString()] ?? 'H',
        'keterangan': catatan[s['id'].toString()]?.trim().isEmpty == true ? null : catatan[s['id'].toString()]?.trim(),
      }).toList();
      await Supabase.instance.client.from('kehadiran_siswa').upsert(rows,
        onConflict: 'kelas_id,siswa_id,tanggal,jam_mengajar');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kehadiran siswa berhasil disimpan.')));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menyimpan. Periksa penugasan kelas dan hak akses akun.')));
    } finally { if (mounted) setState(() => sibuk = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Kehadiran Siswa')),
    body: FutureBuilder<List<Map<String,dynamic>>>(
      future: siswaFuture,
      builder: (context,snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child:CircularProgressIndicator());
        if (snapshot.hasError) return const Center(child:Text('Data siswa gagal dimuat.'));
        final siswa = snapshot.data ?? [];
        if (widget.pengguna.kelasId == null) return const Center(child:Text('Akun guru belum diberi penugasan kelas.'));
        if (siswa.isEmpty) return const Center(child:Text('Belum ada siswa aktif pada kelas ini.'));
        return Column(children: [
          Padding(padding: const EdgeInsets.all(12), child: Row(children: [
            Expanded(child: OutlinedButton.icon(icon:const Icon(Icons.calendar_month), label:Text(DateFormat('dd MMM yyyy','id_ID').format(tanggal)),
              onPressed:() async { final v=await showDatePicker(context:context,initialDate:tanggal,firstDate:DateTime(2020),lastDate:DateTime(2100)); if(v!=null)setState(()=>tanggal=v); })),
            const SizedBox(width:8),
            Expanded(child: DropdownButtonFormField<String>(initialValue:jam,decoration:const InputDecoration(labelText:'Jam'),
              items:const ['1-2','3-4','5-6','7-8','9-10'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),
              onChanged:(v)=>setState(()=>jam=v??jam))),
          ])),
          Expanded(child: ListView.builder(itemCount:siswa.length,itemBuilder:(context,index) {
            final s=siswa[index]; final id=s['id'].toString();
            return Card(margin:const EdgeInsets.symmetric(horizontal:12,vertical:5),child:Padding(
              padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text(s['nama']?.toString()??'-',style:const TextStyle(fontWeight:FontWeight.bold)),
                Text('NIS: ${s['nis']??'-'}',style:Theme.of(context).textTheme.bodySmall),
                Wrap(spacing:6,children:_kode.map((k)=>ChoiceChip(label:Text('$k • ${_labelKode[k]}'),
                  selected:(status[id]??'H')==k,onSelected:(_)=>setState(()=>status[id]=k))).toList()),
                TextField(decoration:const InputDecoration(isDense:true,labelText:'Keterangan (opsional)'),
                  onChanged:(v)=>catatan[id]=v),
              ]),
            ));
          })),
          SafeArea(child:Padding(padding:const EdgeInsets.all(12),child:SizedBox(width:double.infinity,
            child:FilledButton(onPressed:sibuk?null:()=>_simpan(siswa),
              child:sibuk?const CircularProgressIndicator():const Text('Simpan Kehadiran'))))),
        ]);
      },
    ),
  );
}

class HalamanJurnalGuru extends StatefulWidget {
  final Pengguna pengguna;
  const HalamanJurnalGuru({super.key,required this.pengguna});
  @override
  State<HalamanJurnalGuru> createState()=>_HalamanJurnalGuruState();
}

class _HalamanJurnalGuruState extends State<HalamanJurnalGuru> {
  DateTime tanggal=DateTime.now();
  String jam='1-2';
  final materi=TextEditingController();
  final modul=TextEditingController();
  bool sibuk=false;

  @override
  void dispose(){materi.dispose();modul.dispose();super.dispose();}

  Future<void> _simpan() async {
    if(widget.pengguna.kelasId==null || materi.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Pastikan kelas ditetapkan dan materi diisi.'))); return;
    }
    setState(()=>sibuk=true);
    try {
      final db=Supabase.instance.client;
      final date=DateFormat('yyyy-MM-dd').format(tanggal);
      final entries=await db.from('kehadiran_siswa').select('kode')
        .eq('guru_id',widget.pengguna.id).eq('kelas_id',widget.pengguna.kelasId!)
        .eq('tanggal',date).eq('jam_mengajar',jam);
      final active=await db.from('siswa').select('id')
        .eq('kelas_id',widget.pengguna.kelasId!).eq('status','aktif');
      final hadir=entries.where((e)=>e['kode']=='H').length;
      await db.from('jurnal_mengajar').insert({
        'guru_id':widget.pengguna.id,'kelas_id':widget.pengguna.kelasId,
        'tanggal':date,'jam_mengajar':jam,'materi':materi.text.trim(),
        'nomor_modul_ajar':modul.text.trim().isEmpty?null:modul.text.trim(),
        'total_hadir':hadir,'total_siswa_aktif':active.length,
      });
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Jurnal mengajar tersimpan.')));
    } catch (_) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Gagal menyimpan jurnal. Pastikan presensi kelas sudah tersedia.')));
    } finally {if(mounted)setState(()=>sibuk=false);}
  }

  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Jurnal Mengajar')),
    body:ListView(padding:const EdgeInsets.all(16),children:[
      ListTile(title:const Text('Tanggal'),subtitle:Text(DateFormat('EEEE, dd MMMM yyyy','id_ID').format(tanggal)),
        trailing:const Icon(Icons.calendar_month),onTap:()async{final v=await showDatePicker(context:context,initialDate:tanggal,firstDate:DateTime(2020),lastDate:DateTime(2100));if(v!=null)setState(()=>tanggal=v);}),
      DropdownButtonFormField<String>(initialValue:jam,decoration:const InputDecoration(labelText:'Jam Mengajar'),
        items:const ['1-2','3-4','5-6','7-8','9-10'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),
        onChanged:(v)=>setState(()=>jam=v??jam)),
      const SizedBox(height:12),
      TextField(controller:materi,maxLines:4,decoration:const InputDecoration(labelText:'Materi / Tujuan Pembelajaran')),
      const SizedBox(height:12),
      TextField(controller:modul,decoration:const InputDecoration(labelText:'Nomor Modul Ajar (opsional)')),
      const SizedBox(height:20),
      FilledButton(onPressed:sibuk?null:_simpan,child:sibuk?const CircularProgressIndicator():const Text('Simpan Jurnal')),
    ]),
  );
}
