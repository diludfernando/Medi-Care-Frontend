import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medi_care_frontend/main.dart';

void main() {
  testWidgets(
    'App plays Medi-Care logo intro animation then transitions to HomePage',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MediCareApp());

      expect(find.bySemanticsLabel('Medi-Care animated logo'), findsOneWidget);
      expect(find.bySemanticsLabel('MEDICARE'), findsOneWidget);
      expect(find.text('Your Health App'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      // Complete the intro animation (2450ms) + hold (550ms) + glide transition (550ms)
      await tester.pump(const Duration(milliseconds: 2450));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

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
      expect(
        find.bySemanticsLabel('Medi-Care nurse illustration'),
        findsOneWidget,
      );

      await tester.tap(find.text('Book Appointment'));
      await tester.pump();
      expect(find.byType(SnackBar), findsOneWidget);
    },
  );
}
