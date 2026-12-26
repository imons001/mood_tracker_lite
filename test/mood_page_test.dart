import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mood_tracker_lite/helpers/mood_data.dart';
import 'package:mood_tracker_lite/helpers/sleep_data.dart';
import 'package:mood_tracker_lite/helpers/trigger_data.dart';
import 'package:mood_tracker_lite/views/mood_page.dart';

void main() {
  // an iPhone-sized screen, with its notch and home bar
  Future<void> openMoodPage(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: MoodPage()));
  }

  // every item is on screen without scrolling
  void expectAllVisible(List<Map<String, dynamic>> items) {
    for (final item in items) {
      expect(
        find.text(item['label']).hitTestable(),
        findsWidgets,
        reason: '${item['label']} should be visible',
      );
    }
  }

  testWidgets('Next and Back move through the tabs', (tester) async {
    await openMoodPage(tester);
    expect(find.text('Log a Mood'), findsOneWidget);
    expect(find.text('Back').hitTestable(), findsNothing);
    expectAllVisible(mood);

    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('Trigger Trackers'), findsOneWidget);
    expectAllVisible(triggers);

    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('Next').hitTestable(), findsNothing);
    expectAllVisible(sleepers);

    await tester.tap(find.text('Back'));
    await tester.pump();
    expect(find.text('Trigger Trackers'), findsOneWidget);
  });

  testWidgets('the top bar jumps to a tab and circles open their sheet', (
    tester,
  ) async {
    await openMoodPage(tester);

    await tester.tap(find.text('Sleep'));
    await tester.pump();
    await tester.tap(find.text('Good Sleep'));
    await tester.pumpAndSettle();
    expect(find.text('Log this sleep'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Triggers'));
    await tester.pump();
    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();
    expect(find.text('Log this trigger'), findsOneWidget);
  });
}
