import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TerbitkanKomikPage extends StatefulWidget {
  const TerbitkanKomikPage({super.key});

  @override
  State<TerbitkanKomikPage> createState() => _TerbitkanKomikPageState();
}

class _TerbitkanKomikPageState extends State<TerbitkanKomikPage> {
  String selectedGenre = 'Drama';

  bool _c1 = false;
  bool _c2 = false;
  bool _c3 = false;
  bool _c4 = false;
  bool _c5 = false;
  bool _c6 = false;

  final TextEditingController _judulController = TextEditingController();
  final TextEditingController _sinopsisController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // ✅ supaya tombol Ajukan bisa auto update saat user mengetik
    _judulController.addListener(_rebuild);
    _sinopsisController.addListener(_rebuild);
  }

  void _rebuild() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    _judulController.removeListener(_rebuild);
    _sinopsisController.removeListener(_rebuild);
    _judulController.dispose();
    _sinopsisController.dispose();
    super.dispose();
  }

  bool get _isButtonEnabled {
    return _c1 &&
        _c2 &&
        _c3 &&
        _c4 &&
        _c5 &&
        _c6 &&
        _judulController.text.trim().isNotEmpty &&
        _sinopsisController.text.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = Colors.black.withValues(alpha: 0.25);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(''),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo (pakai logo yang kamu punya: assets/logo.png)
              Center(
                child: Image.asset(
                  'assets/logo.png',
                  height: 44,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 16),

              Center(
                child: Text(
                  'Ayo Buat Komikmu Sendiri',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 12),

              // Banner dalam pengembangan
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3CD),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFFCA28)),
                ),
                child: Row(children: [
                  const Icon(Icons.construction, color: Color(0xFFF9A825), size: 20),
                  const SizedBox(width: 10),
                  Expanded(child: Text(
                    'Fitur ini sedang dalam tahap pengembangan. Pengajuan komik belum diproses secara real-time.',
                    style: GoogleFonts.poppins(fontSize: 11, color: Color(0xFF795548)),
                  )),
                ]),
              ),
              const SizedBox(height: 20),

              // Cover + Judul
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: borderColor, width: 1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Fitur upload cover belum dibuat (nanti bisa pakai image_picker)',
                              ),
                            ),
                          );
                        },
                        child: Center(
                          child: Text(
                            'Cover',
                            style: GoogleFonts.poppins(
                              color: Colors.grey,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTextField(
                      label: 'Judul',
                      controller: _judulController,
                      hint: 'Masukkan judul komik',
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Sinopsis
              _buildTextField(
                label: 'Sinopsis',
                controller: _sinopsisController,
                hint: 'Tulis sinopsis komikmu',
                maxLines: 5,
              ),
              const SizedBox(height: 20),

              // Genre Selection
              Text(
                'Pilih Genre',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),

              // ✅ pakai Wrap biar gak overflow
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _genreChip('Drama'),
                  _genreChip('Aksi'),
                  _genreChip('Fantasi'),
                  _genreChip('Komedi'),
                ],
              ),

              const SizedBox(height: 22),

              // Peringatan konten
              _buildWarningSection(borderColor),
              const SizedBox(height: 22),

              // Persetujuan pengguna
              Text(
                'PERSETUJUAN PENGGUNA',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Dengan menerbitkan karya di Nusaverse, saya menyatakan bahwa:',
                style: GoogleFonts.poppins(fontSize: 12),
              ),
              const SizedBox(height: 10),

              _checkboxTile(
                value: _c1,
                onChanged: (v) => setState(() => _c1 = v ?? false),
                text:
                    'Saya telah membaca, memahami, dan menyetujui Kebijakan Komunitas Nusaverse serta Kebijakan Privasi yang berlaku',
              ),
              _checkboxTile(
                value: _c2,
                onChanged: (v) => setState(() => _c2 = v ?? false),
                text:
                    'Saya merupakan pemilik sah karya yang diterbitkan, atau memiliki izin resmi dari pihak terkait untuk menggunakan karya tersebut',
              ),
              _checkboxTile(
                value: _c3,
                onChanged: (v) => setState(() => _c3 = v ?? false),
                text:
                    'Karya yang saya unggah tidak melanggar hak cipta, hak kekayaan intelektual, atau hak pihak lain',
              ),
              _checkboxTile(
                value: _c4,
                onChanged: (v) => setState(() => _c4 = v ?? false),
                text:
                    'Konten yang saya terbitkan telah disesuaikan dengan ketentuan dan peringatan konten Nusaverse',
              ),
              _checkboxTile(
                value: _c5,
                onChanged: (v) => setState(() => _c5 = v ?? false),
                text:
                    'Saya bertanggung jawab penuh atas isi karya yang saya unggah ke dalam platform',
              ),
              _checkboxTile(
                value: _c6,
                onChanged: (v) => setState(() => _c6 = v ?? false),
                text:
                    'Pengguna yang berusia di bawah 14 tahun tidak diperkenankan untuk menerbitkan karya di Nusaverse',
              ),

              const SizedBox(height: 18),

              // Ajukan Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isButtonEnabled
                        ? Colors.black
                        : Colors.grey.shade300,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _isButtonEnabled
                      ? () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Komik berhasil diajukan!'),
                            ),
                          );
                        }
                      : null,
                  child: Text(
                    'Ajukan',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _isButtonEnabled ? Colors.white : Colors.grey,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    final borderColor = Colors.black.withValues(alpha: 0.25);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: GoogleFonts.poppins(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: borderColor, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: borderColor, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: borderColor, width: 1.2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _genreChip(String genre) {
    final bool selected = selectedGenre == genre;
    final borderColor = Colors.black.withValues(alpha: 0.25);

    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () => setState(() => selectedGenre = genre),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFBFEFFF) : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Text(
          genre,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildWarningSection(Color borderColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber, color: Colors.red, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'PERINGATAN KONTEN - NUSAVERSE',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.red,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Nusaverse berkomitmen untuk menyediakan ruang kreatif yang aman, nyaman, dan positif. '
            'Nusaverse tidak memperkenankan penerbitan konten yang memuat:',
            style: GoogleFonts.poppins(fontSize: 12),
          ),
          const SizedBox(height: 10),
          ...[
            'Ketelanjangan, baik secara penuh maupun sebagian',
            'Unsur seksual atau pornografi dalam bentuk apa pun',
            'Penggambaran aktivitas seksual secara jelas atau eksplisit',
            'Kekerasan yang bersifat berlebihan, sadis, atau tidak pantas',
            'Adegan berdarah yang ditampilkan secara detail, ekstrem, atau berulang',
          ].map(
            (t) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Icon(Icons.circle, size: 6, color: Colors.red),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(t, style: GoogleFonts.poppins(fontSize: 12)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _checkboxTile({
    required bool value,
    required ValueChanged<bool?> onChanged,
    required String text,
  }) {
    return CheckboxListTile(
      value: value,
      onChanged: onChanged,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      activeColor: Colors.blue,
      dense: false,
      title: Text(text, style: GoogleFonts.poppins(fontSize: 12)),
    );
  }
}
