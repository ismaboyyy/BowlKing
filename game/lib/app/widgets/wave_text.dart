import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:game/app/widgets/outlined_text.dart';

const Duration firstWaveDelay = Duration(milliseconds: 2_500);
const Duration _letterDelay = Duration(milliseconds: 50);
const Duration _letterPulse = Duration(milliseconds: 400);
const Duration _wavePause = Duration(milliseconds: 900);

const double _letterGrowth = 0.15;

const double _wordGap = 0.25;

/// Outlined text whose letters grow and shrink one after another, on a loop.
/// It wraps only between words; a word too wide for the line shrinks to fit.
class WaveText extends StatefulWidget {
  const WaveText(
    this.text, {
    super.key,
    required this.style,
    required this.color,
    required this.outlineColor,
    required this.outlineWidth,
    this.shadowColor,
    this.shadowOffset = Offset.zero,
    this.delay = firstWaveDelay,
  });

  final String text;
  final Duration delay;
  final TextStyle style;
  final Color color;
  final Color outlineColor;
  final double outlineWidth;
  final Color? shadowColor;
  final Offset shadowOffset;

  @override
  State<WaveText> createState() => _WaveTextState();
}

class _WaveTextState extends State<WaveText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: _cycleOf(widget.text),
  );
  late final Timer _firstWave;

  @override
  void initState() {
    super.initState();
    _firstWave = Timer(widget.delay, _wave.repeat);
  }

  @override
  void didUpdateWidget(WaveText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text == widget.text) return;
    _wave.duration = _cycleOf(widget.text);
    if (!_firstWave.isActive) _wave.repeat();
  }

  @override
  void dispose() {
    _firstWave.cancel();
    _wave.dispose();
    super.dispose();
  }

  Duration _cycleOf(String text) =>
      _letterDelay * text.replaceAll(' ', '').characters.length +
      _letterPulse +
      _wavePause;

  double _scaleOf(int letter) {
    final elapsed = _wave.duration! * _wave.value - _letterDelay * letter;
    final phase = elapsed.inMicroseconds / _letterPulse.inMicroseconds;
    if (phase <= 0 || phase >= 1) return 1;
    return 1 + _letterGrowth * sin(pi * phase);
  }

  @override
  Widget build(BuildContext context) {
    var letter = 0;
    final words = [
      for (final word in widget.text.split(' '))
        [for (final character in word.characters) (character, letter++)],
    ];
    return Semantics(
      label: widget.text,
      container: true,
      child: ExcludeSemantics(
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: widget.style.fontSize! * _wordGap,
          children: [
            // One word per group, so lines only break between words
            for (final word in words)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Each letter grows in turn, so a wave runs through the title
                    for (final (character, index) in word)
                      AnimatedBuilder(
                        animation: _wave,
                        builder: (context, child) => Transform.scale(
                          scale: _scaleOf(index),
                          alignment: Alignment.bottomCenter,
                          child: child,
                        ),
                        child: OutlinedText(
                          character,
                          style: widget.style,
                          color: widget.color,
                          outlineColor: widget.outlineColor,
                          outlineWidth: widget.outlineWidth,
                          shadowColor: widget.shadowColor,
                          shadowOffset: widget.shadowOffset,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
