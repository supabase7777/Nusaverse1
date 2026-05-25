import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'perpus_page.dart';
import 'perpus_guest_page.dart';

import 'search_page.dart';

import 'favorit_page.dart';
import 'favorit_guest_page.dart';

import 'bottom_nav_custom.dart';
import 'account_page.dart';
import 'masuk_page.dart';

import 'sumpah_pemuda_page.dart';
import 'seven_wonders_page.dart';
import 'historia_page.dart';
import 'kemerdekaan_page.dart';
import 'raja_nusantara_page.dart';
import 'saga_majapahit_page.dart';
import 'app_session.dart';

class ComicItem {
  final String title;
  final String asset;
  final String? badge;

  const ComicItem({required this.title, required this.asset, this.badge});
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _navIndex = NavIndex.home;
  int _categoryIndex = 0;

  // ===== DATA FROM SUPABASE =====
  List<ComicItem> populer = [];
  List<ComicItem> terbaru = [];
  List<ComicItem> gridItems = [];
  bool _loading = true;

  // Local asset map (title lowercase -> asset path)
  static const _assetMap = {
    'kembali ke sumpah pemuda': 'assets/kembali.jpg',
    'raja nusantara': 'assets/raja.jpg',
    'historia nusantara': 'assets/historia.png',
    '7 wonders': 'assets/7wonders.png',
    'saga of majapahit': 'assets/saga.jpg',
    'kemerdekaan indonesia': 'assets/kemerdekaan.png',
  };

  String _assetFor(String title) =>
      _assetMap[title.toLowerCase().trim()] ?? 'assets/logo.png';

  final List<String> categories = const ["Drama", "Aksi", "Fantasi", "Komedi"];

  // ===== UI SIZES =====
  static const double coverWidth = 112;
  double get coverHeight => coverWidth * 1.45;

