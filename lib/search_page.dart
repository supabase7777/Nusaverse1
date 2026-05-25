import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'bottom_nav_custom.dart';
import 'homepage.dart';
import 'perpus_page.dart';
import 'perpus_guest_page.dart';
import 'favorit_page.dart';
import 'favorit_guest_page.dart';
import 'account_page.dart';
import 'masuk_page.dart';
import 'sumpah_pemuda_page.dart';
import 'seven_wonders_page.dart';
import 'historia_page.dart';
import 'kemerdekaan_page.dart';
import 'raja_nusantara_page.dart';
import 'saga_majapahit_page.dart';

import 'app_session.dart';

class TrendingItem {
  final String title;
  final String asset;
  final String genre;
  final IconData icon;

  const TrendingItem({
    required this.title,
    required this.asset,
    required this.genre,
    required this.icon,
  });
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  int _navIndex = NavIndex.search;
  final TextEditingController _controller = TextEditingController();

  final List<TrendingItem> allComics = const [
    TrendingItem(
      title: "Kemerdekaan Indonesia",
      asset: "assets/kemerdekaan.png",
      genre: "Drama",
      icon: Icons.theater_comedy_outlined,
    ),
    TrendingItem(
      title: "7 Wonders",
      asset: "assets/7wonders.png",
      genre: "Drama",
      icon: Icons.theater_comedy_outlined,
    ),
    TrendingItem(
      title: "Historia Nusantara",
      asset: "assets/historia.png",
      genre: "Aksi",
      icon: Icons.flash_on_outlined,
    ),
    TrendingItem(
      title: "Kembali ke Sumpah Pemuda",
      asset: "assets/kembali.jpg",
      genre: "Fantasi",
      icon: Icons.auto_awesome_outlined,
    ),
    TrendingItem(
      title: "Raja Nusantara",
      asset: "assets/raja.jpg",
      genre: "Aksi",
      icon: Icons.flash_on_outlined,
    ),
    TrendingItem(
      title: "Saga of Majapahit",
      asset: "assets/saga.jpg",
      genre: "Aksi",
      icon: Icons.flash_on_outlined,
    ),
  ];

  final List<String> trendingTitles = const [
    "Kemerdekaan Indonesia",
    "7 Wonders",
    "Historia Nusantara",
    "Kembali ke Sumpah Pemuda",
    "Raja Nusantara",
  ];

  String _query = "";

  List<TrendingItem> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return const [];

    return allComics.where((item) {
      final title = item.title.toLowerCase();
      final genre = item.genre.toLowerCase();
      return title.contains(q) || genre.contains(q);
    }).toList();
  }

  TextStyle get _headline => GoogleFonts.poppins(
    fontSize: 26,
    fontWeight: FontWeight.w900,
    height: 1.05,
  );

  TextStyle get _sectionTitle =>
      GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w900);

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() => _query = _controller.text);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onNavTap(int i) {
    if (i == _navIndex) return;

    setState(() => _navIndex = i);

    if (i == NavIndex.home) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
      return;
    }

    if (i == NavIndex.perpus) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AppSession.loggedIn
              ? const PerpusPage()
              : const PerpusGuestPage(),
        ),
      );
      return;
    }

    if (i == NavIndex.favorit) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AppSession.loggedIn
              ? const FavoritPage()
              : const FavoritGuestPage(),
        ),
      );
      return;
    }

    if (i == NavIndex.profile) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              AppSession.loggedIn ? const AccountPage() : const MasukPage(),
        ),
      );
      return;
    }
  }

  // ===== helpers =====
  String _canonicalTitle(String title) {
    final t = title.replaceAll('\n', ' ').trim();
    return t.replaceAll(RegExp(r'\s+'), ' ');
  }


  void _openComic(TrendingItem item) {
    final key = _canonicalTitle(item.title).toLowerCase().trim();
    final Widget? page = switch (key) {
      'kembali ke sumpah pemuda' => const SumpahPemudaPage(),
      '7 wonders'               => const SevenWondersPage(),
      'historia nusantara'      => const HistoriaPage(),
      'kemerdekaan indonesia'   => const KemerdekaanPage(),
      'raja nusantara'          => const RajaNusantaraPage(),
      'saga of majapahit'       => const SagaMajapahitPage(),
      _                         => null,
    };
    if (page != null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim();
    final searching = q.isNotEmpty;
    final results = _filtered;

    final trendingList = allComics
        .where((e) => trendingTitles.contains(e.title))
        .toList();

    final list = searching ? results : trendingList;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3F7),
      bottomNavigationBar: BottomNavCustom(
        currentIndex: _navIndex,
        onTap: _onNavTap,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: Center(
                child: Image.asset(
                  "assets/logo.png",
                  height: 90,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Ketik sesuatu untuk\nmenemukan cerita seru",
                textAlign: TextAlign.center,
                style: _headline,
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Container(height: 2, color: Colors.black26),
            ),
            const SizedBox(height: 14),

            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.black87, width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, color: Colors.black87),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: const InputDecoration(
                          hintText: "Cari komik...",
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.only(bottom: 2),
                        ),
                      ),
                    ),
                    if (searching)
                      InkWell(
                        onTap: () {
                          _controller.clear();
                          FocusScope.of(context).unfocus();
                        },
                        borderRadius: BorderRadius.circular(999),
                        child: const Padding(
                          padding: EdgeInsets.all(6),
                          child: Icon(Icons.close_rounded, size: 18),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  searching ? "Hasil Pencarian" : "Pencarian Trending",
                  style: _sectionTitle,
                ),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: Builder(
                builder: (context) {
                  if (searching && results.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
                      child: Text(
                        "Tidak ditemukan.\nCoba kata lain ya.",
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.black54,
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
                    itemCount: list.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      return InkWell(
                        onTap: () => _openComic(list[i]),
                        borderRadius: BorderRadius.circular(14),
                        child: _TrendingRow(rank: i + 1, item: list[i]),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendingRow extends StatelessWidget {
  final int rank;
  final TrendingItem item;

  const _TrendingRow({required this.rank, required this.item});

  @override
  Widget build(BuildContext context) {
    final titleStyle = GoogleFonts.poppins(
      fontSize: 13,
      fontWeight: FontWeight.w900,
    );

    return Row(
      children: [
        SizedBox(
          width: 26,
          child: Text(
            "$rank",
            textAlign: TextAlign.left,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.black54, width: 1),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    item.asset,
                    width: 44,
                    height: 44,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: titleStyle,
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFBFEFFF),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.black26),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(item.icon, size: 14, color: Colors.black87),
                            const SizedBox(width: 6),
                            Text(
                              item.genre,
                              style: GoogleFonts.poppins(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          ),
      ],
    );
  }
}