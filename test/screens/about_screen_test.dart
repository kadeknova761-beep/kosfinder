import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/screens/publik/about_screen.dart';

void main() {
  testWidgets('US07-AC1: AboutScreen menampilkan NIM dan nama',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AboutScreen()),
    );

    expect(find.text('2415051117 - nova'), findsOneWidget);
  });
}