  TextStyle get _titleStyle =>
      GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.w900);

  TextStyle get _smallTitleStyle =>
      GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w800);

  // ===== FILTERED LIST BASED ON GENRE =====
  List<ComicItem> get _filteredGridItems {
    ComicItem byTitle(String t) => gridItems.firstWhere((e) => e.title == t);

    switch (_categoryIndex) {
      case 0:
        return gridItems;

      case 1:
        return [
          byTitle("Saga of Majapahit"),
          byTitle("Raja Nusantara"),
          byTitle("Historia Nusantara"),
          byTitle("Kemerdekaan Indonesia"),
        ];

      case 2:
        return [
          byTitle("Kembali ke Sumpah Pemuda"),
          byTitle("7 Wonders"),
          byTitle("Saga of Majapahit"),
        ];

      default:
        return [byTitle("Kembali ke Sumpah Pemuda"), byTitle("Raja Nusantara")];
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // Load populer dari view
      final popRes = await supabase
          .from('v_comics_populer')
          .select('title, rank')
          .order('rank', ascending: true)
          .limit(6);
      final popList = (popRes as List).map((r) {
        final rank = r['rank'] ?? '';
        return ComicItem(
          title: r['title'] as String,
          asset: _assetFor(r['title'] as String),
          badge: rank != '' ? '#$rank' : null,
        );
      }).toList();

      // Load terbaru dari view
      final terbRes =
          await supabase.from('v_comics_terbaru').select('title').limit(6);
      final terbList = (terbRes as List)
          .map((r) => ComicItem(
                title: r['title'] as String,
                asset: _assetFor(r['title'] as String),
              ))
          .toList();

      // Load semua komik untuk grid
      final allRes =
          await supabase.from('comics').select('title').order('title');
      final allList = (allRes as List)
          .map((r) => ComicItem(
                title: r['title'] as String,
                asset: _assetFor(r['title'] as String),
              ))
          .toList();

      if (!mounted) return;
      setState(() {
        populer = popList.isNotEmpty ? popList : _fallbackPopuler;
        terbaru = terbList.isNotEmpty ? terbList : _fallbackTerbaru;
        gridItems = allList.isNotEmpty ? allList : _fallbackGrid;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        populer = _fallbackPopuler;
        terbaru = _fallbackTerbaru;
        gridItems = _fallbackGrid;
        _loading = false;
      });
    }
  }

  // Fallback data jika Supabase gagal
  static const _fallbackPopuler = [
    ComicItem(
        title: 'Kembali ke Sumpah Pemuda',
        asset: 'assets/kembali.jpg',
        badge: '#1'),
    ComicItem(title: 'Raja Nusantara', asset: 'assets/raja.jpg', badge: '#2'),
    ComicItem(
        title: 'Historia Nusantara', asset: 'assets/historia.png', badge: '#3'),
    ComicItem(title: '7 Wonders', asset: 'assets/7wonders.png', badge: '#4'),
  ];
  static const _fallbackTerbaru = [
    ComicItem(title: '7 Wonders', asset: 'assets/7wonders.png'),
    ComicItem(title: 'Saga of Majapahit', asset: 'assets/saga.jpg'),
    ComicItem(title: 'Kembali ke Sumpah Pemuda', asset: 'assets/kembali.jpg'),
    ComicItem(title: 'Kemerdekaan Indonesia', asset: 'assets/kemerdekaan.png'),
  ];
  static const _fallbackGrid = [
    ComicItem(title: 'Raja Nusantara', asset: 'assets/raja.jpg'),
    ComicItem(title: 'Saga of Majapahit', asset: 'assets/saga.jpg'),
    ComicItem(title: 'Kembali ke Sumpah Pemuda', asset: 'assets/kembali.jpg'),
    ComicItem(title: 'Kemerdekaan Indonesia', asset: 'assets/kemerdekaan.png'),
    ComicItem(title: '7 Wonders', asset: 'assets/7wonders.png'),
    ComicItem(title: 'Historia Nusantara', asset: 'assets/historia.png'),
  ];

  void _onNavTap(int i) {
    if (i == _navIndex) return;

    setState(() => _navIndex = i);

    if (i == NavIndex.home) return;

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

  // ✅ handler ketika komik diklik
  void _openComic(ComicItem item) {
    final canon = _canonicalTitle(item.title);

    // ✅ simpan riwayat HANYA kalau sudah login
    if (AppSession.loggedIn) {
      HistoryService.add(canon,
          totalEpisodes: {
                'kembali ke sumpah pemuda': 4,
                'historia nusantara': 9,
                'raja nusantara': 4,
                'saga of majapahit': 4,
                'kemerdekaan indonesia': 5,
                '7 wonders': 10,
              }[canon] ??
              0);
    }

    final Widget? page = switch (canon.toLowerCase().trim()) {
      'kembali ke sumpah pemuda' => const SumpahPemudaPage(),
      '7 wonders' => const SevenWondersPage(),
      'historia nusantara' => const HistoriaPage(),
      'kemerdekaan indonesia' => const KemerdekaanPage(),
      'raja nusantara' => const RajaNusantaraPage(),
      'saga of majapahit' => const SagaMajapahitPage(),
      _ => null,
    };

    if (page != null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Detail untuk "$canon" belum dibuat.'),
          duration: const Duration(milliseconds: 900),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = _filteredGridItems;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3F7),
      bottomNavigationBar: BottomNavCustom(
        currentIndex: _navIndex,
        onTap: _onNavTap,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: CustomScrollView(
                slivers: [
                  // ===== TOP LOGO =====
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 140,
                      child: Center(
                        child: Image.asset(
                          "assets/logo.png",
                          height: 110,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),

                  // ===== HERO BANNER =====
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 160,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          HeroBannerCard(
                            bgColor: const Color(0xFFFFD9B3),
                            title: "Ikuti Petualang Mereka",
                            bold1: "Kembali Ke",
                            bold2: "Sumpah Pemuda",
                            imageAsset: "assets/kembaliremovebg.png",
                            onTap: () => _openComic(
                              const ComicItem(
                                title: "Kembali ke Sumpah Pemuda",
                                asset: "assets/kembali.jpg",
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          HeroBannerCard(
                            bgColor: const Color(0xFFBFEFFF),
                            title: "Durhaka Berbuah Petaka",
                            bold1: "Malin",
                            bold2: "Kundang",
                            imageAsset: "assets/7wonders.png",
                            onTap: () => _openComic(
                              const ComicItem(
                                title: "7 Wonders",
                                asset: "assets/7wonders.png",
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ===== POPULER =====
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text("Populer", style: _titleStyle),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 10)),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: coverHeight + 56,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: populer.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 14),
                        itemBuilder: (_, i) => ComicSmallCard(
                          item: populer[i],
                          coverWidth: coverWidth,
                          coverHeight: coverHeight,
                          titleStyle: _smallTitleStyle,
                          onTap: () => _openComic(populer[i]),
                        ),
                      ),
                    ),
                  ),

                  // ===== KOMIK TERBARU =====
                  const SliverToBoxAdapter(child: SizedBox(height: 18)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text("Komik Terbaru", style: _titleStyle),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 10)),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: coverHeight + 56,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: terbaru.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 14),
                        itemBuilder: (_, i) => ComicSmallCard(
                          item: terbaru[i],
                          coverWidth: coverWidth,
                          coverHeight: coverHeight,
                          titleStyle: _smallTitleStyle,
                          onTap: () => _openComic(terbaru[i]),
                        ),
                      ),
                    ),
                  ),

                  // ===== PROMO BANNER =====
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        height: 140,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF9EDCFF),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                "Baca Komik Favoritmu\nDi NUSAVERSE\n#CintaLokal",
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Image.asset(
                              "assets/logo.png",
                              height: 105,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ===== CATEGORY CHIPS =====
                  const SliverToBoxAdapter(child: SizedBox(height: 12)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 60),
                        child: SizedBox(
                          height: 60,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: categories.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, i) {
                              final selected = _categoryIndex == i;

                              return Theme(
                                data: Theme.of(context).copyWith(
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: ChoiceChip(
                                  showCheckmark: false,
                                  selected: selected,
                                  onSelected: (_) =>
                                      setState(() => _categoryIndex = i),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  labelPadding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  label: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _chipIcon(i),
                                        size: 16,
                                        color: Colors.black87,
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          categories[i],
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  backgroundColor: Colors.white,
                                  selectedColor: const Color(0xFFBFEFFF),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(999),
                                    side:
                                        const BorderSide(color: Colors.black12),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ===== GRID COMIC =====
                  const SliverToBoxAdapter(child: SizedBox(height: 14)),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => AnimatedOpacity(
                          key: ValueKey(filteredItems[i].title),
                          opacity: 1.0,
                          duration: Duration(milliseconds: 200 + i * 40),
                          curve: Curves.easeOut,
                          child: ComicGridTile(
                            item: filteredItems[i],
                            titleStyle: _smallTitleStyle,
                            onTap: () => _openComic(filteredItems[i]),
                          ),
                        ),
                        childCount: filteredItems.length,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.58,
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              ),
            ),
    );
  }

  IconData _chipIcon(int i) {
    switch (i) {
      case 0:
        return Icons.theater_comedy_outlined;
      case 1:
        return Icons.sports_martial_arts_outlined;
      case 2:
        return Icons.auto_awesome_outlined;
      default:
        return Icons.emoji_emotions_outlined;
    }
  }
}

