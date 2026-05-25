import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'bottom_nav_custom.dart';
import 'homepage.dart';
import 'perpus_guest_page.dart';
import 'search_page.dart';
import 'favorit_guest_page.dart';
import 'masuk_page.dart';

import 'app_session.dart';

class DaftarPage extends StatefulWidget {
  final String? prefillEmail;
  const DaftarPage({super.key, this.prefillEmail});

  @override
  State<DaftarPage> createState() => _DaftarPageState();
}

class _DaftarPageState extends State<DaftarPage>
    with SingleTickerProviderStateMixin {
  int _navIndex = NavIndex.profile;

  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final passC = TextEditingController();
  final dobC = TextEditingController();

  DateTime? _dob;
  bool _loading = false;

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
    if (widget.prefillEmail != null && widget.prefillEmail!.isNotEmpty) {
      emailC.text = widget.prefillEmail!;
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    nameC.dispose();
    emailC.dispose();
    passC.dispose();
    dobC.dispose();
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
      // ✅ belum login => guest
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

    if (i == NavIndex.favorit) {
      // ✅ belum login => guest
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const FavoritGuestPage()),
      );
      return;
    }

    // profile = stay di daftar
  }

  Future<void> _onBuatAkun() async {
    final name = nameC.text.trim();
    final email = emailC.text.trim().toLowerCase();
    final pass = passC.text.trim();

    if (name.isEmpty || email.isEmpty || pass.isEmpty || _dob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Semua field wajib diisi")),
      );
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Format email tidak valid")),
      );
      return;
    }

    if (pass.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password minimal 6 karakter")),
      );
      return;
    }

    if (name.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nama minimal 2 karakter")),
      );
      return;
    }

    setState(() => _loading = true);

    final birthDate =
        "${_dob!.year.toString().padLeft(4, '0')}-"
        "${_dob!.month.toString().padLeft(2, '0')}-"
        "${_dob!.day.toString().padLeft(2, '0')}";

    final error = await UserStore.register(
      name: name,
      email: email,
      password: pass,
      birthDate: birthDate,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (error == 'email_exists') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Email sudah terdaftar, silakan login")),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MasukPage()),
      );
      return;
    }

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }

    // Load favorites & history setelah register
    await FavoriteService.load();
    await HistoryService.load();

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
      (_) => false,
    );
  }

  void _goMasuk() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MasukPage()),
    );
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final initial = _dob ?? DateTime(now.year - 18, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900, 1, 1),
      lastDate: now,
      helpText: "Pilih Tanggal Lahir",
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF7EA6C6),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (!mounted) return;

    if (picked != null) {
      setState(() {
        _dob = picked;
        dobC.text =
            "${picked.day.toString().padLeft(2, '0')}/"
            "${picked.month.toString().padLeft(2, '0')}/"
            "${picked.year}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = GoogleFonts.poppins(
      fontSize: 34,
      fontWeight: FontWeight.w900,
      height: 1.05,
      color: Colors.black,
    );

    final labelStyle = GoogleFonts.poppins(
      fontSize: 12,
      fontWeight: FontWeight.w800,
      color: Colors.black,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: BottomNavCustom(
        currentIndex: _navIndex,
        onTap: _onNavTap,
      ),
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
                  // ✅ HEADER: CUMA LOGO (tanpa teks tambahan)
                  Image.asset(
                    "assets/logo.png",
                    height: 64,
                    fit: BoxFit.contain,
                  ),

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
                        Text("Selamat\nDatang", style: titleStyle),
                        const SizedBox(height: 18),

                        Text("Nama Pengguna", style: labelStyle),
                        const SizedBox(height: 8),
                        _PillField(
                          controller: nameC,
                          icon: Icons.person_outline_rounded,
                          obscure: false,
                        ),

                        const SizedBox(height: 12),

                        Text("Email", style: labelStyle),
                        const SizedBox(height: 8),
                        _PillField(
                          controller: emailC,
                          icon: Icons.mail_outline_rounded,
                          obscure: false,
                          keyboardType: TextInputType.emailAddress,
                        ),

                        const SizedBox(height: 12),

                        Text("Password", style: labelStyle),
                        const SizedBox(height: 8),
                        _PillField(
                          controller: passC,
                          icon: Icons.key_rounded,
                          obscure: true,
                        ),

                        const SizedBox(height: 12),

                        Text("Tanggal Lahir", style: labelStyle),
                        const SizedBox(height: 8),
                        _PillField(
                          controller: dobC,
                          icon: Icons.calendar_month_outlined,
                          obscure: false,
                          readOnly: true,
                          onTap: _pickDob,
                        ),

                        const SizedBox(height: 18),

                        Center(
                          child: SizedBox(
                            width: 190,
                            height: 40,
                            child: ElevatedButton(
                              onPressed: _loading ? null : _onBuatAkun,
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
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      "Buat Akun",
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                      ),
                                    ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        Center(
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                "Sudah Punya Akun? ",
                                style: GoogleFonts.poppins(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black54,
                                ),
                              ),
                              InkWell(
                                onTap: _goMasuk,
                                child: Text(
                                  "Masuk",
                                  style: GoogleFonts.poppins(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w900,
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
      ),
    )
    );
  }
}

class _PillField extends StatelessWidget {
  final TextEditingController controller;
  final IconData icon;
  final bool obscure;
  final bool readOnly;
  final VoidCallback? onTap;
  final TextInputType? keyboardType;

  const _PillField({
    required this.controller,
    required this.icon,
    required this.obscure,
    this.readOnly = false,
    this.onTap,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          Icon(icon, size: 18, color: Colors.black54),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscure,
              readOnly: readOnly,
              onTap: onTap,
              keyboardType: keyboardType,
              decoration: const InputDecoration(
                border: InputBorder.none,
                isCollapsed: true,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }
}
