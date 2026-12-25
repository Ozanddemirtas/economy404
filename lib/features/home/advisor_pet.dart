import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../advisor/advisor.dart';
import '../advisor/advisor_view.dart';

/// Dokunulabilen ve sürüklenebilen danışman.
class AdvisorPet extends StatelessWidget {
  const AdvisorPet({
    super.key,
    required this.advisor,
    required this.pose,
    required this.motion,
    required this.onTap,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  static const width = 92.0;
  static const height = width / AdvisorView.aspect;

  final Advisor advisor;
  final AdvisorPose pose;
  final AdvisorMotion motion;
  final VoidCallback onTap;
  final VoidCallback onDragStart;
  final ValueChanged<Offset> onDragUpdate;
  final VoidCallback onDragEnd;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: t.advisorHint(advisor.name(t.localeName)),
      child: RawGestureDetector(
        behavior: HitTestBehavior.opaque,
        gestures: {
          // Listeyi kaydırmadan önce sürüklemeyi yakalar.
          ImmediateMultiDragGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<ImmediateMultiDragGestureRecognizer>(
                ImmediateMultiDragGestureRecognizer.new,
                (recognizer) => recognizer.onStart = (_) {
                  onDragStart();
                  return _PetDrag(onDragUpdate, onDragEnd);
                },
              ),
          TapGestureRecognizer: GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
            TapGestureRecognizer.new,
            (recognizer) => recognizer.onTap = onTap,
          ),
        },
        child: AdvisorView(advisor: advisor, pose: pose, motion: motion, width: width),
      ),
    );
  }
}

class _PetDrag extends Drag {
  _PetDrag(this.onUpdate, this.onDone);

  final ValueChanged<Offset> onUpdate;
  final VoidCallback onDone;

  @override
  void update(DragUpdateDetails details) => onUpdate(details.delta);

  @override
  void end(DragEndDetails details) => onDone();

  @override
  void cancel() => onDone();
}
