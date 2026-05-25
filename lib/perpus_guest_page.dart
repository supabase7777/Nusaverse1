import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'bottom_nav_custom.dart';
import 'homepage.dart';
import 'search_page.dart';
import 'favorit_guest_page.dart';
import 'masuk_page.dart';

class PerpusGuestPage extends StatefulWidget {
  const PerpusGuestPage({super.key});

  @override
  State<PerpusGuestPage> createState() => _PerpusGuestPageState();
}

class _PerpusGuestPageState extends State<PerpusGuestPage> {
  int _navIndex = NavIndex.perpus;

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
        MaterialPageRoute(builder: (_) => const FavoritGuestPage()),
      );
      return;
    }

    if (i == NavIndex.profile) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MasukPage()),
      );
      return;
    }
  }

  void _goMasuk() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MasukPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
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

            // ✅ LOGO CUMA GAMBAR (NO TEXT)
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
            const SizedBox(height: 24),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 26),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.black26, width: 1),
                      ),
                      child: Column(
                        children: [
                          Image.asset(
                            "assets/kucing.png",
                            height: 56,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            "Masuk / Daftar\nuntuk melihat riwayat bacaanmu",
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 44,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              onPressed: _goMasuk,
                              child: Text(
                                "Masuk / Daftar",
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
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
