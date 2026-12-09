import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astroziva_app/core/app_data.dart';
import 'package:astroziva_app/main.dart';

void main() {
  setUp(() {
    SyncRepository.testLoader = () async => const AstroZivaSyncData(
          astrologers: [],
          mandirs: [],
          blogs: [],
          questionPackages: [],
          faqs: [
            {'q': 'Is AstroZiva private?', 'a': 'Yes, 100% private and encrypted.'},
          ],
        );
  });

  tearDown(() {
    SyncRepository.testLoader = null;
  });

  testWidgets('AstroZivaApp renders cleanly on phone and desktop viewports', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const AstroZivaApp());
    await tester.pumpAndSettle();
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text("Talk to India's Best\nVedic Astrologers"), findsOneWidget);

    tester.view.physicalSize = const Size(800, 600);
    await tester.pumpWidget(const AstroZivaApp());
    await tester.pumpAndSettle();
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
