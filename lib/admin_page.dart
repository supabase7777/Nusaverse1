import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'app_session.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});
  static const String adminEmail = 'admin@nusaverse.com';
  static const Color primary = Color(0xFF2D6A8F);
  static const Color accent  = Color(0xFF8FB7D1);
  static const Color bg      = Color(0xFFF0F4F8);
  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  bool _loading = true;
  List<Map<String,dynamic>> _users=[], _comics=[], _submissions=[];
  Map<String,dynamic> _stats={};

  @override
  void initState() { super.initState(); _tabCtrl=TabController(length:4,vsync:this); _loadAll(); }
  @override
  void dispose() { _tabCtrl.dispose(); super.dispose(); }

  Future<void> _loadAll() async {
    setState(()=>_loading=true);
    try {
      final u=await supabase.from('users').select('id,name,email,created_at').order('created_at',ascending:false);
      final c=await supabase.from('comics').select('id,title,genre,view_count,is_published,cover_asset,synopsis').order('view_count',ascending:false);
      final s=await supabase.from('submitted_comics').select('id,title,genre,synopsis,status,created_at').order('created_at',ascending:false);
      final h=await supabase.from('history').select('id');
      final l=await supabase.from('likes').select('id');
      final cm=await supabase.from('comments').select('id');
      setState((){
        _users=List<Map<String,dynamic>>.from(u as List);
        _comics=List<Map<String,dynamic>>.from(c as List);
        _submissions=List<Map<String,dynamic>>.from(s as List);
        _stats={'users':_users.length,'comics':_comics.length,'reads':(h as List).length,
          'likes':(l as List).length,'comments':(cm as List).length,
          'pending':(s as List).where((x)=>x['status']=='pending').length};
        _loading=false;
      });
    } catch(e) { setState(()=>_loading=false); _snack('Error: $e'); }
  }

  void _snack(String msg) {
    if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(msg)));
  }

  Future<bool> _confirm(String msg) async =>
    await showDialog<bool>(context:context, builder:(_)=>AlertDialog(
      title:const Text('Konfirmasi'), content:Text(msg),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(context,false),child:const Text('Batal')),
        TextButton(onPressed:()=>Navigator.pop(context,true),child:const Text('Ya',style:TextStyle(color:Colors.red))),
      ])) ?? false;

  Future<void> _showAddComicDialog() async {
    final titleC=TextEditingController(), synopsisC=TextEditingController();
    String genre='Drama';
    XFile? coverFile;
    final episodes = <_EpEntry>[];
    bool uploading=false;

    await showDialog(context:context, barrierDismissible:false, builder:(ctx)=>StatefulBuilder(
      builder:(ctx,setS)=>AlertDialog(
        title:const Text('Tambah Komik Baru',style:TextStyle(fontWeight:FontWeight.w800)),
        content:SizedBox(width:double.maxFinite, child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
          // Cover
          GestureDetector(
            onTap:() async {
              final f=await ImagePicker().pickImage(source:ImageSource.gallery);
              if(f!=null) setS(()=>coverFile=f);
            },
            child:Container(height:120,decoration:BoxDecoration(
              color:AdminPage.accent.withAlpha(40),borderRadius:BorderRadius.circular(12),
              border:Border.all(color:AdminPage.accent)),
              child:coverFile==null
                ? const Column(mainAxisAlignment:MainAxisAlignment.center,children:[
                    Icon(Icons.add_photo_alternate_rounded,size:40,color:AdminPage.primary),
                    SizedBox(height:6),Text('Tap untuk upload cover',style:TextStyle(color:AdminPage.primary,fontSize:12))])
                : ClipRRect(borderRadius:BorderRadius.circular(11),
                    child:Image.file(File(coverFile!.path),fit:BoxFit.cover,width:double.infinity))),
          ),
          const SizedBox(height:12),
          TextField(controller:titleC,decoration:const InputDecoration(labelText:'Judul Komik',border:OutlineInputBorder())),
          const SizedBox(height:10),
          DropdownButtonFormField<String>(value:genre,
            decoration:const InputDecoration(labelText:'Genre',border:OutlineInputBorder()),
            items:['Drama','Aksi','Fantasi','Komedi','Romance']
              .map((g)=>DropdownMenuItem(value:g,child:Text(g))).toList(),
            onChanged:(v)=>setS(()=>genre=v!)),
          const SizedBox(height:10),
          TextField(controller:synopsisC,decoration:const InputDecoration(labelText:'Sinopsis',border:OutlineInputBorder()),maxLines:3),
          const SizedBox(height:16),
          // Episodes
          Row(children:[
            const Text('Episode',style:TextStyle(fontWeight:FontWeight.w800,fontSize:15)),
            const Spacer(),
            TextButton.icon(
              onPressed:() async {
                final f=await ImagePicker().pickImage(source:ImageSource.gallery);
                if(f!=null) setS(()=>episodes.add(_EpEntry(episodes.length+1,f)));
              },
              icon:const Icon(Icons.add,size:18),label:const Text('Tambah')),
          ]),
          if(episodes.isEmpty)
            const Padding(padding:EdgeInsets.symmetric(vertical:8),
              child:Text('Belum ada episode',style:TextStyle(color:Colors.black45,fontSize:12))),
          ...episodes.map((e)=>ListTile(
            dense:true,
            leading:ClipRRect(borderRadius:BorderRadius.circular(6),
              child:Image.file(File(e.file.path),width:40,height:40,fit:BoxFit.cover)),
            title:Text('Episode ${e.num}',style:const TextStyle(fontWeight:FontWeight.w600)),
            subtitle:Text(e.file.name,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:10)),
            trailing:IconButton(icon:const Icon(Icons.close,size:16,color:Colors.red),
              onPressed:()=>setS((){episodes.removeWhere((x)=>x.num==e.num);
                for(var i=0;i<episodes.length;i++) episodes[i]=_EpEntry(i+1,episodes[i].file);})),
          )),
          if(uploading) const Padding(padding:EdgeInsets.only(top:12),child:LinearProgressIndicator()),
        ]))),
        actions:[
          TextButton(onPressed:uploading?null:()=>Navigator.pop(ctx),child:const Text('Batal')),
          ElevatedButton(
            style:ElevatedButton.styleFrom(backgroundColor:AdminPage.primary,foregroundColor:Colors.white),
            onPressed:uploading?null:() async {
              if(titleC.text.isEmpty){_snack('Judul wajib diisi');return;}
              if(coverFile==null){_snack('Cover wajib diupload');return;}
              setS(()=>uploading=true);
              try {
                // Upload cover
                final coverBytes=await File(coverFile!.path).readAsBytes();
                final coverExt=coverFile!.path.split('.').last;
                final coverPath='covers/${titleC.text.trim().replaceAll(' ','_')}_cover.$coverExt';
                await supabase.storage.from('covers').uploadBinary(coverPath,coverBytes);
                final coverUrl=supabase.storage.from('covers').getPublicUrl(coverPath);

                // Insert komik
                final slug=titleC.text.trim().replaceAll(' ','_').toLowerCase();
                await supabase.from('comics').insert({
                  'title':titleC.text.trim(),
                  'genre':genre,
                  'synopsis':synopsisC.text.trim(),
                  'cover_asset':coverUrl,
                  'is_published':true,
                  'view_count':0,
                });

                // Upload episodes
                for(final ep in episodes) {
                  final epBytes=await File(ep.file.path).readAsBytes();
                  final epExt=ep.file.path.split('.').last;
                  final epPath='episodes/${slug}_ep${ep.num}.$epExt';
                  await supabase.storage.from('episodes').uploadBinary(epPath,epBytes);
                }

                _snack('Komik berhasil ditambahkan!');
                if(ctx.mounted) Navigator.pop(ctx);
                _loadAll();
              } catch(e) { setS(()=>uploading=false); _snack('Gagal upload: $e'); }
            },
            child:const Text('Upload & Simpan')),
        ],
      )));
    titleC.dispose(); synopsisC.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:AdminPage.bg,
      appBar:AppBar(
        title:const Text('Dashboard Admin',style:TextStyle(fontWeight:FontWeight.w800,fontSize:18)),
        backgroundColor:AdminPage.primary, foregroundColor:Colors.white, elevation:0,
        actions:[IconButton(icon:const Icon(Icons.refresh_rounded),onPressed:_loadAll)],
        bottom:TabBar(controller:_tabCtrl,
          indicatorColor:Colors.white, indicatorWeight:3,
          labelColor:Colors.white, unselectedLabelColor:Colors.white60,
          labelStyle:const TextStyle(fontWeight:FontWeight.w700,fontSize:12),
          tabs:const[
            Tab(icon:Icon(Icons.bar_chart_rounded,size:18),text:'Overview'),
            Tab(icon:Icon(Icons.people_alt_rounded,size:18),text:'Users'),
            Tab(icon:Icon(Icons.menu_book_rounded,size:18),text:'Komik'),
            Tab(icon:Icon(Icons.inbox_rounded,size:18),text:'Submisi'),
          ]),
      ),
      body:_loading ? const Center(child:CircularProgressIndicator())
        : TabBarView(controller:_tabCtrl,children:[
          _OverviewTab(stats:_stats,comics:_comics),
          _UsersTab(users:_users,onDelete:(id) async { if(await _confirm('Hapus user?')) { await supabase.from('users').delete().eq('id',id); _loadAll(); }}),
          _ComicsTab(comics:_comics,
            onToggle:(id,cur) async { await supabase.from('comics').update({'is_published':!cur}).eq('id',id); _loadAll(); },
            onDelete:(id) async { if(await _confirm('Hapus komik?')) { await supabase.from('comics').delete().eq('id',id); _loadAll(); }},
            onAdd:_showAddComicDialog),
          _SubmissionsTab(subs:_submissions,
            onUpdate:(id,status) async { await supabase.from('submitted_comics').update({'status':status}).eq('id',id); _loadAll(); }),
        ]),
    );
  }
}

