import 'package:flutter/material.dart';
import 'app_session.dart';
import 'comments_sheet.dart';
import 'episode_scaffold.dart';
import 'episode2_page.dart';
import 'episode4_page.dart';

class Episode3Page extends StatefulWidget {
  const Episode3Page({super.key});

  @override
  State<Episode3Page> createState() => _Episode3PageState();
}

class _Episode3PageState extends State<Episode3Page> {
  @override
  void initState() {
    super.initState();
    HistoryService.add('kembali ke sumpah pemuda', episode: 3, totalEpisodes: 4);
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
      builder: (_) => CommentsSheet(episode: 3),
    );
  }

  void _goPrev() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const Episode2Page()),
    );
  }

  void _goNext() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const Episode4Page()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return EpisodeScaffold(
      title: 'Episode 3',
      imageStrips: const [
        'assets/episode3_strip1.png',
        'assets/episode3_strip2.png',
        'assets/episode3_strip3.png',
        'assets/episode3_strip4.png',
        'assets/episode3_strip5.png',
        'assets/episode3_strip6.png',
        'assets/episode3_strip7.png',
        'assets/episode3_strip8.png',
        'assets/episode3_strip9.png',
        'assets/episode3_strip10.png',
        'assets/episode3_strip11.png',
        'assets/episode3_strip12.png',
        'assets/episode3_strip13.png',
      ],
      onToggleLike: () {},
      onFinished: () => EpisodeProgressService.markRead('Kembali ke Sumpah Pemuda', 3),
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
