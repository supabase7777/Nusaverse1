import 'package:flutter/material.dart';
import 'app_session.dart';
import 'comments_sheet.dart';
import 'episode_scaffold.dart';
import 'episode1_page.dart';
import 'episode3_page.dart';

class Episode2Page extends StatefulWidget {
  const Episode2Page({super.key});

  @override
  State<Episode2Page> createState() => _Episode2PageState();
}

class _Episode2PageState extends State<Episode2Page> {
  @override
  void initState() {
    super.initState();
    HistoryService.add('kembali ke sumpah pemuda', episode: 2, totalEpisodes: 4);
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
      builder: (_) => CommentsSheet(episode: 2),
    );
  }

  void _goPrev() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const Episode1Page()),
    );
  }

  void _goNext() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const Episode3Page()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return EpisodeScaffold(
      title: 'Episode 2',
      imageStrips: const [
        'assets/episode2_strip1.png',
        'assets/episode2_strip2.png',
        'assets/episode2_strip3.png',
        'assets/episode2_strip4.png',
        'assets/episode2_strip5.png',
        'assets/episode2_strip6.png',
        'assets/episode2_strip7.png',
        'assets/episode2_strip8.png',
        'assets/episode2_strip9.png',
        'assets/episode2_strip10.png',
        'assets/episode2_strip11.png',
      ],
      onToggleLike: () {},
      onFinished: () => EpisodeProgressService.markRead('Kembali ke Sumpah Pemuda', 2),
      barsVisible: _barsVisible,
      onToggleBars: _toggleBars,
      onHideBars: _hideBars,
      onShowBars: _showBars,
      onBack: () => Navigator.pop(context),
      onOpenComments: _openComments,
      onPrev: _goPrev, // ✅
      onNext: _goNext,
      likes: 3,
      comments: 1,
    );
  }
}
