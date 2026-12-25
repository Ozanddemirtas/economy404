import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'advisor.dart';

enum AdvisorMotion { idle, hop, hit }

/// Danışmanın çizimine dokunan tek yer. Çizim değişince yalnız dosyalar değişir.
class AdvisorView extends StatefulWidget {
  const AdvisorView({
    super.key,
    required this.advisor,
    required this.pose,
    this.motion = AdvisorMotion.idle,
    this.width = 92,
  });

  final Advisor advisor;
  final AdvisorPose pose;
  final AdvisorMotion motion;
  final double width;

  /// Bütün pozların ortak tuval oranı.
  static const aspect = 672 / 732;

  @override
  State<AdvisorView> createState() => _AdvisorViewState();
}

class _AdvisorViewState extends State<AdvisorView> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  Timer? _blinkTimer;
  bool _blinking = false;
  bool _still = false;

  static const _durations = {
    AdvisorMotion.idle: Duration(milliseconds: 2400),
    AdvisorMotion.hop: Duration(milliseconds: 1000),
    // Yarısı yukarı, yarısı aşağı: 170 ms.
    AdvisorMotion.hit: Duration(milliseconds: 340),
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    for (final pose in AdvisorPose.values) {
      precacheImage(AssetImage(widget.advisor.poseAsset(pose)), context, onError: (_, _) {});
    }
    _restart();
  }

  @override
  void didUpdateWidget(AdvisorView old) {
    super.didUpdateWidget(old);
    if (old.motion != widget.motion || old.pose != widget.pose) _restart();
  }

  void _restart() {
    _blinkTimer?.cancel();
    _blinking = false;
    if (_still) {
      _controller.stop();
      _controller.value = 0;
      return;
    }
    _controller
      ..duration = _durations[widget.motion]!
      ..repeat();
    if (widget.motion == AdvisorMotion.idle && widget.pose == AdvisorPose.selam) _scheduleBlink();
  }

  void _scheduleBlink() {
    _blinkTimer = Timer(Duration(milliseconds: _blinking ? 180 : 3600), () {
      setState(() => _blinking = !_blinking);
      _scheduleBlink();
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final wave = (1 - math.cos(t * 2 * math.pi)) / 2;
        var pose = _blinking ? AdvisorPose.gozKirp : widget.pose;
        final transform = Matrix4.identity();
        if (!_still) {
          switch (widget.motion) {
            case AdvisorMotion.idle:
              transform.scaleByDouble(1 + .015 * wave, 1 - .018 * wave, 1, 1);
            case AdvisorMotion.hop:
              transform
                ..translateByDouble(0, -widget.width * .12 * wave, 0, 1)
                ..scaleByDouble(1.04 - .07 * wave, .95 + .09 * wave, 1, 1);
            case AdvisorMotion.hit:
              pose = t < .5 ? AdvisorPose.vurYukari : AdvisorPose.vurAsagi;
              transform.rotateZ((-3 - 4 * wave) * math.pi / 180);
          }
        }
        return Transform(
          transform: transform,
          alignment: Alignment.bottomCenter,
          child: Image.asset(
            widget.advisor.poseAsset(pose),
            width: widget.width,
            height: widget.width / AdvisorView.aspect,
            gaplessPlayback: true,
            excludeFromSemantics: true,
            errorBuilder: (context, _, _) => SizedBox(
              width: widget.width,
              height: widget.width / AdvisorView.aspect,
              child: const Icon(Icons.pets),
            ),
          ),
        );
      },
    );
  }
}
