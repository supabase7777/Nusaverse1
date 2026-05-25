import 'package:flutter/material.dart';
import 'app_session.dart';
import 'masuk_page.dart';
import 'comments_sheet.dart';
import 'episode_scaffold.dart';
import 'wonders_ep4_page.dart';
import 'wonders_ep6_page.dart';

class WondersEp5Page extends StatefulWidget {
  const WondersEp5Page({super.key});
  @override
  State<WondersEp5Page> createState() => _WondersEp5PageState();
}

class _WondersEp5PageState extends State<WondersEp5Page> {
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
      builder: (_) => CommentsSheet(episode: 5),
    );
  }

  void _goPrev() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const WondersEp4Page()),
    );
  }

  void _goNext() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const WondersEp6Page()),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadLikes();
    if (AppSession.loggedIn) {
      EpisodeProgressService.markRead('7 Wonders', 5);
    }
  }

  
  int _likes = 0;
  bool _liked = false;

  Future<void> _loadLikes() async {
    final s = await LikeService.getStatus('7-wonders', 5);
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
    final s = await LikeService.toggle('7-wonders', 5);
    if (!mounted) return;
    setState(() {
      _liked = s['liked'] as bool;
      _likes = s['count'] as int? ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return EpisodeScaffold(
      title: 'Episode 5',
      imageStrips: const ['assets/wonders_ep5_strip1.png', 'assets/wonders_ep5_strip2.png', 'assets/wonders_ep5_strip3.png', 'assets/wonders_ep5_strip4.png', 'assets/wonders_ep5_strip5.png', 'assets/wonders_ep5_strip6.png'],
      onFinished: () => EpisodeProgressService.markRead('7 Wonders', 5),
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
