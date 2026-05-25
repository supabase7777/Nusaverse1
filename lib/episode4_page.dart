import 'package:flutter/material.dart';
import 'app_session.dart';
import 'comments_sheet.dart';
import 'episode_scaffold.dart';
import 'episode3_page.dart';
import 'sumpah_pemuda_page.dart';

class Episode4Page extends StatefulWidget {
  const Episode4Page({super.key});

  @override
  State<Episode4Page> createState() => _Episode4PageState();
}

class _Episode4PageState extends State<Episode4Page> {
  @override
  void initState() {
    super.initState();
    HistoryService.add('kembali ke sumpah pemuda', episode: 4, totalEpisodes: 4);
  }

  bool _barsVisible = true;

  void _toggleBars() => setState(() => _barsVisible = !_barsVisible);

  void _hideBars() {
    if (_barsVisible) setState(() => _barsVisible = false);
  }

  void _showBars() {
    if (!_barsVisible) setState(() => _barsVisible = true);
  }

  void _openComments() {
    _showBars();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CommentsSheet(episode: 4),
    );
  }

  void _goPrev() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const Episode3Page()),
    );
  }

  // ✅ NEXT: balik ke halaman detail komik (Sumpah Pemuda)
  void _goNext() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const SumpahPemudaPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return EpisodeScaffold(
      title: 'Episode 4',
      imageStrips: const [
        'assets/episode4_strip1.png',
        'assets/episode4_strip2.png',
        'assets/episode4_strip3.png',
        'assets/episode4_strip4.png',
        'assets/episode4_strip5.png',
        'assets/episode4_strip6.png',
        'assets/episode4_strip7.png',
        'assets/episode4_strip8.png',
        'assets/episode4_strip9.png',
        'assets/episode4_strip10.png',
      ],
      onToggleLike: () {},
      onFinished: () => EpisodeProgressService.markRead('Kembali ke Sumpah Pemuda', 4),
      barsVisible: _barsVisible,
      onToggleBars: _toggleBars,
      onHideBars: _hideBars,
      onShowBars: _showBars,
      onBack: () => Navigator.pop(context),
      onOpenComments: _openComments,
      onPrev: _goPrev,
      onNext: _goNext, // ✅ balik ke sumpah pemuda
      likes: 3,
      comments: 1,
    );
  }
}
