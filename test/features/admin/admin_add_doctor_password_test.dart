import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medibook/core/providers.dart';
import 'package:medibook/features/admin/presentation/admin_add_doctor_screen.dart';
import 'package:medibook/models/department.dart';

void main() {
  const Department department = Department(
    id: '00000000-0000-4000-8000-000000000001',
    name: 'Cardiology',
    active: true,
    consultationFee: 600,
    doctorCount: 0,
  );
  testWidgets('temporary password is generated without admin input',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminDepartmentsProvider.overrideWith(
            (ref) async => const <Department>[department],
          ),
        ],
        child: const MaterialApp(
          home: AdminAddDoctorScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final Finder credentialsNote = find.text(
      'A secure temporary password is generated automatically and shown once '
      'after the account is created. The doctor must change it at first login.',
    );
    await tester.scrollUntilVisible(
      credentialsNote,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(credentialsNote, findsOneWidget);
    expect(find.text('Generate'), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('doctor-temporary-password')),
      findsNothing,
    );
  });
}
