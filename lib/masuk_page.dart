import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'bottom_nav_custom.dart';
import 'homepage.dart';
import 'search_page.dart';
import 'perpus_guest_page.dart';
import 'favorit_guest_page.dart';
import 'daftar_page.dart';
import 'app_session.dart';

class MasukPage extends StatefulWidget {
  const MasukPage({super.key});

  @override
  State<MasukPage> createState() => _MasukPageState();
}

class _MasukPageState extends State<MasukPage>
    with SingleTickerProviderStateMixin {
  int _navIndex = NavIndex.profile;

  final emailC = TextEditingController();
  final passC  = TextEditingController();

  bool _loading = false;
  bool _obscure = true;

  late final AnimationController _animCtrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fade = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.18), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    emailC.dispose();
    passC.dispose();
    super.dispose();
  }

  void _onNavTap(int i) {
    if (i == _navIndex) return;
    setState(() => _navIndex = i);

    if (i == NavIndex.home) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()));
    } else if (i == NavIndex.perpus) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const PerpusGuestPage()));
    } else if (i == NavIndex.search) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SearchPage()));
    } else if (i == NavIndex.favorit) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const FavoritGuestPage()));
    }
  }

  Future<void> _onMasuk() async {
    final email = emailC.text.trim().toLowerCase();
    final pass  = passC.text.trim();

    if (email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email & password wajib diisi')),
      );
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Format email tidak valid')),
      );
      return;
    }

    if (pass.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password minimal 6 karakter')),
      );
      return;
    }

    setState(() => _loading = true);

    // ✅ Login via Supabase
    final error = await UserStore.login(email, pass);

    if (!mounted) return;
    setState(() => _loading = false);

    if (error == 'email_not_found') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email belum terdaftar, silakan daftar')),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => DaftarPage(prefillEmail: email)),
      );
      return;
    }

    if (error == 'wrong_password') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password salah')),
      );
      return;
    }

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }

    // ✅ Load favorites & history setelah login
    await FavoriteService.load();
    await HistoryService.load();

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
      (_) => false,
    );
  }

  void _onDaftar() {
    final email = emailC.text.trim().toLowerCase();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => DaftarPage(prefillEmail: email)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = GoogleFonts.poppins(
      fontSize: 34, fontWeight: FontWeight.w900, height: 1.05, color: Colors.black,
    );
    final labelStyle = GoogleFonts.poppins(
      fontSize: 12, fontWeight: FontWeight.w800, color: Colors.black,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: BottomNavCustom(currentIndex: _navIndex, onTap: _onNavTap),
      body: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: SafeArea(
            child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  Image.asset('assets/logo.png', height: 64, fit: BoxFit.contain),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.black, width: 2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Selamat\nDatang', style: titleStyle),
                        const SizedBox(height: 18),

                        Text('Email', style: labelStyle),
                        const SizedBox(height: 8),
                        _PillField(
                          controller: emailC,
                          hint: '',
                          icon: Icons.mail_outline_rounded,
                          obscure: false,
                        ),

                        const SizedBox(height: 14),
                        Text('Password', style: labelStyle),
                        const SizedBox(height: 8),
                        _PillField(
                          controller: passC,
                          hint: '',
                          icon: Icons.key_rounded,
                          obscure: _obscure,
                          suffix: IconButton(
                            onPressed: () => setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure ? Icons.visibility_off : Icons.visibility,
                              size: 18,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        SizedBox(
                          width: double.infinity,
                          height: 40,
                          child: ElevatedButton(
                            onPressed: _loading ? null : _onMasuk,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF7EA6C6),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                                side: const BorderSide(color: Colors.black26),
                              ),
                            ),
                            child: _loading
                                ? const SizedBox(
                                    width: 18, height: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : Text(
                                    'Masuk',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w800, fontSize: 13,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 14),
                        Center(
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Belum Punya Akun? ',
                                style: GoogleFonts.poppins(
                                  fontSize: 10.5, fontWeight: FontWeight.w600, color: Colors.black54,
                                ),
                              ),
                              InkWell(
                                onTap: _onDaftar,
                                child: Text(
                                  'Daftar',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10.5, fontWeight: FontWeight.w900,
                                    color: const Color(0xFF2B6CB0),
                                  ),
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
        ),
      ),
      )
        )
    );
  }
}

class _PillField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final Widget? suffix;

  const _PillField({
    required this.controller,
    required this.hint,
    required this.icon,
    required this.obscure,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.black87, width: 1.2),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.black87),
          const SizedBox(width: 10),
          Container(width: 1, height: 18, color: Colors.black26),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscure,
              style: GoogleFonts.poppins(fontSize: 12.5, fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText: hint,
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.only(bottom: 2),
              ),
            ),
          ),
          if (suffix != null) ...[const SizedBox(width: 6), suffix!],
        ],
      ),
    );
  }
}