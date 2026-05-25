import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_session.dart';

import 'bottom_nav_custom.dart';
import 'homepage.dart';

import 'perpus_page.dart';
import 'perpus_guest_page.dart';

import 'favorit_guest_page.dart';

import 'search_page.dart';

import 'account_page.dart';
import 'masuk_page.dart';

import 'sumpah_pemuda_page.dart';
import 'seven_wonders_page.dart';
import 'historia_page.dart';
import 'kemerdekaan_page.dart';
import 'raja_nusantara_page.dart';
import 'saga_majapahit_page.dart';

class FavoritItem {
  final String title;
  final String asset;
  final String desc;

  const FavoritItem({
    required this.title,
    required this.asset,
    required this.desc,
  });
}

class FavoritPage extends StatefulWidget {
  const FavoritPage({super.key});

  @override
  State<FavoritPage> createState() => _FavoritPageState();
}

class _FavoritPageState extends State<FavoritPage> {
  int _navIndex = NavIndex.favorit;

  @override
  void initState() {
    super.initState();

    // ✅ GUARD: kalau belum login, lempar ke FavoritGuestPage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!AppSession.loggedIn) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const FavoritGuestPage()),
        );
      }
    });
  }

  TextStyle get _cardTitle =>
      GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w900);

  TextStyle get _cardDesc => GoogleFonts.poppins(
        fontSize: 10.5,
        fontWeight: FontWeight.w500,
        color: Colors.black54,
        height: 1.25,
      );

  // ===== helpers =====
  String _canon(String title) {
    final t = title.replaceAll('\n', ' ').trim();
    return t.replaceAll(RegExp(r'\s+'), ' ');
  }


  static const _coverMap = {
    'kembali ke sumpah pemuda': 'assets/kembali.jpg',
    '7 wonders':                'assets/7wonders.png',
    'historia nusantara':       'assets/historia.png',
    'kemerdekaan indonesia':    'assets/kemerdekaan.png',
    'raja nusantara':           'assets/raja.jpg',
    'saga of majapahit':        'assets/saga.jpg',
  };

  FavoritItem _mapTitleToItem(String title) {
    final canon = _canon(title);
    return FavoritItem(
      title: canon,
      asset: _coverMap[canon.toLowerCase()] ?? 'assets/logo.png',
      desc: '',
    );
  }

  List<FavoritItem> _itemsFromFavorites() {
    final favs = AppData.favorites.value.toList();
    return favs.map(_mapTitleToItem).toList();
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

    if (i == NavIndex.search) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SearchPage()),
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

  void _openComic(FavoritItem item) {
    final key = item.title.toLowerCase().trim();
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
    if (!AppSession.loggedIn) {
      return const Scaffold(backgroundColor: Color(0xFFF7F3F7));
    }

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
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Container(height: 2, color: Colors.black26),
            ),
            const SizedBox(height: 16),

            // ✅ realtime: kalau favorites berubah, favorit page ikut berubah
            Expanded(
              child: ValueListenableBuilder<Set<String>>(
                valueListenable: AppData.favorites,
                builder: (context, _, child) {
                  final items = _itemsFromFavorites();

                  if (items.isEmpty) {
                    return Center(
                      child: Text(
                        "Belum ada favorit",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.black54,
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: items.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final item = items[i];
                      return _FavoritCard(
                        item: item,
                        titleStyle: _cardTitle,
                        descStyle: _cardDesc,
                        onTap: () => _openComic(item),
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

class _FavoritCard extends StatelessWidget {
  final FavoritItem item;
  final TextStyle titleStyle;
  final TextStyle descStyle;
  final VoidCallback? onTap;

  const _FavoritCard({
    required this.item,
    required this.titleStyle,
    required this.descStyle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black87),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                item.asset,
                width: 62,
                height: 62,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: titleStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.desc,
                    style: descStyle,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
