import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/salon.dart';
import '../../core/network/api_exception.dart';
import '../../core/utils/tunis_time.dart';
import '../auth/auth_controller.dart';
import '../auth/auth_repository.dart';
import '../settings/preferences.dart';
import 'booking_repository.dart';
import 'last_booking.dart';
import 'models.dart';

class BookingDraft {
  const BookingDraft({
    this.salon,
    this.services = const [],
    this.barber,
    this.date,
    this.startTime,
    this.step = 0,
    this.submitting = false,
    this.notice,
  });

  final Salon? salon;
  final List<ServiceOffer> services;
  final Barber? barber;
  final String? date;
  final String? startTime;
  final int step;
  final bool submitting;
  final String? notice;

  num get totalPrice =>
      services.fold<num>(0, (sum, service) => sum + service.price);

  int get totalDuration =>
      services.fold<int>(0, (sum, service) => sum + service.durationMin);

  bool get canContinue => switch (step) {
    0 => salon != null && services.isNotEmpty,
    1 => barber != null,
    2 => startTime != null && startTime!.isNotEmpty,
    _ => !submitting,
  };

  BookingDraft copyWith({
    Salon? salon,
    List<ServiceOffer>? services,
    Barber? barber,
    bool clearBarber = false,
    String? date,
    String? startTime,
    bool clearTime = false,
    int? step,
    bool? submitting,
    String? notice,
    bool clearNotice = false,
  }) {
    return BookingDraft(
      salon: salon ?? this.salon,
      services: services ?? this.services,
      barber: clearBarber ? null : (barber ?? this.barber),
      date: date ?? this.date,
      startTime: clearTime ? null : (startTime ?? this.startTime),
      step: step ?? this.step,
      submitting: submitting ?? this.submitting,
      notice: clearNotice ? null : (notice ?? this.notice),
    );
  }
}

class BookingFlow extends Notifier<BookingDraft> {
  @override
  BookingDraft build() => const BookingDraft();

  void selectSalon(Salon salon) {
    final same = state.salon?.id == salon.id;
    state = state.copyWith(
      salon: salon,
      clearBarber: !same,
      clearTime: !same,
      clearNotice: true,
    );
    ref.read(rememberedSalonProvider.notifier).remember(salon.id);
  }

  void begin({Salon? salon}) {
    state = BookingDraft(salon: salon);
    if (salon != null) {
      ref.read(rememberedSalonProvider.notifier).remember(salon.id);
    }
  }

  void toggleService(ServiceOffer service) {
    final selected = state.services.any((item) => item.id == service.id);
    final next = selected
        ? state.services.where((item) => item.id != service.id).toList()
        : [...state.services, service];
    state = state.copyWith(services: next, clearTime: true, clearNotice: true);
  }

  void selectBarber(Barber barber) {
    if (state.barber?.id == barber.id) return;
    state = state.copyWith(barber: barber, clearTime: true, clearNotice: true);
  }

  void selectDate(String date) {
    state = state.copyWith(date: date, clearTime: true, clearNotice: true);
  }

  void selectTime(String time) {
    state = state.copyWith(startTime: time, clearNotice: true);
  }

  void releaseTime() {
    state = state.copyWith(clearTime: true);
  }

  void next() {
    if (!state.canContinue || state.step >= 3) return;
    final enteringTime = state.step == 1;
    state = state.copyWith(
      step: state.step + 1,
      date: enteringTime ? (state.date ?? isoDate(tunisToday())) : null,
      clearNotice: true,
    );
  }

  void back() {
    if (state.step == 0) return;
    state = state.copyWith(step: state.step - 1, clearNotice: true);
  }

  Future<ClientBooking?> submit() async {
    if (state.submitting) return null;
    final salon = state.salon;
    final barber = state.barber;
    final date = state.date;
    final startTime = state.startTime;
    if (salon == null ||
        barber == null ||
        date == null ||
        startTime == null ||
        state.services.isEmpty) {
      return null;
    }

    state = state.copyWith(submitting: true, clearNotice: true);
    try {
      final booking = await ref
          .read(bookingRepositoryProvider)
          .createBooking(
            locationId: salon.id,
            employeeId: barber.id,
            serviceIds: state.services.map((service) => service.id).toList(),
            date: date,
            startTime: startTime,
          );
      await ref.read(lastBookingProvider.notifier).remember(booking);
      state = state.copyWith(submitting: false);
      return booking;
    } on ApiException catch (error) {
      if (error.code == 'SLOT_TAKEN') {
        ref.invalidate(slotsProvider);
        state = state.copyWith(
          submitting: false,
          step: 2,
          clearTime: true,
          notice: 'SLOT_TAKEN',
        );
        return null;
      }
      state = state.copyWith(submitting: false, notice: error.code);
      return null;
    } catch (_) {
      state = state.copyWith(submitting: false, notice: 'INTERNAL');
      return null;
    }
  }
}

final bookingFlowProvider = NotifierProvider<BookingFlow, BookingDraft>(
  BookingFlow.new,
);

Future<void> prepareBooking(WidgetRef ref, {Salon? salon}) async {
  var chosen = salon;
  if (chosen == null) {
    try {
      final salons = await ref.read(salonsProvider.future);
      final remembered = ref.read(rememberedSalonProvider);
      for (final item in salons) {
        if (item.id == remembered) chosen = item;
      }
      chosen ??= salons.length == 1 ? salons.first : null;
    } catch (_) {}
  }
  ref.read(bookingFlowProvider.notifier).begin(salon: chosen);
}

Future<void> openBooking(
  BuildContext context,
  WidgetRef ref, {
  Salon? salon,
  bool replace = false,
}) async {
  if (ref.read(authControllerProvider).user?.role != 'client') {
    await context.push<bool>('/client/join');
    if (!context.mounted) return;
    if (ref.read(authControllerProvider).user?.role != 'client') return;
  }
  await prepareBooking(ref, salon: salon);
  if (!context.mounted) return;
  if (replace) {
    context.go('/client/book');
  } else {
    context.push('/client/book');
  }
}
