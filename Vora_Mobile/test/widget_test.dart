// Basic smoke test: the app boots and renders without throwing.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vora_mobile/app.dart';

void main() {
  testWidgets('VoraApp boots and shows a bootstrap indicator', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const VoraApp());
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
