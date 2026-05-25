import 'package:flutter/material.dart';

import 'episode1_page.dart';
import 'episode2_page.dart';
import 'episode3_page.dart';
import 'episode4_page.dart';

import 'app_session.dart';
import 'masuk_page.dart';

class SumpahPemudaPage extends StatefulWidget {
  const SumpahPemudaPage({super.key});

  static const String logoAsset = 'assets/logo.png';
  static const String coverAsset = 'assets/kembali.jpg';
  static const String canonTitle = 'Kembali ke Sumpah Pemuda';

  @override
  State<SumpahPemudaPage> createState() => _SumpahPemudaPageState();
}

class _SumpahPemudaPageState extends State<SumpahPemudaPage> {
  Set<int> get _readEps => AppData.readSets.value['Kembali ke Sumpah Pemuda'] ?? {};

  void _toggleFavorit() {
    if (!AppSession.loggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Login dulu untuk menambahkan favorit")),
      );
      Navigator.push(context, MaterialPageRoute(builder: (_) => const MasukPage()));
      return;
    }
    final next = {...AppData.favorites.value};
    final isFav = next.contains(SumpahPemudaPage.canonTitle);
    if (isFav) {
      next.remove(SumpahPemudaPage.canonTitle);
      AppData.favorites.value = next;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Dihapus dari Favorit")));
    } else {
      next.add(SumpahPemudaPage.canonTitle);
      AppData.favorites.value = next;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Ditambahkan ke Favorit")));
    }
  }

  void _openEpisode(Widget page) {
    if (AppSession.loggedIn) HistoryService.add(SumpahPemudaPage.canonTitle);
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (ctx, a1, a2) => page,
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
            Image.asset(SumpahPemudaPage.logoAsset, height: 72, fit: BoxFit.contain),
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
                    const Text('Kembali ke Sumpah Pemuda',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 2),
                    Text('KalengKun',
                        style: TextStyle(fontSize: 12, color: Colors.black.withAlpha(140))),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Hero(
                          tag: SumpahPemudaPage.canonTitle,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              SumpahPemudaPage.coverAsset,
                              width: 104,
                              height: 124,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Berangkat ke upacara Sumpah Pemuda hari itu seharusnya biasa-biasa saja. '
                            'Namun Rangga yang tidak waspada terserempet truk hingga pingsan. '
                            'Saat tersadar Rangga yang berubah menjadi seekor burung pipit dan berada di awal '
                            'abad 20 dimana Indonesia saat itu masih dijajah Belanda. '
                            'Bagaimana cara Rangga bisa kembali?',
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.25,
                              color: Colors.black.withAlpha(190),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _GenreChip(label: 'Drama', icon: Icons.theater_comedy_outlined),
                        _GenreChip(label: 'Fantasi', icon: Icons.auto_awesome_outlined),
                        _GenreChip(label: 'Komedi', icon: Icons.emoji_emotions_outlined),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ValueListenableBuilder<Set<String>>(
                      valueListenable: AppData.favorites,
                      builder: (context, favs, _) {
                        final isFav = favs.contains(SumpahPemudaPage.canonTitle);
                        return SizedBox(
                          height: 34,
                          child: OutlinedButton.icon(
                            onPressed: _toggleFavorit,
                            icon: Icon(isFav ? Icons.favorite : Icons.add, size: 18),
                            label: Text(
                              isFav ? 'Hapus dari Favorit' : 'Tambahkan ke Favorit',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: chipBlue,
                              foregroundColor: Colors.black,
                              side: BorderSide(color: lineColor),
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Container(height: 1, width: double.infinity, color: lineColor),
                    const SizedBox(height: 12),
                    _EpisodeRow(
                      title: 'Episode 1', date: '25 Mar 2019', likes: 0,
                      onTap: () => _openEpisode(const Episode1Page()),
                      isRead: _readEps.contains(1),
                    ),
                    const SizedBox(height: 10),
                    _EpisodeRow(
                      title: 'Episode 2', date: '16 Okt 2022', likes: 0,
                      onTap: () => _openEpisode(const Episode2Page()),
                      isRead: _readEps.contains(2),
                    ),
                    const SizedBox(height: 10),
                    _EpisodeRow(
                      title: 'Episode 3', date: '16 Okt 2022', likes: 0,
                      onTap: () => _openEpisode(const Episode3Page()),
                      isRead: _readEps.contains(3),
                    ),
                    const SizedBox(height: 10),
                    _EpisodeRow(
                      title: 'Episode 4', date: '16 Okt 2022', likes: 0,
                      onTap: () => _openEpisode(const Episode4Page()),
                      isRead: _readEps.contains(4),
                    ),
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
      decoration: BoxDecoration(
        color: chipBlue,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: lineColor),
      ),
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
