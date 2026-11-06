import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game/app/l10n/app_localizations.dart';
import 'package:game/app/theme/game_sizes.dart';
import 'package:game/app/widgets/scorecard_view.dart';
import 'package:game/domain/entities/game_settings.dart';
import 'package:game/domain/entities/scorecard.dart';

Scorecard _play(List<int> balls, {int frames = 10}) {
  var scorecard = Scorecard(GameSettings(frameCount: frames));
  for (final ball in balls) {
    scorecard = scorecard.addBall(ball);
  }
  return scorecard;
}

void main() {
  for (final language in ['en', 'fr']) {
    Future<void> pumpCard(
      WidgetTester tester,
      Scorecard scorecard, {
      double width = 390,
    }) async {
      await tester.binding.setSurfaceSize(Size(width, 300));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: ScorecardView(scorecard: scorecard),
            ),
          ),
        ),
      );
    }

    testWidgets('shows marks and final totals in $language', (tester) async {
      await pumpCard(tester, _play([7, 2, 10, 8, 1, 9, 1, 10, 7]));

      expect(find.text('72'), findsOneWidget);
      // The total of frame 1, and the number of frame 9, not played yet.
      expect(find.text('9'), findsNWidgets(2));
      expect(find.text('X'), findsNWidgets(2));
      expect(find.text('28'), findsOneWidget);
      expect(find.text('81'), findsOneWidget);
      expect(find.text('37'), findsOneWidget);
      expect(find.text('9/'), findsOneWidget);
      expect(find.text('57'), findsOneWidget);
      // The first ball of frame 6, and the number of frame 7.
      expect(find.text('7'), findsNWidgets(2));
      expect(find.text('6'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('numbers the frames not played yet in $language', (
      tester,
    ) async {
      await pumpCard(tester, _play([]));
      for (var frame = 1; frame <= 10; frame++) {
        expect(find.text('$frame'), findsOneWidget);
      }
      await pumpCard(tester, _play([10]));
      expect(find.text('1'), findsNothing);
      expect(find.text('X'), findsOneWidget);
    });

    testWidgets('shows three marks in the last frame in $language', (
      tester,
    ) async {
      await pumpCard(tester, _play(List.filled(12, 10)));
      expect(find.text('XXX'), findsOneWidget);
      expect(find.text('300'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps the cell size and centers the row in $language', (
      tester,
    ) async {
      for (final (frames, width) in [
        (1, GameSizes.lastCellWidth),
        (10, GameSizes.cellWidth),
      ]) {
        await pumpCard(tester, _play([], frames: frames));
        final cell = find.byKey(const ValueKey('frame-0'));
        expect(tester.getSize(cell).width, width);
        final row = tester.getRect(find.byType(Row).first);
        final card = tester.getRect(find.byType(ScorecardView));
        expect(row.center.dx, moreOrLessEquals(card.center.dx));
      }
    });

    testWidgets('shrinks 10 frames to fit a narrow screen in $language', (
      tester,
    ) async {
      await pumpCard(tester, _play(List.filled(12, 10)), width: 320);
      final row = tester.getRect(find.byType(Row).first);
      expect(row.width, lessThanOrEqualTo(320 - 2 * 16));
      expect(tester.takeException(), isNull);
    });
  }
}
