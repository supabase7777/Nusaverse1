import 'package:flutter/material.dart';
import 'app_session.dart';
import 'masuk_page.dart';
import 'comments_sheet.dart';
import 'episode_scaffold.dart';
import 'majapahit_ep3_page.dart';

class MajapahitEp4Page extends StatefulWidget {
  const MajapahitEp4Page({super.key});
  @override
  State<MajapahitEp4Page> createState() => _MajapahitEp4PageState();
}

class _MajapahitEp4PageState extends State<MajapahitEp4Page> {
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
      builder: (_) => CommentsSheet(episode: 4),
    );
  }

  void _goPrev() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MajapahitEp3Page()),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadLikes();
    if (AppSession.loggedIn) {
      EpisodeProgressService.markRead('Saga of Majapahit', 4);
    }
  }

  
  int _likes = 0;
  bool _liked = false;

  Future<void> _loadLikes() async {
    final s = await LikeService.getStatus('saga-of-majapahit', 4);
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
    final s = await LikeService.toggle('saga-of-majapahit', 4);
    if (!mounted) return;
    setState(() {
      _liked = s['liked'] as bool;
      _likes = s['count'] as int? ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return EpisodeScaffold(
      title: 'Episode 4',
      imageStrips: const ['assets/majapahit_ep4_strip1.png', 'assets/majapahit_ep4_strip2.png', 'assets/majapahit_ep4_strip3.png', 'assets/majapahit_ep4_strip4.png'],
      onFinished: () => EpisodeProgressService.markRead('Saga of Majapahit', 4),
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
