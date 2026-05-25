import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'app_session.dart';

class InformasiPribadiPage extends StatefulWidget {
  const InformasiPribadiPage({super.key});

  @override
  State<InformasiPribadiPage> createState() => _InformasiPribadiPageState();
}

class _InformasiPribadiPageState extends State<InformasiPribadiPage> {
  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final passC = TextEditingController();
  DateTime? birthDate;

  String? photoBase64;
  bool showPass = false;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    nameC.dispose();
    emailC.dispose();
    passC.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final user = await UserStore.getActiveUser();
    if (user == null || !mounted) return;
    setState(() {
      nameC.text = user.name;
      emailC.text = user.email;
      photoBase64 = user.photoUrl;
      if (user.birthDate != null && user.birthDate!.isNotEmpty) {
        try {
          birthDate = DateTime.parse(user.birthDate!);
        } catch (_) {}
      }
    });
  }

  Future<void> _pickImage() async {
    if (_picking) return;
    setState(() => _picking = true);

    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      if (file == null || !mounted) return;

      // ✅ Works on both Web & Mobile
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => photoBase64 = base64Encode(bytes));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih foto: $e')),
      );
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final initial = birthDate ?? DateTime(now.year - 15, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    setState(() => birthDate = picked);
  }

  String _fmtDate(DateTime? d) {
    if (d == null) return '';
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Future<void> _save() async {
    final name = nameC.text.trim();
    final email = emailC.text.trim();
    final pass = passC.text;

    if (name.isEmpty || email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama, Email, Password wajib diisi')),
      );
      return;
    }

    final err = await UserStore.updateProfileFull(
      name: name,
      email: email,
      password: pass,
      photoBase64: photoBase64,
      birthDate: _fmtDate(birthDate).isNotEmpty ? _fmtDate(birthDate) : null,
    );

    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil berhasil disimpan')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final image = (photoBase64 == null || photoBase64!.isEmpty)
        ? null
        : MemoryImage(base64Decode(photoBase64!));

    return Scaffold(
      appBar: AppBar(title: const Text('Informasi Pribadi')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            // ── Avatar + pick button ──────────────────────────────────
            Center(
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 52,
                    backgroundColor: Colors.grey.shade300,
                    backgroundImage: image,
                    child: image == null
                        ? const Icon(Icons.person,
                            size: 48, color: Colors.white)
                        : null,
                  ),
                  Material(
                    color: Colors.blue,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: _picking ? null : _pickImage,
                      customBorder: const CircleBorder(),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: _picking
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.camera_alt,
                                size: 18, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (!kIsWeb)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Center(
                  child: Text('Ketuk ikon kamera untuk ganti foto',
                      style: TextStyle(fontSize: 12, color: Colors.black54)),
                ),
              ),
            const SizedBox(height: 20),

            // ── Fields ───────────────────────────────────────────────
            TextField(
              controller: nameC,
              decoration: const InputDecoration(
                  labelText: 'Nama', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: emailC,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                  labelText: 'Email', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: passC,
              obscureText: !showPass,
              decoration: InputDecoration(
                labelText: 'Password',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  onPressed: () => setState(() => showPass = !showPass),
                  icon:
                      Icon(showPass ? Icons.visibility_off : Icons.visibility),
                ),
              ),
            ),
            const SizedBox(height: 12),

            InkWell(
              onTap: _pickBirthDate,
              borderRadius: BorderRadius.circular(4),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal Lahir',
                  border: OutlineInputBorder(),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(birthDate == null
                          ? 'Pilih tanggal'
                          : _fmtDate(birthDate)),
                    ),
                    const Icon(Icons.calendar_month),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(46),
              ),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}