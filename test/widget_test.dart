import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medi_care_frontend/main.dart';

void main() {
  testWidgets('HomePage renders redesigned Deep Navy Medi-Care UI', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MediCareApp());

    expect(find.text('Medi-Care'), findsOneWidget);
    expect(find.text('Welcome to Medi-Care'), findsOneWidget);
    expect(find.text('Personal Health Hub'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Appointments'), findsOneWidget);
    expect(find.text('Find Doctors'), findsOneWidget);
    expect(find.text('Prescriptions'), findsOneWidget);
    expect(find.text('Health Records'), findsOneWidget);
    expect(find.text('No upcoming appointments'), findsOneWidget);
    expect(find.text('24/7 Care Support'), findsOneWidget);
    expect(find.bySemanticsLabel('Medi-Care nurse illustration'), findsOneWidget);

    await tester.tap(find.text('Book Appointment'));
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
