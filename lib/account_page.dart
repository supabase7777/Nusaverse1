import 'dart:convert';
import 'package:flutter/material.dart';

import 'app_session.dart';
import 'admin_page.dart';

import 'bottom_nav_custom.dart';
import 'homepage.dart';

import 'perpus_page.dart';
import 'perpus_guest_page.dart';

import 'search_page.dart';

import 'favorit_page.dart';
import 'favorit_guest_page.dart';

import 'masuk_page.dart';

import 'informasi_pribadi_page.dart';
import 'notifikasi_page.dart';
import 'bantuan_page.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  int _navIndex = NavIndex.profile;

  ImageProvider? _profileImageFromBase64(String? b64) {
    if (b64 == null || b64.isEmpty) return null;
    try {
      return MemoryImage(base64Decode(b64));
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();

    // ✅ GUARD: kalau belum login, jangan boleh lihat AccountPage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!AppSession.loggedIn) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MasukPage()),
        );
      }
    });
  }

  void _onNavTap(int i) {
    if (i == _navIndex) return;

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
      setState(() => _navIndex = i);
      return;
    }

    setState(() => _navIndex = i);
  }

  Future<void> _handleLogout() async {
    await AppSession.logout();

    AppData.history.value = [];
    AppData.favorites.value = {};

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!AppSession.loggedIn) {
      return const Scaffold(backgroundColor: Color(0xFFF7F7F7));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      bottomNavigationBar: BottomNavCustom(
        currentIndex: _navIndex,
        onTap: _onNavTap,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 12),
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
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black, width: 1.2),
                ),
                child: FutureBuilder<User?>(
                  future: UserStore.getActiveUser(),
                  builder: (context, snap) {
                    final user = snap.data;
                    final img = _profileImageFromBase64(user?.photoUrl);

                    return Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.grey.shade300,
                          backgroundImage: img,
                          child: img == null
                              ? const Icon(
                                  Icons.person,
                                  size: 42,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          user?.name ?? 'Pengguna',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          user?.email ?? (AppSession.activeEmail ?? ''),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'ANGGOTA SEJAK JANUARI 2025',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _StatItem(title: '5', subtitle: 'Favorit'),
                            _StatItem(title: '3', subtitle: 'Dibaca'),
                            _StatItem(title: '6', subtitle: 'Total'),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _MenuButton(
                          icon: Icons.person,
                          title: 'Informasi Pribadi',
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const InformasiPribadiPage(),
                              ),
                            );
                            // biar langsung refresh setelah edit
                            if (mounted) setState(() {});
                          },
                        ),
                        _MenuButton(
                          icon: Icons.menu_book,
                          title: 'Terbitkan Komik',
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16)),
                                title: const Row(children: [
                                  Icon(Icons.construction,
                                      color: Color(0xFFF9A825)),
                                  SizedBox(width: 10),
                                  Text('Segera Hadir',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w800)),
                                ]),
                                content: const Text(
                                  'Fitur Terbitkan Komik sedang dalam tahap pengembangan. Nantikan kehadirannya!',
                                  style: TextStyle(fontSize: 13),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('OK'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        _MenuButton(
                          icon: Icons.notifications,
                          title: 'Notifikasi',
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const NotifikasiPage())),
                        ),
                        _MenuButton(
                          icon: Icons.help_outline,
                          title: 'Bantuan',
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const BantuanPage())),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(children: [
                  if (AppSession.activeEmail == AdminPage.adminEmail)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF8FB7D1),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                            elevation: 0,
                          ),
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPage())),
                          icon: const Icon(Icons.admin_panel_settings, color: Colors.white),
                          label: const Text('Dashboard Admin', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ),
                  SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      elevation: 0,
                    ),
                    onPressed: _handleLogout,
                    child: const Text(
                      'Keluar',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                  ),
                ]),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String title;
  final String subtitle;

  const _StatItem({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Poppins',
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
            fontFamily: 'Poppins',
          ),
        ),
      ],
    );
  }
}

class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onPressed;

  const _MenuButton({
    required this.icon,
    required this.title,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey.shade200,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: onPressed,
        child: Row(
          children: [
            SizedBox(
              width: 32,
              child: Icon(icon, color: Colors.black, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.black45, size: 22),
          ],
        ),
      ),
    );
  }
}
