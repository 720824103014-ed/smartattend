import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_food_face_app/main.dart';

void main() {
  testWidgets('Hostel Food Attendance App launches without crashing', (tester) async {
    await tester.pumpWidget(const HostelFoodAttendanceApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