class _EpEntry {
  final int num; final XFile file;
  _EpEntry(this.num,this.file);
}

// ─── OVERVIEW ────────────────────────────────────────────────────────────────
class _OverviewTab extends StatelessWidget {
  final Map<String,dynamic> stats; final List<Map<String,dynamic>> comics;
  const _OverviewTab({required this.stats,required this.comics});
  @override
  Widget build(BuildContext context) {
    final cards=[
      (Icons.people_alt_rounded,'Total Users',stats['users'],const Color(0xFF5B8FBF)),
      (Icons.menu_book_rounded,'Total Komik',stats['comics'],const Color(0xFF6BAF8F)),
      (Icons.visibility_rounded,'Total Reads',stats['reads'],const Color(0xFFBF8F5B)),
      (Icons.favorite_rounded,'Total Likes',stats['likes'],const Color(0xFFBF5B7A)),
      (Icons.chat_bubble_rounded,'Komentar',stats['comments'],const Color(0xFF8F5BBF)),
      (Icons.pending_actions_rounded,'Pending',stats['pending'],const Color(0xFFBF7A3D)),
    ];
    return SingleChildScrollView(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Ringkasan',style:TextStyle(fontWeight:FontWeight.w900,fontSize:18)),
      const SizedBox(height:12),
      GridView.count(crossAxisCount:2,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),
        mainAxisSpacing:12,crossAxisSpacing:12,childAspectRatio:1.7,
        children:cards.map((c)=>Container(
          decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16),
            boxShadow:[BoxShadow(color:c.$4.withAlpha(40),blurRadius:8,offset:const Offset(0,4))]),
          padding:const EdgeInsets.all(14),
          child:Row(children:[
            Container(width:44,height:44,
              decoration:BoxDecoration(color:c.$4.withAlpha(30),borderRadius:BorderRadius.circular(12)),
              child:Icon(c.$1,color:c.$4,size:24)),
            const SizedBox(width:10),
            Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[
              Text('${c.$3}',style:TextStyle(fontWeight:FontWeight.w900,fontSize:22,color:c.$4)),
              Text(c.$2,style:const TextStyle(fontSize:10,color:Colors.black54)),
            ]),
          ]),
        )).toList()),
      const SizedBox(height:20),
      const Text('Komik Terpopuler',style:TextStyle(fontWeight:FontWeight.w900,fontSize:18)),
      const SizedBox(height:12),
      ...comics.take(5).map((c)=>Container(
        margin:const EdgeInsets.only(bottom:10),
        padding:const EdgeInsets.all(14),
        decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(14),
          boxShadow:[BoxShadow(color:Colors.black.withAlpha(15),blurRadius:6,offset:const Offset(0,3))]),
        child:Row(children:[
          Container(width:40,height:40,
            decoration:BoxDecoration(color:AdminPage.accent.withAlpha(60),borderRadius:BorderRadius.circular(10)),
            child:const Icon(Icons.menu_book_rounded,color:AdminPage.primary,size:22)),
          const SizedBox(width:12),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(c['title'] as String? ?? '-',style:const TextStyle(fontWeight:FontWeight.w700,fontSize:14)),
            Text(c['genre'] as String? ?? '-',style:const TextStyle(fontSize:12,color:Colors.black54)),
          ])),
          Row(children:[const Icon(Icons.visibility_rounded,size:14,color:Colors.black45),const SizedBox(width:4),
            Text('${c['view_count']}',style:const TextStyle(fontWeight:FontWeight.w700,fontSize:13))]),
        ]),
      )),
    ]));
  }
}

