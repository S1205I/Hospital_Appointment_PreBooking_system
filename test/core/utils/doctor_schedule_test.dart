import 'package:flutter_test/flutter_test.dart';
import 'package:medibook/core/utils/doctor_schedule.dart';
import 'package:medibook/models/doctor.dart';

void main() {
  group('DoctorSchedule', () {
    test('uses the hospital calendar date for the seven-day window', () {
      final List<DateTime> dates = DoctorSchedule.nextSevenDays(
        now: DateTime.utc(2027, 1, 3, 19),
      );

      expect(dates, hasLength(7));
      expect(dates.first, DateTime.utc(2027, 1, 4));
      expect(dates.last, DateTime.utc(2027, 1, 10));
    });

    test('generates 30-minute slots and marks past and booked times', () {
      const Doctor doctor = Doctor(
        id: 'doctor-id',
        displayName: 'Dr. Example',
        departmentId: 'department-id',
        specialty: 'General',
        consultationFee: 50,
        active: true,
        experienceYears: 0,
        availableDays: <String>['Mon'],
        availabilityStartTime: '09:00',
        availabilityEndTime: '10:00',
      );
      final DateTime date = DateTime.utc(2027, 1, 4);
      final DateTime bookedStart =
          DoctorSchedule.hospitalWallTimeToUtc(date, 570);
      final List<ScheduleTimeSlot> slots = DoctorSchedule.generateSlots(
        doctor: doctor,
        date: date,
        blockedStarts: <int>{bookedStart.millisecondsSinceEpoch},
        now: DateTime.utc(2027, 1, 4, 3, 45),
      );

      expect(slots, hasLength(2));
      expect(slots.first.isPast, isTrue);
      expect(slots.first.isBooked, isFalse);
      expect(slots.last.isPast, isFalse);
      expect(slots.last.isBooked, isTrue);
    });
  });
}
