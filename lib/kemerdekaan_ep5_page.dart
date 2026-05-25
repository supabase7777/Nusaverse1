import 'package:flutter/material.dart';
import 'app_session.dart';
import 'masuk_page.dart';
import 'comments_sheet.dart';
import 'episode_scaffold.dart';
import 'kemerdekaan_ep4_page.dart';

class KemerdekaanEp5Page extends StatefulWidget {
  const KemerdekaanEp5Page({super.key});
  @override
  State<KemerdekaanEp5Page> createState() => _KemerdekaanEp5PageState();
}

class _KemerdekaanEp5PageState extends State<KemerdekaanEp5Page> {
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
      MaterialPageRoute(builder: (_) => const KemerdekaanEp4Page()),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadLikes();
    if (AppSession.loggedIn) {
      EpisodeProgressService.markRead('Kemerdekaan Indonesia', 5);
    }
  }

  
  int _likes = 0;
  bool _liked = false;

  Future<void> _loadLikes() async {
    final s = await LikeService.getStatus('kemerdekaan-indonesia', 5);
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
    final s = await LikeService.toggle('kemerdekaan-indonesia', 5);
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
      imageStrips: const ['assets/kemerdekaan_ep5_strip1.png', 'assets/kemerdekaan_ep5_strip2.png', 'assets/kemerdekaan_ep5_strip3.png', 'assets/kemerdekaan_ep5_strip4.png', 'assets/kemerdekaan_ep5_strip5.png'],
      onFinished: () => EpisodeProgressService.markRead('Kemerdekaan Indonesia', 5),
      barsVisible: _barsVisible,
      onToggleBars: _toggleBars,
      onHideBars: _hideBars,
      onShowBars: _showBars,
      onBack: () => Navigator.pop(context),
      onOpenComments: _openComments,
      onPrev: _goPrev,
      onNext: () => Navigator.pop(context),
      likes: _likes,
      liked: _liked,
      onToggleLike: _toggleLike,
      comments: 0,
    );
  }
}
