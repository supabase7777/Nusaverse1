import 'package:flutter/material.dart';

import 'app_session.dart';
import 'masuk_page.dart';

import 'comments_sheet.dart';
import 'episode_scaffold.dart';
import 'episode2_page.dart';

class Episode1Page extends StatefulWidget {
  const Episode1Page({super.key});

  @override
  State<Episode1Page> createState() => _Episode1PageState();
}

class _Episode1PageState extends State<Episode1Page> {
  @override
  void initState() {
    super.initState();
    HistoryService.add('kembali ke sumpah pemuda', episode: 1, totalEpisodes: 4);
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

    // ✅ guest tidak boleh komen
    if (!AppSession.loggedIn) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const MasukPage()),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CommentsSheet(episode: 1),
    );
  }

  void _goNext() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const Episode2Page()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return EpisodeScaffold(
      title: 'Episode 1',
      imageStrips: const [
        'assets/episode1_strip1.png',
        'assets/episode1_strip2.png',
        'assets/episode1_strip3.png',
        'assets/episode1_strip4.png',
        'assets/episode1_strip5.png',
        'assets/episode1_strip6.png',
        'assets/episode1_strip7.png',
        'assets/episode1_strip8.png',
        'assets/episode1_strip9.png',
      ],
      onToggleLike: () {},
      onFinished: () => EpisodeProgressService.markRead('Kembali ke Sumpah Pemuda', 1),
      barsVisible: _barsVisible,
      onToggleBars: _toggleBars,
      onHideBars: _hideBars,
      onShowBars: _showBars,
      onBack: () => Navigator.pop(context),
      onOpenComments: _openComments,
      onNext: _goNext,

      // ⚠️ kalau kamu mau likes/comments realtime, ini nanti kita sambungin ke AppData
      likes: 3,
      comments: 1,
    );
  }
}
