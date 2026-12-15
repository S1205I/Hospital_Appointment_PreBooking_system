import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medibook/core/providers.dart';
import 'package:medibook/features/patient/presentation/patient_profile_screen.dart';
import 'package:medibook/models/app_notification.dart';
import 'package:medibook/models/app_user.dart';
import 'package:medibook/models/patient.dart';

void main() {
  const AppUser user = AppUser(
    id: 'patient-1',
    email: 'patient@example.test',
    displayName: 'Test Patient',
    role: UserRole.patient,
    active: true,
    mustChangePassword: false,
  );
  const Patient patient = Patient(
    id: 'patient-1',
    age: 35,
    phone: '5551234567',
    gender: 'female',
    bloodGroup: 'O+',
  );

  testWidgets('patient profile body renders without flex layout errors',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentAppUserProvider.overrideWith(
            (ref) => Stream<AppUser?>.value(user),
          ),
          notificationFeedProvider.overrideWith(
            (ref, userId) => Stream<List<AppNotification>>.value(
              const <AppNotification>[],
            ),
          ),
          patientProfileProvider.overrideWith(
            (ref, userId) async => patient,
          ),
        ],
        child: const MaterialApp(
          home: PatientProfileScreen(user: user),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Edit details'), findsOneWidget);
    expect(find.text('Delete account'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
