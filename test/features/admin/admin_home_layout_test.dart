import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medibook/core/providers.dart';
import 'package:medibook/features/admin/presentation/admin_home_screen.dart';
import 'package:medibook/models/admin_dashboard_metrics.dart';
import 'package:medibook/models/app_user.dart';
import 'package:medibook/models/appointment.dart';

void main() {
  const AppUser user = AppUser(
    id: 'admin-1',
    email: 'admin@example.test',
    displayName: 'Test Admin',
    role: UserRole.admin,
    active: true,
    mustChangePassword: false,
  );
  final AdminDashboardMetrics metrics = AdminDashboardMetrics(
    totalPatients: 8,
    totalDoctors: 3,
    dailyAppointments: List<DailyAppointmentCount>.generate(
      7,
      (int index) => DailyAppointmentCount(
        date: DateTime(2026, 12, 14).subtract(Duration(days: 6 - index)),
        count: index,
      ),
    ),
    todayStatusCounts: <AppointmentStatus, int>{
      for (final AppointmentStatus status in AppointmentStatus.values)
        status: 0,
    },
  );

  testWidgets('admin dashboard content renders on a phone-sized viewport',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(288, 565);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentAppUserProvider.overrideWith(
            (ref) => Stream<AppUser?>.value(null),
          ),
          adminDashboardMetricsProvider.overrideWith(
            (ref) => Stream<AdminDashboardMetrics>.value(metrics),
          ),
        ],
        child: const MaterialApp(
          home: AdminHomeScreen(user: user),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hospital Overview'), findsOneWidget);
    expect(find.text('Total patients'), findsOneWidget);
    expect(find.text('Add Doctor'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
