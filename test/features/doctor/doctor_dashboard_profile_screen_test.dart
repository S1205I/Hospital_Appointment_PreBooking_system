import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medibook/core/providers.dart';
import 'package:medibook/features/doctor/presentation/doctor_home_screen.dart';
import 'package:medibook/features/doctor/presentation/doctor_profile_screen.dart';
import 'package:medibook/models/app_user.dart';
import 'package:medibook/models/doctor.dart';
import 'package:medibook/models/doctor_dashboard_data.dart';

void main() {
  const AppUser doctorUser = AppUser(
    id: 'doctor-1',
    email: 'doctor@example.test',
    displayName: 'Dr. Arun Menon',
    role: UserRole.doctor,
    active: true,
    mustChangePassword: false,
  );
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

  testWidgets('doctor dashboard renders metrics without layout errors', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentAppUserProvider.overrideWith(
            (ref) => Stream<AppUser?>.value(null),
          ),
          doctorDashboardProvider(doctorUser.id).overrideWith(
            (ref) async => DoctorDashboardData(
              todayAppointments: const [],
              totalPatients: 7,
              pendingRequests: 2,
            ),
          ),
        ],
        child: const MaterialApp(
          home: DoctorHomeScreen(user: doctorUser),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final Finder dashboardScrollView = find.byType(Scrollable).first;
    expect(tester.getSize(dashboardScrollView).height, greaterThan(0));
    final Finder appointmentsLabel = find.text(
      "Today's appointments",
      skipOffstage: false,
    );
    await tester.ensureVisible(appointmentsLabel);
    await tester.pumpAndSettle();
    expect(appointmentsLabel, findsOneWidget);
    expect(
      find.text('Total patients', skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.text('Pending requests', skipOffstage: false),
      findsOneWidget,
    );
    final Finder emptySchedule = find.text(
      'No appointments scheduled for today.',
      skipOffstage: false,
    );
    await tester.scrollUntilVisible(
      emptySchedule,
      120,
      scrollable: dashboardScrollView,
    );
    await tester.pumpAndSettle();
    expect(emptySchedule, findsOneWidget);
  });

  testWidgets('doctor profile renders account details', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentAppUserProvider.overrideWith(
            (ref) => Stream<AppUser?>.value(null),
          ),
          doctorProfileProvider(doctorUser.id).overrideWith(
            (ref) async => doctor,
          ),
        ],
        child: const MaterialApp(
          home: DoctorProfileScreen(user: doctorUser),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(Scrollable).first).height,
      greaterThan(0),
    );
    final Finder doctorName = find.text(
      'Dr. Arun Menon',
      skipOffstage: false,
    );
    await tester.ensureVisible(doctorName);
    await tester.pumpAndSettle();
    expect(doctorName, findsOneWidget);
    expect(find.text('Specialization', skipOffstage: false), findsOneWidget);
    expect(
      find.text('Cardiology', skipOffstage: false).first,
      findsOneWidget,
    );
    expect(find.text('Experience', skipOffstage: false), findsOneWidget);
    expect(find.text('Available days', skipOffstage: false), findsOneWidget);
  });
}
