import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/pages/game/throw_animation.dart';
import 'package:game/domain/entities/ball_weight.dart';
import 'package:game/domain/entities/pin_layout.dart';

const Duration _step = Duration(milliseconds: 16);

Widget _throw(List<String> calls, {Key? key, Set<int> knocked = const {1}}) =>
    ThrowAnimation(
      key: key,
      standingPins: PinLayout(10).spots,
      knockedPins: knocked,
      ballLine: (start: 0.5, end: 0.45),
      weight: BallWeight.medium,
      onRelease: () => calls.add('release'),
      onPinsReached: () => calls.add('pins'),
      onHeroShown: () => calls.add('hero'),
    );

Future<void> _play(WidgetTester tester, Duration duration) async {
  for (var elapsed = Duration.zero; elapsed < duration; elapsed += _step) {
    await tester.pump(_step);
  }
}

void main() {
  group('ThrowAnimation', () {
    testWidgets('fires the release right after the first frame', (
      tester,
    ) async {
      final calls = <String>[];
      await tester.pumpWidget(_throw(calls));

      expect(calls, ['release']);
    });

    testWidgets('fires each callback once, in order', (tester) async {
      final calls = <String>[];
      await tester.pumpWidget(_throw(calls));
      await _play(tester, throwDuration * 2);

      expect(calls, ['release', 'pins', 'hero']);
    });

    testWidgets('reaches the pins before the hero text', (tester) async {
      final calls = <String>[];
      await tester.pumpWidget(_throw(calls));
      await _play(tester, throwDuration * 0.42);

      expect(calls, ['release', 'pins']);
    });

    testWidgets('fires nothing after dispose', (tester) async {
      final calls = <String>[];
      await tester.pumpWidget(_throw(calls));
      await _play(tester, throwDuration * 0.2);
      await tester.pumpWidget(const SizedBox());
      await _play(tester, throwDuration);

      expect(calls, ['release']);
    });

    testWidgets('starts over with a new key', (tester) async {
      final calls = <String>[];
      await tester.pumpWidget(_throw(calls, key: const ValueKey(1)));
      await _play(tester, throwDuration);
      await tester.pumpWidget(_throw(calls, key: const ValueKey(2)));
      await _play(tester, throwDuration);

      expect(calls, ['release', 'pins', 'hero', 'release', 'pins', 'hero']);
    });

    testWidgets('plays a strike and a gutter to the end', (tester) async {
      for (final knocked in [
        {for (var i = 1; i <= 10; i++) i},
        <int>{},
      ]) {
        final calls = <String>[];
        await tester.pumpWidget(_throw(calls, knocked: knocked));
        await _play(tester, throwDuration);

        expect(tester.takeException(), isNull);
        expect(calls, ['release', 'pins', 'hero']);
        await tester.pumpWidget(const SizedBox());
      }
    });
  });
}
