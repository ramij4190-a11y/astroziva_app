import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astroziva_app/main.dart';

void main() {
  testWidgets('AstroZivaApp renders', (WidgetTester tester) async {
    await tester.pumpWidget(const AstroZivaApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
