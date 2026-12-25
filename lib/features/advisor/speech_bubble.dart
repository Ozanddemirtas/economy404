import 'package:flutter/material.dart';

import '../../app/theme.dart';

class SpeechBubble extends StatelessWidget {
  const SpeechBubble({super.key, required this.text, this.child});

  final String text;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(18)),
        boxShadow: [BoxShadow(color: Palette.track, offset: Offset(0, 5))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(text, style: body(15, 800)), ?child],
      ),
    ),
  );
}
