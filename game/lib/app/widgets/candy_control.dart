import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:game/app/theme/app_colors.dart';
import 'package:game/app/theme/home_sizes.dart';
import 'package:game/app/widgets/tap_feedback.dart';

class CandyControl extends StatefulWidget {
  const CandyControl({
    super.key,
    required this.child,
    required this.onPressed,
    required this.color,
    required this.borderColor,
    this.height = HomeSizes.controlHeight,
    this.selected,
    this.label,
    this.glossy = false,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final Color color;
  final Color borderColor;
  final double height;
  final bool? selected;
  final String? label;
  final bool glossy;

  @override
  State<CandyControl> createState() => _CandyControlState();
}

class _CandyControlState extends State<CandyControl> {
  bool _pressed = false;
  bool _focused = false;

  void _activate() {
    if (widget.onPressed == null) return;
    playTapFeedback(context);
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: widget.onPressed != null,
    selected: widget.selected,
    label: widget.label,
    child: FocusableActionDetector(
      enabled: widget.onPressed != null,
      onShowFocusHighlight: (value) => setState(() => _focused = value),
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            _activate();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed == null ? null : _activate,
        onTapDown: widget.onPressed == null
            ? null
            : (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: _ControlSurface(
          control: widget,
          pressed: _pressed,
          focused: _focused,
        ),
      ),
    ),
  );
}

class _ControlSurface extends StatelessWidget {
  const _ControlSurface({
    required this.control,
    required this.pressed,
    required this.focused,
  });

  final CandyControl control;
  final bool pressed;
  final bool focused;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: HomeSizes.pressDuration,
    constraints: BoxConstraints(
      minWidth: HomeSizes.tapTarget,
      minHeight: control.height,
    ),
    padding: EdgeInsets.symmetric(
      horizontal: HomeSizes.controlPadding.dx,
      vertical: HomeSizes.controlPadding.dy,
    ),
    transform: Matrix4.translationValues(0, pressed ? HomeSizes.shadow : 0, 0),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.lighten(control.color, HomeSizes.selectedLight),
          control.color,
        ],
      ),
      borderRadius: BorderRadius.circular(HomeSizes.radius),
      border: Border.all(
        color: focused ? AppColors.ink : control.borderColor,
        width: HomeSizes.border,
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.darken(control.borderColor, HomeSizes.shadowShade),
          offset: Offset(0, pressed ? 0 : HomeSizes.shadow),
        ),
      ],
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        // Shine over the control, behind its label
        if (control.glossy) const Positioned.fill(child: _Gloss()),
        control.child,
      ],
    ),
  );
}

class _Gloss extends StatelessWidget {
  const _Gloss();

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: FractionallySizedBox(
      heightFactor: HomeSizes.highlightHeight,
      widthFactor: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(HomeSizes.radius),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.white.withValues(alpha: HomeSizes.highlightOpacity),
              AppColors.white.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    ),
  );
}
