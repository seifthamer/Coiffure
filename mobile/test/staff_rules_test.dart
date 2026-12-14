import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:super_barber/core/l10n/generated/app_localizations.dart';
import 'package:super_barber/core/models/salon.dart';
import 'package:super_barber/core/utils/validators.dart';
import 'package:super_barber/features/client_booking/booking_flow.dart';
import 'package:super_barber/features/client_booking/models.dart';
import 'package:super_barber/features/employee/availability_rules.dart';

void main() {
  test('booking steps stay closed until each choice is made', () {
    const empty = BookingDraft();
    expect(empty.canContinue, isFalse);
    expect(empty.step, 0);

    final place = Salon(
      id: '1',
      name: 'Super Barber',
      address: 'Avenue',
      city: 'Tunis',
      phone: '+21671100001',
      openingHours: const [],
      isActive: true,
    );
    expect(BookingDraft(salon: place).canContinue, isFalse);
    expect(
      BookingDraft(
        salon: place,
        services: const [
          ServiceOffer(
            id: 'cut',
            name: LocalizedName(fr: 'Coupe', ar: 'قصة', en: 'Cut'),
            category: 'hair',
            price: 12,
            durationMin: 30,
          ),
        ],
      ).canContinue,
      isTrue,
    );

    const barberStep = BookingDraft(step: 1);
    expect(barberStep.canContinue, isFalse);
    const barberPicked = BookingDraft(
      step: 1,
      barber: Barber(id: 'b', fullName: 'Ali'),
    );
    expect(barberPicked.canContinue, isTrue);

    const time = BookingDraft(step: 2);
    expect(time.canContinue, isFalse);
    const picked = BookingDraft(step: 2, startTime: '10:00');
    expect(picked.canContinue, isTrue);

    const confirm = BookingDraft(step: 3);
    expect(confirm.canContinue, isTrue);
    const sending = BookingDraft(step: 3, submitting: true);
    expect(sending.canContinue, isFalse);
  });

  test('availability ranges reject a reversed or overlapping pair', () {
    expect(
      validateRanges(const [TimeRange(start: '13:00', end: '09:00')]),
      RangeProblem.order,
    );
    expect(
      validateRanges(const [
        TimeRange(start: '09:00', end: '12:00'),
        TimeRange(start: '11:00', end: '13:00'),
      ]),
      RangeProblem.overlap,
    );
    expect(
      validateRanges(const [
        TimeRange(start: '09:00', end: '13:00'),
        TimeRange(start: '14:00', end: '19:00'),
      ]),
      isNull,
    );
  });

  test('suggested shifts stay inside the salon and leave a lunch break', () {
    const salon = OpeningHour(
      day: 1,
      open: '09:00',
      close: '20:00',
      closed: false,
    );
    expect(suggestedShifts(salon, split: false), const [
      TimeRange(start: '09:00', end: '20:00'),
    ]);
    expect(suggestedShifts(salon, split: true), const [
      TimeRange(start: '09:00', end: '13:00'),
      TimeRange(start: '14:00', end: '20:00'),
    ]);
    expect(
      validateShifts(const [
        TimeRange(start: '08:00', end: '12:00'),
      ], salon, open: true),
      ShiftProblem.outside,
    );
    expect(
      nextShift(const [
        TimeRange(start: '09:00', end: '13:00'),
      ], salon),
      const TimeRange(start: '13:00', end: '20:00'),
    );
    expect(snapShiftMinute(9 * 60 + 7), 9 * 60);
    expect(snapShiftMinute(9 * 60 + 8), 9 * 60 + 15);
  });

  testWidgets('phone and range errors use the French copy', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            final l10n = AppLocalizations.of(context);
            final phone = phoneError('123', l10n);
            final problem = validateRanges(const [
              TimeRange(start: '09:00', end: '12:00'),
              TimeRange(start: '11:30', end: '15:00'),
            ]);
            return Text(
              '${phone ?? ''} ${problem == RangeProblem.overlap ? l10n.rangesOverlap : ''}',
            );
          },
        ),
      ),
    );
    expect(find.textContaining('8 chiffres'), findsOneWidget);
    expect(find.textContaining('chevauchent'), findsOneWidget);
  });
}