// ─── USERS ───────────────────────────────────────────────────────────────────
class _UsersTab extends StatelessWidget {
  final List<Map<String,dynamic>> users; final void Function(String) onDelete;
  const _UsersTab({required this.users,required this.onDelete});
  @override
  Widget build(BuildContext context) {
    if(users.isEmpty) return const Center(child:Text('Belum ada user'));
    return ListView.builder(padding:const EdgeInsets.all(16),itemCount:users.length,
      itemBuilder:(ctx,i){
        final u=users[i]; final date=(u['created_at'] as String?)?.substring(0,10)??'-';
        final isAdmin=u['email']==AdminPage.adminEmail;
        return Container(margin:const EdgeInsets.only(bottom:10),
          decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(14),
            boxShadow:[BoxShadow(color:Colors.black.withAlpha(12),blurRadius:6,offset:const Offset(0,3))]),
          child:ListTile(contentPadding:const EdgeInsets.symmetric(horizontal:16,vertical:6),
            leading:CircleAvatar(backgroundColor:isAdmin?AdminPage.primary:AdminPage.accent,
              child:Text((u['name'] as String? ?? '?')[0].toUpperCase(),
                style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800))),
            title:Row(children:[
              Text(u['name'] as String? ?? '-',style:const TextStyle(fontWeight:FontWeight.w700)),
              if(isAdmin)...[const SizedBox(width:6),Container(padding:const EdgeInsets.symmetric(horizontal:6,vertical:2),
                decoration:BoxDecoration(color:AdminPage.primary.withAlpha(20),borderRadius:BorderRadius.circular(999)),
                child:const Text('Admin',style:TextStyle(fontSize:10,color:AdminPage.primary,fontWeight:FontWeight.w700)))],
            ]),
            subtitle:Text('${u['email']}\nDaftar: $date',style:const TextStyle(fontSize:12)),
            isThreeLine:true,
            trailing:!isAdmin?IconButton(icon:const Icon(Icons.delete_outline_rounded,color:Colors.redAccent),
              onPressed:()=>onDelete(u['id'] as String)):null));
      });
  }
}

