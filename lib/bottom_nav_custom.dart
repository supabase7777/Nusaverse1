import 'package:flutter/material.dart';

class NavIndex {
  static const int home = 0;
  static const int perpus = 1;
  static const int search = 2;
  static const int favorit = 3;
  static const int profile = 4;
}

class BottomNavCustom extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavCustom({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const _activeBg = Color(0xFF7EC8FF);

  @override
  Widget build(BuildContext context) {
    final icons = <IconData>[
      Icons.home_rounded,
      Icons.menu_book_rounded,
      Icons.search_rounded,
      Icons.star_rounded,
      Icons.person_rounded,
    ];

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.black38, width: 1.2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black12, width: 1),
              ),
              child: Row(
                children: List.generate(icons.length, (i) {
                  final selected = i == currentIndex;
                  return Expanded(
                    child: _NavItem(
                      icon: icons[i],
                      selected: selected,
                      activeBg: _activeBg,
                      onTap: () => onTap(i),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  final IconData icon;
  final bool selected;
  final Color activeBg;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.selected,
    required this.activeBg,
    required this.onTap,
  });

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _press = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.0,
      upperBound: 1.0,
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.82).animate(
      CurvedAnimation(parent: _press, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _press.forward(),
      onTapUp: (_) {
        _press.reverse();
        widget.onTap();
      },
      onTapCancel: () => _press.reverse(),
      child: Center(
        child: ScaleTransition(
          scale: _scaleAnim,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: widget.selected ? widget.activeBg : Colors.transparent,
              shape: BoxShape.circle,
              border: widget.selected
                  ? Border.all(color: Colors.black26, width: 1)
                  : null,
            ),
            child: AnimatedScale(
              scale: widget.selected ? 1.15 : 1.0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: Icon(
                widget.icon,
                size: 24,
                color: widget.selected ? Colors.black87 : Colors.black45,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
