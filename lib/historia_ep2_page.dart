import 'package:flutter/material.dart';
import 'app_session.dart';
import 'masuk_page.dart';
import 'comments_sheet.dart';
import 'episode_scaffold.dart';
import 'historia_ep1_page.dart';
import 'historia_ep3_page.dart';

class HistoriaEp2Page extends StatefulWidget {
  const HistoriaEp2Page({super.key});
  @override
  State<HistoriaEp2Page> createState() => _HistoriaEp2PageState();
}

class _HistoriaEp2PageState extends State<HistoriaEp2Page> {
  bool _barsVisible = true;
  void _toggleBars() => setState(() => _barsVisible = !_barsVisible);
  void _hideBars() { if (_barsVisible) setState(() => _barsVisible = false); }
  void _showBars() { if (!_barsVisible) setState(() => _barsVisible = true); }

  void _openComments() {
    _showBars();
    if (!AppSession.loggedIn) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const MasukPage()));
      return;
    }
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
      MaterialPageRoute(builder: (_) => const HistoriaEp1Page()),
    );
  }

  void _goNext() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HistoriaEp3Page()),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadLikes();
    if (AppSession.loggedIn) {
      EpisodeProgressService.markRead('Historia Nusantara', 2);
    }
  }

  
  int _likes = 0;
  bool _liked = false;

  Future<void> _loadLikes() async {
    final s = await LikeService.getStatus('historia-nusantara', 2);
    if (!mounted) return;
    setState(() {
      _liked = s['liked'] as bool;
      _likes = s['count'] as int? ?? 0;
    });
  }

  Future<void> _toggleLike() async {
    if (!AppSession.loggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login dulu untuk like')),
      );
      return;
    }
    final s = await LikeService.toggle('historia-nusantara', 2);
    if (!mounted) return;
    setState(() {
      _liked = s['liked'] as bool;
      _likes = s['count'] as int? ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return EpisodeScaffold(
      title: 'Episode 2',
      imageStrips: const ['assets/historia_ep2_strip1.png', 'assets/historia_ep2_strip2.png', 'assets/historia_ep2_strip3.png', 'assets/historia_ep2_strip4.png', 'assets/historia_ep2_strip5.png', 'assets/historia_ep2_strip6.png', 'assets/historia_ep2_strip7.png'],
      onFinished: () => EpisodeProgressService.markRead('Historia Nusantara', 2),
      barsVisible: _barsVisible,
      onToggleBars: _toggleBars,
      onHideBars: _hideBars,
      onShowBars: _showBars,
      onBack: () => Navigator.pop(context),
      onOpenComments: _openComments,
      onPrev: _goPrev,
      onNext: _goNext,
      likes: _likes,
      liked: _liked,
      onToggleLike: _toggleLike,
      comments: 0,
    );
  }
}
