import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';
import '../../data/budget_repository.dart';

class CategoryCard extends StatefulWidget {
  const CategoryCard({
    super.key,
    required this.category,
    required this.money,
    required this.onTap,
    this.shaking = false,
    this.growing = false,
  });

  final CategoryMonth category;
  final String Function(int kurus) money;
  final VoidCallback onTap;
  final bool shaking;
  final bool growing;

  @override
  State<CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<CategoryCard> with SingleTickerProviderStateMixin {
  static const _hits = 5;
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 340) * _hits,
  )..addListener(_tick);
  int _lastHit = -1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync(false);
  }

  @override
  void didUpdateWidget(CategoryCard old) {
    super.didUpdateWidget(old);
    _sync(old.shaking);
  }

  void _sync(bool wasShaking) {
    if (widget.shaking && !wasShaking && !MediaQuery.disableAnimationsOf(context)) {
      _lastHit = -1;
      _controller.forward(from: 0);
    } else if (!widget.shaking && wasShaking) {
      _controller.reset();
    }
  }

  /// Her vuruşta hafif titreşim.
  void _tick() {
    if (!_controller.isAnimating) return;
    final hit = (_controller.value * _hits).floor();
    if (hit != _lastHit && hit < _hits) {
      _lastHit = hit;
      HapticFeedback.lightImpact();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.category;
    final limit = c.limit;
    final over = limit != null && c.spent > limit;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final phase = math.sin(_controller.value * _hits * 2 * math.pi);
        return Transform.translate(
          offset: Offset(phase * 3, phase.abs() * 2),
          child: Transform.rotate(angle: phase * .013, child: child),
        );
      },
      child: AnimatedScale(
        scale: widget.growing ? 1.025 : 1,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutBack,
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(c.name, style: body(17, 800)),
                  Text(
                    limit == null
                        ? widget.money(c.spent)
                        : '${widget.money(c.spent)} / ${widget.money(limit)}',
                    style: body(14, 700, over ? Palette.alert : Palette.mute),
                  ),
                  if (limit != null) ...[
                    const SizedBox(height: 9),
                    LinearProgressIndicator(
                      value: limit == 0 ? (c.spent > 0 ? 1 : 0) : math.min(1, c.spent / limit),
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(9),
                      backgroundColor: Palette.track,
                      color: over ? Palette.coral : (c.spent == limit ? Palette.plum : Palette.mint),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
