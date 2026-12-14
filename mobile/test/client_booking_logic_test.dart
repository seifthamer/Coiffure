import 'package:flutter_test/flutter_test.dart';
import 'package:super_barber/core/models/salon.dart';
import 'package:super_barber/core/utils/tunis_time.dart';
import 'package:super_barber/core/widgets/sb_phone_field.dart';
import 'package:super_barber/features/client_booking/phone.dart';
import 'package:super_barber/features/client_booking/salon_hours.dart';

void main() {
  test('Tunisian phone becomes +216 and 8 digits', () {
    expect(canonicalPhone('22123456'), '+21622123456');
    expect(canonicalPhone('+216 22-123-456'), '+21622123456');
    expect(canonicalPhone('1234567'), isNull);
    expect(canonicalPhone('+216123456789'), isNull);
    expect(tunisiaPhone(phoneNumberFrom('22123456')), '+21622123456');
    expect(tunisiaPhone(phoneNumberFrom('+216 22-123-456')), '+21622123456');
    expect(tunisiaPhone(phoneNumberFrom('+21671100001')), '+21671100001');
    expect(tunisiaPhone(phoneNumberFrom('1234567')), isNull);
  });

  test('open now follows Sunday-zero hours', () {
    final salon = Salon(
      id: '1',
      name: 'Super Barber — Location 1',
      address: 'Avenue Habib Bourguiba',
      city: 'Tunis',
      phone: '+21671100001',
      isActive: true,
      openingHours: [
        for (var day = 0; day < 7; day += 1)
          OpeningHour(
            day: day,
            open: '09:00',
            close: '20:00',
            closed: day == 0,
          ),
      ],
    );
    expect(isOpenAt(salon, DateTime(2026, 11, 20, 13)), isTrue);
    expect(isOpenAt(salon, DateTime(2026, 11, 20, 8, 59)), isFalse);
    expect(isOpenAt(salon, DateTime(2026, 11, 22, 12)), isFalse);
  });

  test('cancellation needs more than 3 hours', () {
    final now = DateTime.utc(2026, 11, 20, 9);
    expect(
      canCancelAt(now.add(const Duration(hours: 3, minutes: 1)), now),
      isTrue,
    );
    expect(canCancelAt(now.add(const Duration(hours: 3)), now), isFalse);
  });

  test('slots group into morning, afternoon, and evening', () {
    expect(dayPartOf('09:15'), DayPart.morning);
    expect(dayPartOf('12:00'), DayPart.afternoon);
    expect(dayPartOf('17:00'), DayPart.evening);
  });
}
