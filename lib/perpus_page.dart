import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_session.dart';

import 'homepage.dart';
import 'search_page.dart';
import 'bottom_nav_custom.dart';

import 'favorit_page.dart';
import 'favorit_guest_page.dart';

import 'account_page.dart';
import 'masuk_page.dart';

import 'perpus_guest_page.dart';
import 'sumpah_pemuda_page.dart';
import 'historia_page.dart';
import 'kemerdekaan_page.dart';
import 'raja_nusantara_page.dart';
import 'saga_majapahit_page.dart';
import 'seven_wonders_page.dart';

class PerpusItem {
  final String title;
  final String asset;
  final String desc;
  final int status; // 1=Selesai, 2=Sedang Dibaca
  final String? continueText;

  const PerpusItem({
    required this.title,
    required this.asset,
    required this.desc,
    required this.status,
    this.continueText,
  });
}

// ===== MASTER DATA KOMIK =====
// Satu sumber kebenaran untuk semua judul + asset + deskripsi
const _knownComics = <String, Map<String, String>>{
  'kembali ke sumpah pemuda': {
    'title': 'Kembali ke Sumpah Pemuda',
    'asset': 'assets/kembali.jpg',
    'desc':
        'Berangkat ke upacara Sumpah Pemuda hari itu seharusnya biasa-biasa saja. Namun Rangga yang tidak waspada terserempet truk hingga pingsan. Saat tersadar Rangga...',
  },
  'raja nusantara': {
    'title': 'Raja Nusantara',
    'asset': 'assets/raja.jpg',
    'desc':
        'Kisah epik seorang raja yang menyatukan kepulauan Nusantara di tengah gejolak perang dan pengkhianatan.',
  },
  'saga of majapahit': {
    'title': 'Saga of Majapahit',
    'asset': 'assets/saga.jpg',
    'desc':
        'Petualangan seru di era kejayaan Majapahit, kerajaan terbesar yang pernah ada di Nusantara.',
  },
  'kemerdekaan indonesia': {
    'title': 'Kemerdekaan Indonesia',
    'asset': 'assets/kemerdekaan.png',
    'desc':
        'Perjalanan panjang dan penuh pengorbanan para pahlawan dalam merebut kemerdekaan Indonesia.',
  },
  '7 wonders': {
    'title': '7 Wonders',
    'asset': 'assets/7wonders.png',
    'desc':
        'Tujuh keajaiban dunia dikisahkan ulang dalam balutan petualangan seru yang penuh misteri.',
  },
  'historia nusantara': {
    'title': 'Historia Nusantara',
    'asset': 'assets/historia.png',
    'desc':
        'Kumpulan kisah bersejarah Nusantara yang dirangkum dalam satu komik penuh warna dan makna.',
  },
};

class PerpusPage extends StatefulWidget {
  const PerpusPage({super.key});

  @override
  State<PerpusPage> createState() => _PerpusPageState();
}

class _PerpusPageState extends State<PerpusPage> {
  int _navIndex = NavIndex.perpus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!AppSession.loggedIn) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const PerpusGuestPage()),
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

  // Normalisasi judul: lowercase + hapus spasi ganda
  String _canon(String title) {
    return title
        .replaceAll('\n', ' ')
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ')
        .toLowerCase();
  }

  // Cari data komik dari master list, null jika tidak dikenal
  Map<String, String>? _lookup(String title) {
    return _knownComics[_canon(title)];
  }

  PerpusItem? _mapTitleToItem(String title) {
    final data = _lookup(title);
    if (data == null) return null; // judul asing dari DB → skip
    return PerpusItem(
      title: data['title']!,
      asset: data['asset']!,
      desc: data['desc']!,
      status: 2,
      continueText: 'Lanjutkan',
    );
  }

  List<PerpusItem> _filteredFromHistory() {
    final history = AppData.history.value;
    final meta = AppData.historyMeta.value;
    return history
        .where((t) {
          final m = meta[t];
          if (m == null) return true;
          if (m['total'] == 0) return true;
          return m['read']! < m['total']!;
        })
        .map(_mapTitleToItem)
        .whereType<PerpusItem>()
        .toList();
  }

  void _openComic(PerpusItem item) {
    final canon = _canon(item.title);
    final Widget? page = switch (canon) {
      'kembali ke sumpah pemuda' => const SumpahPemudaPage(),
      'historia nusantara' => const HistoriaPage(),
      'kemerdekaan indonesia' => const KemerdekaanPage(),
      'raja nusantara' => const RajaNusantaraPage(),
      'saga of majapahit' => const SagaMajapahitPage(),
      '7 wonders' => const SevenWondersPage(),
      _ => null,
    };
    if (page != null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    }
  }

  void _onNavTap(int i) {
    if (i == _navIndex) return;
    setState(() => _navIndex = i);

    if (i == NavIndex.home) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const HomePage()));
      return;
    }
    if (i == NavIndex.search) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const SearchPage()));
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

  @override
  Widget build(BuildContext context) {
    if (!AppSession.loggedIn) {
      return const Scaffold(backgroundColor: Color(0xFFF7F3F7));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3F7),
      bottomNavigationBar:
          BottomNavCustom(currentIndex: _navIndex, onTap: _onNavTap),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: Center(
                child: Image.asset('assets/logo.png',
                    height: 90, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFBFEFFF),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Colors.black26),
                  ),
                  child: Text('Sedang Dibaca',
                      style: GoogleFonts.poppins(
                          fontSize: 11, fontWeight: FontWeight.w800)),
                ),
              ]),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ValueListenableBuilder<List<String>>(
                valueListenable: AppData.history,
                builder: (context, _, child) {
                  final items = _filteredFromHistory();
                  if (items.isEmpty) {
                    const text = 'Belum ada riwayat bacaan';
                    return Center(
                      child: Text(
                        text,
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
                    itemBuilder: (context, i) => _SedangDibacaRowCard(
                      item: items[i],
                      titleStyle: _cardTitle,
                      descStyle: _cardDesc,
                      onTap: () => _openComic(items[i]),
                      onContinue: () => _openComic(items[i]),
                    ),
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

class _SedangDibacaRowCard extends StatelessWidget {
  final PerpusItem item;
  final TextStyle titleStyle;
  final TextStyle descStyle;
  final VoidCallback onContinue;
  final VoidCallback? onTap;

  const _SedangDibacaRowCard({
    required this.item,
    required this.titleStyle,
    required this.descStyle,
    required this.onContinue,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final continueText = item.continueText ?? 'Lanjutkan';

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
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 78,
                  height: double.infinity,
                  child: Image.asset(item.asset, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title,
                        style: titleStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    Text(item.desc,
                        style: descStyle,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis),
                    const Spacer(),
                    InkWell(
                      onTap: onContinue,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFBFEFFF),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.black26),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              continueText,
                              style: GoogleFonts.poppins(
                                  fontSize: 10.5, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(width: 10),
                            const Icon(Icons.arrow_forward_rounded,
                                size: 16, color: Colors.black87),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
