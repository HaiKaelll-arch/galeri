import 'package:flutter/material.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/design_tokens.dart';

/// FavoriteButton: Animated heart toggle button with spring-bounce animation.
/// Uses ColorScheme.error for active state — no hardcoded colors.
class FavoriteButton extends StatefulWidget {
  final bool isFavorite;
  final ValueChanged<bool> onToggle;
  final double size;
  final bool showBackground;

  const FavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onToggle,
    this.size = 24,
    this.showBackground = true,
  });

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  late bool _isFav;

  @override
  void initState() {
    super.initState();
    _isFav = widget.isFavorite;
    _animController = AnimationController(
      vsync: this,
      duration: AppMotion.short4,
    );
    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 0.9), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.0), weight: 30),
    ]).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
  }

  @override
  void didUpdateWidget(FavoriteButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFavorite != widget.isFavorite) {
      setState(() => _isFav = widget.isFavorite);
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    setState(() => _isFav = !_isFav);
    await _animController.forward(from: 0);
    widget.onToggle(_isFav);
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;

    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _scaleAnim,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnim.value,
          child: child,
        ),
        child: widget.showBackground
            ? Container(
                width: widget.size + 16,
                height: widget.size + 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isFav
                      ? cs.errorContainer
                      : cs.surfaceContainerHighest,
                ),
                child: Icon(
                  _isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: _isFav ? cs.error : cs.onSurfaceVariant,
                  size: widget.size,
                ),
              )
            : Icon(
                _isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: _isFav ? cs.error : cs.onSurfaceVariant,
                size: widget.size,
              ),
      ),
    );
  }
}
