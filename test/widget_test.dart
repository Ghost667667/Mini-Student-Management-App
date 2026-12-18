import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_manager/main.dart';

void main() {
  testWidgets('shows starter students and filters them by name',
      (tester) async {
    await tester.pumpWidget(const StudentManagerApp());

    expect(find.text('Ahmad'), findsOneWidget);
    expect(find.text('Siti'), findsOneWidget);
    expect(find.text('Daniel'), findsOneWidget);

    // Default test window (800 px) uses the narrow layout, where the search
    // box is the only text field on screen.
    await tester.enterText(find.byType(TextField), 'siti');
    await tester.pump();

    expect(find.text('Siti'), findsOneWidget);
    expect(find.text('Ahmad'), findsNothing);
    expect(find.text('Daniel'), findsNothing);
  });
}
