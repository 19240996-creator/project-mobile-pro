// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:magenta/main.dart';

void main() {
  testWidgets('can switch between login and register forms', (WidgetTester tester) async {
    await tester.pumpWidget(const MagentaApp());

    expect(find.text('Masuk ke akunmu'), findsOneWidget);

    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Buat akun baru'), findsOneWidget);

    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke akunmu'), findsOneWidget);
  });

  testWidgets('logs in and opens the internship dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const MagentaApp());

    await tester.enterText(find.byType(TextFormField).at(0), 'demo@karawang.id');
    await tester.enterText(find.byType(TextFormField).at(1), 'karawang123');
    final Finder loginButton = find.byKey(const ValueKey<String>('login-submit'));
    await tester.scrollUntilVisible(
      loginButton,
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(find.text('Karawang Career Finder'), findsOneWidget);
    expect(find.text('Halo, Raka · Mahasiswa'), findsOneWidget);
    expect(find.text('Daftar peluang terbaik'), findsOneWidget);
  });

  testWidgets('logs in as admin and opens admin dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const MagentaApp());

    await tester.enterText(find.byType(TextFormField).at(0), 'admin@karawang.id');
    await tester.enterText(find.byType(TextFormField).at(1), 'admin123');
    final Finder loginButton = find.byKey(const ValueKey<String>('login-submit'));
    await tester.scrollUntilVisible(
      loginButton,
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(find.text('Dashboard Admin'), findsOneWidget);
    expect(find.textContaining('Halo, Admin SIAGA INDUSTRI.'), findsOneWidget);
    expect(find.text('Aksi Cepat Admin'), findsOneWidget);
  });
}
