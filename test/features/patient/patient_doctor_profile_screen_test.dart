import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:medibook/core/providers.dart';
import 'package:medibook/features/patient/presentation/patient_doctor_profile_screen.dart';
import 'package:medibook/models/doctor.dart';

void main() {
  testWidgets('shows doctor data and opens booking from the profile', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(240, 588);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const Doctor doctor = Doctor(
      id: 'doctor-1',
      displayName: 'Dr. Arun Menon',
      departmentId: 'department-1',
      departmentName: 'Apollo Care',
      specialty: 'Cardiology',
      consultationFee: 7800,
      active: true,
      experienceYears: 14,
      availableDays: <String>['Mon', 'Tue', 'Wed', 'Fri', 'Sat'],
      availabilityStartTime: '09:00',
      availabilityEndTime: '17:00',
    );
    final GoRouter router = GoRouter(
      initialLocation: '/patient/doctors/doctor-1',
      routes: [
        GoRoute(
          path: '/patient/doctors/:doctorId',
          builder: (BuildContext context, GoRouterState state) =>
              PatientDoctorProfileScreen(
            doctorId: state.pathParameters['doctorId']!,
          ),
        ),
        GoRoute(
          path: '/patient/doctors/:doctorId/book',
          builder: (BuildContext context, GoRouterState state) =>
              const Scaffold(body: Text('Booking route opened')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          patientDoctorProvider('doctor-1').overrideWith((ref) async => doctor),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(
        tester.getSize(find.byType(Scrollable).first).height, greaterThan(0));
    expect(tester.takeException(), isNull);
    expect(find.text('Doctor Profile'), findsOneWidget);
    expect(find.text('Book Appointment'), findsOneWidget);
    final Finder doctorName = find.text('Dr. Arun Menon', skipOffstage: false);
    await tester.ensureVisible(doctorName);
    await tester.pumpAndSettle();
    expect(doctorName, findsOneWidget);
    expect(
      find.text('Specialization', skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('Experience', skipOffstage: false), findsOneWidget);
    expect(find.text('14 years', skipOffstage: false), findsOneWidget);
    expect(find.text('Available days', skipOffstage: false), findsOneWidget);

    final Finder bookingButton = find.text(
      'Book Appointment',
      skipOffstage: false,
    );
    await tester.ensureVisible(bookingButton);
    await tester.tap(bookingButton);
    await tester.pumpAndSettle();

    expect(find.text('Booking route opened'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
