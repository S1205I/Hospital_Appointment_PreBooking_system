import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medibook/core/providers.dart';
import 'package:medibook/core/utils/doctor_schedule.dart';
import 'package:medibook/features/patient/presentation/patient_book_appointment_screen.dart';
import 'package:medibook/models/doctor.dart';

void main() {
  testWidgets('defaults to a date with a future bookable slot', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(240, 588);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final DateTime hospitalNow = DoctorSchedule.hospitalNow();
    final int currentMinutes = hospitalNow.hour * 60 + hospitalNow.minute;
    final int endMinutes = (currentMinutes ~/ 30) * 30;
    final int scheduleEnd = endMinutes == 0 ? 30 : endMinutes;
    final int scheduleStart = scheduleEnd - 30;
    String formatTime(int minutes) =>
        '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
        '${(minutes % 60).toString().padLeft(2, '0')}';

    final Doctor doctor = Doctor(
      id: 'doctor-1',
      displayName: 'Dr. Karthik',
      departmentId: 'department-1',
      departmentName: 'General Medicine',
      specialty: 'General Physician',
      consultationFee: 300,
      active: true,
      experienceYears: 8,
      availableDays: const <String>[
        'Mon',
        'Tue',
        'Wed',
        'Thu',
        'Fri',
        'Sat',
        'Sun',
      ],
      availabilityStartTime: formatTime(scheduleStart),
      availabilityEndTime: formatTime(scheduleEnd),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          patientDoctorProvider(doctor.id).overrideWith((ref) async => doctor),
          patientBlockedDoctorSlotsProvider.overrideWith(
            (ref, window) async => <int>{},
          ),
        ],
        child: MaterialApp(
          home: PatientBookAppointmentScreen(doctorId: doctor.id),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final List<OutlinedButton> availableSlots = tester
        .widgetList<OutlinedButton>(find.byType(OutlinedButton))
        .where((OutlinedButton button) => button.onPressed != null)
        .toList();
    expect(availableSlots, isNotEmpty);
    expect(find.text('Select Time Slot'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
