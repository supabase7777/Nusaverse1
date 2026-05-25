import 'package:flutter/material.dart';

class BantuanPage extends StatefulWidget {
  const BantuanPage({super.key});
  @override
  State<BantuanPage> createState() => _BantuanPageState();
}

class _BantuanPageState extends State<BantuanPage> {
  int? _openIndex;

  static const _faqs = [
    _FAQ('Bagaimana cara membaca komik?',
        'Buka halaman utama, pilih komik yang ingin dibaca, lalu pilih episode. Tap layar untuk menyembunyikan/menampilkan kontrol navigasi.'),
    _FAQ('Bagaimana cara menambahkan komik ke favorit?',
        'Buka halaman detail komik, lalu tap tombol "Tambahkan ke Favorit". Kamu harus login terlebih dahulu.'),
    _FAQ('Bagaimana cara berkomentar?',
        'Tap ikon komentar saat membaca episode. Fitur komentar hanya tersedia untuk pengguna yang sudah login.'),
    _FAQ('Bagaimana cara mengubah foto profil?',
        'Buka Profil → Informasi Pribadi → tap ikon kamera di foto profil → pilih foto dari galeri → simpan.'),
    _FAQ('Bagaimana cara menerbitkan komik?',
        'Buka Profil → Terbitkan Komik. Isi judul, sinopsis, pilih genre, setujui semua ketentuan, lalu tap Ajukan. Fitur ini sedang dalam pengembangan.'),
    _FAQ('Apakah Nusaverse gratis?',
        'Ya, Nusaverse sepenuhnya gratis untuk dibaca. Kamu hanya perlu membuat akun untuk mengakses fitur interaktif seperti favorit dan komentar.'),
    _FAQ('Bagaimana cara menghubungi tim Nusaverse?',
        'Saat ini kamu dapat menghubungi kami melalui email: support@nusaverse.id. Tim kami akan merespons dalam 1-3 hari kerja.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bantuan', style: TextStyle(fontWeight: FontWeight.w700)),
        foregroundColor: Colors.black,
        backgroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.black12),
        ),
      ),
      backgroundColor: const Color(0xFFF7F7F7),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFB8D4E6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(children: [
              Icon(Icons.help_outline, size: 32, color: Colors.black87),
              SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pusat Bantuan', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  SizedBox(height: 2),
                  Text('Temukan jawaban atas pertanyaanmu di sini.',
                      style: TextStyle(fontSize: 12, color: Colors.black54)),
                ],
              )),
            ]),
          ),
          const SizedBox(height: 16),
          const Text('Pertanyaan Umum',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
          const SizedBox(height: 10),
          // FAQ
          ...List.generate(_faqs.length, (i) {
            final open = _openIndex == i;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black12),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _openIndex = open ? null : i),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(child: Text(_faqs[i].q,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
                        AnimatedRotation(
                          turns: open ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: const Icon(Icons.keyboard_arrow_down, color: Colors.black45),
                        ),
                      ]),
                      AnimatedCrossFade(
                        firstChild: const SizedBox.shrink(),
                        secondChild: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(_faqs[i].a,
                              style: const TextStyle(fontSize: 12, color: Colors.black54, height: 1.5)),
                        ),
                        crossFadeState: open ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                        duration: const Duration(milliseconds: 220),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          // Contact
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.black12),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Masih butuh bantuan?',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                SizedBox(height: 8),
                Row(children: [
                  Icon(Icons.email_outlined, size: 18, color: Colors.black54),
                  SizedBox(width: 8),
                  Text('support@nusaverse.id',
                      style: TextStyle(fontSize: 13, color: Colors.black54)),
                ]),
                SizedBox(height: 6),
                Row(children: [
                  Icon(Icons.access_time, size: 18, color: Colors.black54),
                  SizedBox(width: 8),
                  Text('Respons dalam 1-3 hari kerja',
                      style: TextStyle(fontSize: 13, color: Colors.black54)),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FAQ {
  final String q, a;
  const _FAQ(this.q, this.a);
}
