import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class EpisodeScaffold extends StatefulWidget {
  static const Color barBlue = Color(0xFF8FB7D1);

  final String title;
  final String imageAsset;
  final List<String>? imageStrips;

  final bool barsVisible;
  final VoidCallback onToggleBars;
  final VoidCallback onHideBars;
  final VoidCallback onShowBars;

  final VoidCallback onBack;
  final VoidCallback onOpenComments;
  final VoidCallback onNext;
  final VoidCallback? onPrev;

  final int likes;
  final bool liked;
  final VoidCallback onToggleLike;
  final int comments;
  final VoidCallback? onFinished;

  const EpisodeScaffold({
    super.key,
    required this.title,
    this.imageAsset = '',
    this.imageStrips,
    required this.barsVisible,
    required this.onToggleBars,
    required this.onHideBars,
    required this.onShowBars,
    required this.onBack,
    required this.onOpenComments,
    required this.onNext,
    this.onPrev,
    required this.likes,
    this.liked = false,
    required this.onToggleLike,
    required this.comments,
    this.onFinished,
  });

  @override
  State<EpisodeScaffold> createState() => _EpisodeScaffoldState();
}

class _EpisodeScaffoldState extends State<EpisodeScaffold> {
  final ScrollController _scrollCtrl = ScrollController();
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (_finished) return;
    final pos = _scrollCtrl.position;
    if (pos.pixels >= pos.maxScrollExtent - 80) {
      _finished = true;
      widget.onFinished?.call();
    }
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final strips = widget.imageStrips;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onToggleBars,
                child: NotificationListener<UserScrollNotification>(
                  onNotification: (n) {
                    if (n.direction == ScrollDirection.forward ||
                        n.direction == ScrollDirection.reverse) { widget.onHideBars(); }
                    if (n.direction == ScrollDirection.idle) { widget.onShowBars(); }
                    return false;
                  },
                  child: strips != null && strips.isNotEmpty
                      ? _StripListView(strips: strips, screenW: screenW, scrollCtrl: _scrollCtrl)
                      : _SingleImage(asset: widget.imageAsset, screenW: screenW, scrollCtrl: _scrollCtrl),
                ),
              ),
            ),
            _TopBar(visible: widget.barsVisible, title: widget.title, onBack: widget.onBack),
            _BottomBar(
              visible: widget.barsVisible,
              likes: widget.likes,
              liked: widget.liked,
              onToggleLike: widget.onToggleLike,
              comments: widget.comments,
              onOpenComments: widget.onOpenComments,
              onPrev: widget.onPrev,
              onNext: widget.onNext,
            ),
          ],
        ),
      ),
    );
  }
}

class _StripListView extends StatelessWidget {
  final List<String> strips;
  final double screenW;
  final ScrollController scrollCtrl;
  const _StripListView({required this.strips, required this.screenW, required this.scrollCtrl});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollCtrl,
      physics: const BouncingScrollPhysics(),
      itemCount: strips.length,
      itemBuilder: (ctx, i) => Image.asset(
        strips[i],
        width: screenW,
        fit: BoxFit.fitWidth,
        alignment: Alignment.topCenter,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stack) => _ErrorBox(asset: strips[i], screenW: screenW),
      ),
    );
  }
}

class _SingleImage extends StatelessWidget {
  final String asset;
  final double screenW;
  final ScrollController scrollCtrl;
  const _SingleImage({required this.asset, required this.screenW, required this.scrollCtrl});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: scrollCtrl,
      physics: const BouncingScrollPhysics(),
      child: Image.asset(
        asset,
        width: screenW,
        fit: BoxFit.fitWidth,
        alignment: Alignment.topCenter,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stack) => _ErrorBox(asset: asset, screenW: screenW),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final String asset;
  final double screenW;
  const _ErrorBox({required this.asset, required this.screenW});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: screenW,
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(children: [
        const Icon(Icons.broken_image, size: 40),
        const SizedBox(height: 8),
        const Text('Gambar tidak bisa dimuat.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
        const SizedBox(height: 4),
        Text('Asset: $asset', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Colors.black54)),
      ]),
    );
  }
}

class _TopBar extends StatelessWidget {
  final bool visible;
  final String title;
  final VoidCallback onBack;
  const _TopBar({required this.visible, required this.title, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      offset: visible ? Offset.zero : const Offset(0, -1),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: visible ? 1 : 0,
        child: Container(
          height: 56,
          color: EpisodeScaffold.barBlue,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(children: [
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            ),
            Expanded(child: Center(child: Text(title,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)))),
            const SizedBox(width: 48),
          ]),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final bool visible;
  final int likes;
  final bool liked;
  final VoidCallback onToggleLike;
  final int comments;
  final VoidCallback onOpenComments;
  final VoidCallback? onPrev;
  final VoidCallback onNext;

  const _BottomBar({
    required this.visible,
    required this.likes,
    required this.liked,
    required this.onToggleLike,
    required this.comments,
    required this.onOpenComments,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        offset: visible ? Offset.zero : const Offset(0, 1),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          opacity: visible ? 1 : 0,
          child: Container(
            height: 56,
            color: EpisodeScaffold.barBlue,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(children: [
              InkWell(
                onTap: onToggleLike,
                child: Row(children: [
                  Icon(liked ? Icons.favorite : Icons.favorite_border, color: Colors.white),
                  const SizedBox(width: 6),
                  Text('$likes', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ]),
              ),
              const SizedBox(width: 18),
              InkWell(
                onTap: onOpenComments,
                child: Row(children: [
                  const Icon(Icons.chat_bubble_outline, color: Colors.white),
                  const SizedBox(width: 6),
                  Text('$comments', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ]),
              ),
              const Spacer(),
              if (onPrev != null) ...[
                InkWell(
                  onTap: onPrev,
                  borderRadius: BorderRadius.circular(999),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Transform.rotate(angle: math.pi,
                      child: const Icon(Icons.play_arrow, color: Colors.white, size: 30)),
                  ),
                ),
                const SizedBox(width: 14),
              ],
              InkWell(
                onTap: onNext,
                borderRadius: BorderRadius.circular(999),
                child: const Padding(
                  padding: EdgeInsets.all(10),
                  child: Icon(Icons.play_arrow, color: Colors.white, size: 30),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
