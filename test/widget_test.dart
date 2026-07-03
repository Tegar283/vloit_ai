import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('Login Screen tampil dengan benar', (WidgetTester tester) async {
    await tester.pumpWidget(const VloitAI());

    expect(find.text('Selamat Datang'), findsOneWidget);

    expect(find.text('Masuk'), findsOneWidget);

    expect(find.byIcon(Icons.email_outlined), findsOneWidget);

    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
  });

  testWidgets('Checkbox dapat ditemukan', (WidgetTester tester) async {
    await tester.pumpWidget(const VloitAI());

    expect(find.byType(Checkbox), findsOneWidget);
  });

  testWidgets('Tombol login tersedia', (WidgetTester tester) async {
    await tester.pumpWidget(const VloitAI());

    expect(find.widgetWithText(ElevatedButton, 'Masuk'), findsOneWidget);
  });
}