// =================== WIDGETS ===================

class HeroBannerCard extends StatelessWidget {
  final Color bgColor;
  final String title;
  final String bold1;
  final String bold2;
  final String imageAsset;
  final VoidCallback? onTap;

  const HeroBannerCard({
    super.key,
    required this.bgColor,
    required this.title,
    required this.bold1,
    required this.bold2,
    required this.imageAsset,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 340,
        height: 160,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black12),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 6,
              child: DefaultTextStyle(
                style: GoogleFonts.poppins(color: Colors.black),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      bold1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        height: 1.05,
                      ),
                    ),
                    Text(
                      bold2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        height: 1.05,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 5,
              child: SizedBox.expand(
                child: Image.asset(
                  imageAsset,
                  fit: BoxFit.contain,
                  alignment: Alignment.centerRight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ComicSmallCard extends StatefulWidget {
  final ComicItem item;
  final double coverWidth;
  final double coverHeight;
  final TextStyle titleStyle;
  final VoidCallback? onTap;

  const ComicSmallCard({
    super.key,
    required this.item,
    required this.coverWidth,
    required this.coverHeight,
    required this.titleStyle,
    this.onTap,
  });

  @override
  State<ComicSmallCard> createState() => _ComicSmallCardState();
}

class _ComicSmallCardState extends State<ComicSmallCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.93).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: SizedBox(
          width: widget.coverWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      width: widget.coverWidth,
                      height: widget.coverHeight,
                      child: Image.asset(widget.item.asset, fit: BoxFit.cover),
                    ),
                  ),
                  if (widget.item.badge != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          widget.item.badge!,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                widget.item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: widget.titleStyle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ComicGridTile extends StatefulWidget {
  final ComicItem item;
  final TextStyle titleStyle;
  final VoidCallback? onTap;

  const ComicGridTile({
    super.key,
    required this.item,
    required this.titleStyle,
    this.onTap,
  });

  @override
  State<ComicGridTile> createState() => _ComicGridTileState();
}

class _ComicGridTileState extends State<ComicGridTile>
    with SingleTickerProviderStateMixin {
  static const double _titleAreaHeight = 34;

  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.93).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox.expand(
                  child: Image.asset(widget.item.asset, fit: BoxFit.cover),
                ),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: _titleAreaHeight,
              child: Text(
                widget.item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: widget.titleStyle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