// ─── COMICS ──────────────────────────────────────────────────────────────────
class _ComicsTab extends StatelessWidget {
  final List<Map<String,dynamic>> comics;
  final void Function(String,bool) onToggle;
  final void Function(String) onDelete;
  final VoidCallback onAdd;
  const _ComicsTab({required this.comics,required this.onToggle,required this.onDelete,required this.onAdd});
  @override
  Widget build(BuildContext context) {
    return Stack(children:[
      comics.isEmpty ? const Center(child:Text('Belum ada komik'))
        : ListView.builder(padding:const EdgeInsets.fromLTRB(16,16,16,80),itemCount:comics.length,
          itemBuilder:(ctx,i){
            final c=comics[i]; final published=c['is_published'] as bool? ?? true;
            return Container(margin:const EdgeInsets.only(bottom:10),
              decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(14),
                boxShadow:[BoxShadow(color:Colors.black.withAlpha(12),blurRadius:6,offset:const Offset(0,3))]),
              child:Padding(padding:const EdgeInsets.all(14),
                child:Row(children:[
                  Container(width:48,height:48,
                    decoration:BoxDecoration(
                      color:published?AdminPage.accent.withAlpha(60):Colors.grey.withAlpha(40),
                      borderRadius:BorderRadius.circular(12)),
                    child:Icon(Icons.menu_book_rounded,color:published?AdminPage.primary:Colors.grey,size:26)),
                  const SizedBox(width:12),
                  Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                    Text(c['title'] as String? ?? '-',style:const TextStyle(fontWeight:FontWeight.w700,fontSize:14)),
                    const SizedBox(height:2),
                    Row(children:[
                      Container(padding:const EdgeInsets.symmetric(horizontal:6,vertical:2),
                        decoration:BoxDecoration(color:AdminPage.accent.withAlpha(40),borderRadius:BorderRadius.circular(999)),
                        child:Text(c['genre'] as String? ?? '-',style:const TextStyle(fontSize:11,color:AdminPage.primary,fontWeight:FontWeight.w600))),
                      const SizedBox(width:8),
                      const Icon(Icons.visibility_rounded,size:12,color:Colors.black45),
                      const SizedBox(width:3),
                      Text('${c['view_count']}',style:const TextStyle(fontSize:12,color:Colors.black54)),
                    ]),
                  ])),
                  Column(children:[
                    Switch(value:published,activeThumbColor:AdminPage.primary,
                      onChanged:(_)=>onToggle(c['id'] as String,published)),
                    Text(published?'Publik':'Hidden',
                      style:TextStyle(fontSize:10,color:published?AdminPage.primary:Colors.grey)),
                  ]),
                  IconButton(icon:const Icon(Icons.delete_outline_rounded,color:Colors.redAccent,size:20),
                    onPressed:()=>onDelete(c['id'] as String)),
                ])));
          }),
      Positioned(bottom:16,right:16,
        child:FloatingActionButton.extended(onPressed:onAdd,
          backgroundColor:AdminPage.primary,foregroundColor:Colors.white,
          icon:const Icon(Icons.add_rounded),
          label:const Text('Tambah Komik',style:TextStyle(fontWeight:FontWeight.w700)))),
    ]);
  }
}

