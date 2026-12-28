import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:lazervault/core/utils/festive_season.dart';

/// A small dancing Santa shown beside the dashboard avatar during the holiday
/// season. It DATE-GATES itself: off-season it renders nothing (an empty box),
/// so the dashboard header is untouched for most of the year and the element
/// disappears on its own after the 4th of January with no server job to run.
///
/// "Dancing" = a looping sway + tilt + little bounce, which reads as a dance at
/// this size without needing a Lottie asset or any network image.
class ChristmasDance extends StatefulWidget {
  final double size;
  const ChristmasDance({super.key, this.size = 24});

  @override
  State<ChristmasDance> createState() => _ChristmasDanceState();
}

class _ChristmasDanceState extends State<ChristmasDance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The whole feature is a no-op outside the holiday window.
    if (!FestiveSeason.showChristmas) return const SizedBox.shrink();

    return Semantics(
      label: 'Season\'s greetings',
      child: SizedBox(
        width: widget.size + 8,
        height: widget.size + 8,
        child: Center(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, child) {
              final p = _c.value * 2 * math.pi;
              final sway = math.sin(p) * 2.2; // left-right
              final bounce = -(math.sin(p * 2).abs()) * 2.0; // little hops
              final tilt = math.sin(p) * 0.18; // rock side to side
              return Transform.translate(
                offset: Offset(sway, bounce),
                child: Transform.rotate(angle: tilt, child: child),
              );
            },
            child: Text(
              '\u{1F385}', // 🎅
              style: TextStyle(fontSize: widget.size),
            ),
          ),
        ),
      ),
    );
  }
}
