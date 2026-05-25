import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'bottom_nav_custom.dart';
import 'homepage.dart';
import 'perpus_guest_page.dart';
import 'search_page.dart';
import 'masuk_page.dart';

class FavoritGuestPage extends StatefulWidget {
  const FavoritGuestPage({super.key});

  @override
  State<FavoritGuestPage> createState() => _FavoritGuestPageState();
}

class _FavoritGuestPageState extends State<FavoritGuestPage> {
  int _navIndex = NavIndex.favorit;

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
        MaterialPageRoute(builder: (_) => const PerpusGuestPage()),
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
        MaterialPageRoute(builder: (_) => const MasukPage()),
      );
      return;
    }
  }

  void _goMasukDaftar() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MasukPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: BottomNavCustom(
        currentIndex: _navIndex,
        onTap: _onNavTap,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 22),

            // ✅ LOGO ATAS: CUMA GAMBAR, TANPA TEKS
            Image.asset("assets/logo.png", height: 60, fit: BoxFit.contain),

            const SizedBox(height: 70),

            // ===== CARD TENGAH =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 26),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black26, width: 1),
                ),
                child: Column(
                  children: [
                    // ✅ IKON KUCING AJA
                    Image.asset(
                      "assets/kucing.png",
                      height: 56,
                      fit: BoxFit.contain,
                    ),

                    const SizedBox(height: 14),

                    Text(
                      "Masuk / Daftar\nuntuk menambahkan komik favoritmu",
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
                        onPressed: _goMasukDaftar,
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
            ),

            const Spacer(),
          ],
        ),
      ),
    );
  }
}
