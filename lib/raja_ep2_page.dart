import 'package:flutter/material.dart';
import 'app_session.dart';
import 'masuk_page.dart';
import 'comments_sheet.dart';
import 'episode_scaffold.dart';
import 'raja_ep1_page.dart';
import 'raja_ep3_page.dart';

class RajaEp2Page extends StatefulWidget {
  const RajaEp2Page({super.key});
  @override
  State<RajaEp2Page> createState() => _RajaEp2PageState();
}

class _RajaEp2PageState extends State<RajaEp2Page> {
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
      MaterialPageRoute(builder: (_) => const RajaEp1Page()),
    );
  }

  void _goNext() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const RajaEp3Page()),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadLikes();
    if (AppSession.loggedIn) {
      EpisodeProgressService.markRead('Raja Nusantara', 2);
    }
  }

  
  int _likes = 0;
  bool _liked = false;

  Future<void> _loadLikes() async {
    final s = await LikeService.getStatus('raja-nusantara', 2);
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
    final s = await LikeService.toggle('raja-nusantara', 2);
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
      imageStrips: const ['assets/raja_ep2_strip1.png', 'assets/raja_ep2_strip2.png', 'assets/raja_ep2_strip3.png', 'assets/raja_ep2_strip4.png', 'assets/raja_ep2_strip5.png', 'assets/raja_ep2_strip6.png', 'assets/raja_ep2_strip7.png'],
      onFinished: () => EpisodeProgressService.markRead('Raja Nusantara', 2),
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
