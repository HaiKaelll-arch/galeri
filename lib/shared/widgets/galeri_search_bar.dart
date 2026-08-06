import 'package:flutter/material.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/design_tokens.dart';

/// GaleriSearchBar: Animated search bar with focus state, clear button,
/// and optional filter chip row beneath.
class GaleriSearchBar extends StatefulWidget {
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback? onFilterTap;
  final bool autofocus;
  final TextEditingController? controller;

  const GaleriSearchBar({
    super.key,
    this.hintText = 'Cari foto, video, lokasi...',
    required this.onChanged,
    this.onFilterTap,
    this.autofocus = false,
    this.controller,
  });

  @override
  State<GaleriSearchBar> createState() => _GaleriSearchBarState();
}

class _GaleriSearchBarState extends State<GaleriSearchBar>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  late final AnimationController _animController;
  late final Animation<double> _borderAnim;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _focusNode = FocusNode();
    _animController = AnimationController(
      vsync: this,
      duration: AppMotion.short4,
    );
    _borderAnim = CurvedAnimation(
      parent: _animController,
      curve: AppMotion.standard,
    );
    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
      if (_focusNode.hasFocus) {
        _animController.forward();
      } else {
        _animController.reverse();
      }
    });
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    _focusNode.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _controller.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;

    return AnimatedBuilder(
      animation: _borderAnim,
      builder: (context, child) {
        return Container(
          height: 52,
          decoration: BoxDecoration(
            color: _isFocused ? cs.surfaceContainerHighest : cs.surfaceContainerHigh,
            borderRadius: AppRadius.fullBR,
            border: Border.all(
              color: Color.lerp(Colors.transparent, cs.primary, _borderAnim.value)!,
              width: 2 * _borderAnim.value,
            ),
          ),
          child: Row(
            children: [
              const SizedBox(width: 16),
              AnimatedSwitcher(
                duration: AppMotion.short3,
                child: Icon(
                  _isFocused ? Icons.search_rounded : Icons.search_rounded,
                  key: ValueKey(_isFocused),
                  color: _isFocused ? cs.primary : cs.onSurfaceVariant,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  autofocus: widget.autofocus,
                  onChanged: widget.onChanged,
                  style: tt.bodyLarge?.copyWith(color: cs.onSurface),
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    hintStyle: tt.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                    filled: false,
                  ),
                ),
              ),
              if (_controller.text.isNotEmpty) ...[
                GestureDetector(
                  onTap: _clearSearch,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: cs.onSurfaceVariant.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close_rounded, size: 16, color: cs.onSurfaceVariant),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              if (widget.onFilterTap != null) ...[
                Container(
                  width: 1,
                  height: 24,
                  color: cs.outlineVariant,
                ),
                IconButton(
                  icon: const Icon(Icons.tune_rounded),
                  onPressed: widget.onFilterTap,
                  color: cs.onSurfaceVariant,
                  iconSize: 22,
                ),
              ] else
                const SizedBox(width: 16),
            ],
          ),
        );
      },
    );
  }
}
