import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:apprafa/main.dart';

void main() {
  testWidgets('AppRafa carga correctamente', (WidgetTester tester) async {
    await tester.pumpWidget(const AppRafa());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
