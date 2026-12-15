import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medibook/core/providers.dart';
import 'package:medibook/features/admin/presentation/admin_appointments_screen.dart';
import 'package:medibook/models/admin_appointment.dart';
import 'package:medibook/models/app_user.dart';
import 'package:medibook/models/doctor.dart';

void main() {
  testWidgets('admin appointments empty state renders on a phone viewport',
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
          adminAppointmentsProvider.overrideWith(
            (ref, filters) async => const <AdminAppointment>[],
          ),
          adminDoctorsProvider.overrideWith(
            (ref) async => const <Doctor>[],
          ),
        ],
        child: const MaterialApp(
          home: AdminAppointmentsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('All Appointments'), findsOneWidget);
    expect(find.text('No appointments yet'), findsOneWidget);
    expect(
      tester.getSize(find.byType(SafeArea).first).height,
      greaterThan(0),
    );
    expect(tester.takeException(), isNull);
  });
}
