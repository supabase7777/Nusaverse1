import 'package:flutter/material.dart';

class NotifikasiPage extends StatelessWidget {
  const NotifikasiPage({super.key});

  static const _notifs = [
    _NotifData(
      icon: Icons.new_releases_outlined,
      color: Color(0xFF4FC3F7),
      title: 'Episode Baru Tersedia',
      body: 'Episode 5 "Saga of Majapahit" sudah bisa dibaca sekarang!',
      time: '2 jam lalu',
    ),
    _NotifData(
      icon: Icons.favorite,
      color: Color(0xFFEF9A9A),
      title: 'Komikmu Disukai',
      body: 'Seseorang menyukai episode yang kamu baca.',
      time: '5 jam lalu',
    ),
    _NotifData(
      icon: Icons.chat_bubble_outline,
      color: Color(0xFFA5D6A7),
      title: 'Komentar Baru',
      body: 'Ada komentar baru di episode yang kamu ikuti.',
      time: 'Kemarin',
    ),
    _NotifData(
      icon: Icons.campaign_outlined,
      color: Color(0xFFFFCC80),
      title: 'Pengumuman',
      body: 'Nusaverse kini hadir dengan tampilan yang lebih segar. Selamat menikmati!',
      time: '3 hari lalu',
    ),
    _NotifData(
      icon: Icons.star_outline,
      color: Color(0xFFCE93D8),
      title: 'Komik Pilihan Minggu Ini',
      body: '"Historia Nusantara" menjadi komik terpopuler minggu ini!',
      time: '5 hari lalu',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi',
            style: TextStyle(fontWeight: FontWeight.w700)),
        foregroundColor: Colors.black,
        backgroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.black12),
        ),
      ),
      backgroundColor: const Color(0xFFF7F7F7),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _notifs.length,
        separatorBuilder: (ctx, idx) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _NotifCard(data: _notifs[i]),
      ),
    );
  }
}

class _NotifData {
  final IconData icon;
  final Color color;
  final String title;
  final String body;
  final String time;
  const _NotifData({
    required this.icon, required this.color,
    required this.title, required this.body, required this.time,
  });
}

class _NotifCard extends StatelessWidget {
  final _NotifData data;
  const _NotifCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: data.color.withAlpha(51),
              shape: BoxShape.circle,
            ),
            child: Icon(data.icon, color: data.color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: Text(data.title,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
                  Text(data.time,
                      style: const TextStyle(fontSize: 11, color: Colors.black45)),
                ]),
                const SizedBox(height: 4),
                Text(data.body,
                    style: const TextStyle(fontSize: 12, color: Colors.black54, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