// ─── SUBMISSIONS ─────────────────────────────────────────────────────────────
class _SubmissionsTab extends StatelessWidget {
  final List<Map<String,dynamic>> subs; final void Function(String,String) onUpdate;
  const _SubmissionsTab({required this.subs,required this.onUpdate});
  @override
  Widget build(BuildContext context) {
    if(subs.isEmpty) return const Center(child:Text('Belum ada submisi'));
    return ListView.builder(padding:const EdgeInsets.all(16),itemCount:subs.length,
      itemBuilder:(ctx,i){
        final s=subs[i]; final status=s['status'] as String? ?? 'pending';
        final date=(s['created_at'] as String?)?.substring(0,10)??'-';
        final sc=status=='approved'?Colors.green:status=='rejected'?Colors.red:Colors.orange;
        return Container(margin:const EdgeInsets.only(bottom:12),
          decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(14),
            boxShadow:[BoxShadow(color:Colors.black.withAlpha(12),blurRadius:6,offset:const Offset(0,3))]),
          child:Padding(padding:const EdgeInsets.all(16),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Row(children:[
                Expanded(child:Text(s['title'] as String? ?? '-',
                  style:const TextStyle(fontWeight:FontWeight.w800,fontSize:15))),
                Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:4),
                  decoration:BoxDecoration(color:sc.withAlpha(30),borderRadius:BorderRadius.circular(999),
                    border:Border.all(color:sc)),
                  child:Text(status,style:TextStyle(color:sc,fontSize:12,fontWeight:FontWeight.w700))),
              ]),
              const SizedBox(height:6),
              Text('Genre: ${s['genre']??'-'} • $date',style:const TextStyle(fontSize:12,color:Colors.black54)),
              if((s['synopsis']??'').isNotEmpty)...[const SizedBox(height:6),
                Text(s['synopsis'] as String,style:const TextStyle(fontSize:12),maxLines:2,overflow:TextOverflow.ellipsis)],
              if(status=='pending')...[const SizedBox(height:12),
                Row(children:[
                  Expanded(child:OutlinedButton(onPressed:()=>onUpdate(s['id'] as String,'rejected'),
                    style:OutlinedButton.styleFrom(foregroundColor:Colors.red,side:const BorderSide(color:Colors.red)),
                    child:const Text('Tolak'))),
                  const SizedBox(width:8),
                  Expanded(child:ElevatedButton(onPressed:()=>onUpdate(s['id'] as String,'approved'),
                    style:ElevatedButton.styleFrom(backgroundColor:AdminPage.primary,foregroundColor:Colors.white),
                    child:const Text('Terima'))),
                ])],
            ])));
      });
  }
}
