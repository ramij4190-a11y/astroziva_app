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
          faqs: [{'q': 'Is AstroZiva private?', 'a': 'Yes, 100% private.'}],
        );
    SyncRepository.testPujaLoader = () async => const PujaSyncData(
          pujas: [],
          temples: [],
          chadhawas: [],
          faqs: [{'q': 'How does Sankalp work?', 'a': 'Chanted live with your Gotra.'}],
        );
  });

  tearDown(() {
    SyncRepository.testLoader = null;
    SyncRepository.testPujaLoader = null;
  });

  testWidgets('Portal Choice opens Astrology and Puja worlds with top switcher', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const AstroZivaApp());
    await tester.pumpAndSettle();

    expect(find.text('Choose Your Sacred Path'), findsOneWidget);
    expect(find.text('Astrology'), findsOneWidget);
    expect(find.text('Puja & Chadhawa'), findsOneWidget);

    await tester.tap(find.text('Enter Puja Home  →'));
    await tester.pumpAndSettle();
    expect(find.text("Book Sacred Temple\nPujas in Your Gotra"), findsOneWidget);

    await tester.tap(find.text('✨ Astrology'));
    await tester.pumpAndSettle();
    expect(find.text("Talk to India's Best\nVedic Astrologers"), findsOneWidget);
  });
}
