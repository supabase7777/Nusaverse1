import 'package:flutter/material.dart';
import 'app_session.dart';
import 'masuk_page.dart';
import 'kemerdekaan_ep1_page.dart';
import 'kemerdekaan_ep2_page.dart';
import 'kemerdekaan_ep3_page.dart';
import 'kemerdekaan_ep4_page.dart';
import 'kemerdekaan_ep5_page.dart';

class KemerdekaanPage extends StatefulWidget {
  const KemerdekaanPage({super.key});
  static const String logoAsset = 'assets/logo.png';
  static const String coverAsset = 'assets/kemerdekaan.png';
  static const String canonTitle = 'Kemerdekaan Indonesia';
  @override
  State<KemerdekaanPage> createState() => _KemerdekaanPageState();
}

class _KemerdekaanPageState extends State<KemerdekaanPage> {
  Set<int> get _readEps => AppData.readSets.value['Kemerdekaan Indonesia'] ?? {};

  void _toggleFavorit() {
    if (!AppSession.loggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Login dulu untuk menambahkan favorit")),
      );
      Navigator.push(context, MaterialPageRoute(builder: (_) => const MasukPage()));
      return;
    }
    final current = AppData.favorites.value;
    final next = {...current};
    final isFav = next.contains(KemerdekaanPage.canonTitle);
    if (isFav) {
      next.remove(KemerdekaanPage.canonTitle);
      AppData.favorites.value = next;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Dihapus dari Favorit")));
    } else {
      next.add(KemerdekaanPage.canonTitle);
      AppData.favorites.value = next;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Ditambahkan ke Favorit")));
    }
  }

  void _openEpisode(Widget page) {
    if (AppSession.loggedIn) HistoryService.add(KemerdekaanPage.canonTitle, totalEpisodes: 5);
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (ctx, anim1, anim2) => page,
        transitionsBuilder: (_, anim, __, child) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lineColor = Colors.black.withAlpha(115);
    const chipBlue = Color(0xFFB8D4E6);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 6),
            Image.asset(KemerdekaanPage.logoAsset, height: 72, fit: BoxFit.contain),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 4),
              child: Row(children: [
                InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(999),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.arrow_back_ios_new, size: 22),
                  ),
                ),
              ]),
            ),
            Container(height: 1, width: double.infinity, color: lineColor),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Kemerdekaan Indonesia', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 2),
                    Text('KalengKun', style: TextStyle(fontSize: 12, color: Colors.black.withAlpha(140))),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Hero(
                          tag: KemerdekaanPage.canonTitle,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(KemerdekaanPage.coverAsset, width: 104, height: 124, fit: BoxFit.cover,
                            errorBuilder: (context, error, stack) => Container(width: 104, height: 124, color: const Color(0xFFB8D4E6),
                              child: const Icon(Icons.image_not_supported, size: 40)),
                          ),
                        ),
                      ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text('17 Agustus 1945 bukan sekadar tanggal. Di balik proklamasi tersimpan perjuangan, pengorbanan, dan keberanian luar biasa dari para pejuang kemerdekaan Indonesia.',
                            style: TextStyle(fontSize: 12, height: 1.25, color: Colors.black.withAlpha(190))),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10, runSpacing: 10,
                      children: const [
                        _GenreChip(label: 'Sejarah', icon: Icons.account_balance_outlined),
                        _GenreChip(label: 'Perjuangan', icon: Icons.shield_outlined),
                        _GenreChip(label: 'Edukasi', icon: Icons.school_outlined),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ValueListenableBuilder<Set<String>>(
                      valueListenable: AppData.favorites,
                      builder: (context, favs, _) {
                        final isFav = favs.contains(KemerdekaanPage.canonTitle);
                        return SizedBox(
                          height: 34,
                          child: OutlinedButton.icon(
                            onPressed: _toggleFavorit,
                            icon: Icon(isFav ? Icons.favorite : Icons.add, size: 18),
                            label: Text(isFav ? 'Hapus dari Favorit' : 'Tambahkan ke Favorit',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: chipBlue,
                              foregroundColor: Colors.black,
                              side: BorderSide(color: lineColor),
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Container(height: 1, width: double.infinity, color: lineColor),
                    const SizedBox(height: 12),

                    _EpisodeRow(
                      title: 'Episode 1',
                      date: '17 Agt 2023',
                      likes: 0,
                      onTap: () => _openEpisode(const KemerdekaanEp1Page()),
                      isRead: _readEps.contains(1),
                    ),
                    const SizedBox(height: 10),
                    _EpisodeRow(
                      title: 'Episode 2',
                      date: '20 Agt 2023',
                      likes: 0,
                      onTap: () => _openEpisode(const KemerdekaanEp2Page()),
                      isRead: _readEps.contains(2),
                    ),
                    const SizedBox(height: 10),
                    _EpisodeRow(
                      title: 'Episode 3',
                      date: '25 Agt 2023',
                      likes: 0,
                      onTap: () => _openEpisode(const KemerdekaanEp3Page()),
                      isRead: _readEps.contains(3),
                    ),
                    const SizedBox(height: 10),
                    _EpisodeRow(
                      title: 'Episode 4',
                      date: '1 Sep 2023',
                      likes: 0,
                      onTap: () => _openEpisode(const KemerdekaanEp4Page()),
                      isRead: _readEps.contains(4),
                    ),
                    const SizedBox(height: 10),
                    _EpisodeRow(
                      title: 'Episode 5',
                      date: '8 Sep 2023',
                      likes: 0,
                      onTap: () => _openEpisode(const KemerdekaanEp5Page()),
                      isRead: _readEps.contains(5),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GenreChip extends StatelessWidget {
  final String label;
  final IconData icon;
  const _GenreChip({required this.label, required this.icon});
  @override
  Widget build(BuildContext context) {
    final lineColor = Colors.black.withAlpha(115);
    const chipBlue = Color(0xFFB8D4E6);
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: chipBlue, borderRadius: BorderRadius.circular(999), border: Border.all(color: lineColor)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}

class _EpisodeRow extends StatelessWidget {
  final String title;
  final String date;
  final int likes;
  final VoidCallback onTap;
  final bool isRead;
  const _EpisodeRow({required this.title, required this.date, required this.likes, required this.onTap, this.isRead = false});
  @override
  Widget build(BuildContext context) {
    final lineColor = isRead ? const Color(0xFF5AABCF) : Colors.black.withAlpha(115);
    final bgColor = isRead ? const Color(0xFFDFF3FF) : Colors.transparent;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: bgColor,
            border: Border.all(color: lineColor),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(children: [
            if (isRead) ...[ const Icon(Icons.check_circle_rounded, size: 14, color: Color(0xFF5AABCF)), const SizedBox(width: 6)],
            Expanded(child: Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: isRead ? const Color(0xFF3A7F9F) : Colors.black87))),
            Text(date, style: TextStyle(fontSize: 11, color: Colors.black.withAlpha(140))),
            const SizedBox(width: 16),
            Icon(Icons.favorite_border, size: 16, color: Colors.black.withAlpha(140)),
            const SizedBox(width: 6),
            Text('$likes', style: TextStyle(fontSize: 11, color: Colors.black.withAlpha(140))),
          ]),
        ),
      ),
    );
  }
}

