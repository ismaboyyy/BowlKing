import 'package:flutter/widgets.dart';

/// [maxLines] 1 shrinks the text to fit its width; null lets it wrap.
class OutlinedText extends StatelessWidget {
  const OutlinedText(
    this.text, {
    super.key,
    required this.style,
    required this.color,
    required this.outlineColor,
    required this.outlineWidth,
    this.shadowColor,
    this.shadowOffset = Offset.zero,
    this.maxLines = 1,
    this.textAlign = TextAlign.center,
  });

  final String text;
  final TextStyle style;
  final Color color;
  final Color outlineColor;
  final double outlineWidth;
  final Color? shadowColor;
  final Offset shadowOffset;
  final int? maxLines;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final shadowColor = this.shadowColor;
    // The stroke is centered on the glyph edge and the fill covers its inner
    // half, so it is drawn twice as wide as the visible outline.
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = outlineWidth * 2
      ..strokeJoin = StrokeJoin.round
      ..color = outlineColor;
    final layers = Stack(
      children: [
        // Outline and shadow behind the letters, hidden from screen readers
        ExcludeSemantics(
          child: Text(
            text,
            maxLines: maxLines,
            textAlign: textAlign,
            style: style.copyWith(
              foreground: outline,
              shadows: [
                if (shadowColor != null)
                  Shadow(color: shadowColor, offset: shadowOffset),
              ],
            ),
          ),
        ),
        // Letters on top of the outline
        Text(
          text,
          maxLines: maxLines,
          textAlign: textAlign,
          style: style.copyWith(color: color),
        ),
      ],
    );
    if (maxLines != 1) return layers;
    return FittedBox(fit: BoxFit.scaleDown, child: layers);
  }
}
