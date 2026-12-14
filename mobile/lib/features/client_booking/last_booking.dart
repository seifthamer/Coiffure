import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/dio_client.dart';
import 'models.dart';

const lastBookingKey = 'client_last_booking';

class LastBookingController extends Notifier<ClientBooking?> {
  @override
  ClientBooking? build() {
    final raw = ref.watch(sharedPreferencesProvider).getString(lastBookingKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return ClientBooking.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  Future<void> remember(ClientBooking booking) async {
    state = booking;
    await ref
        .read(sharedPreferencesProvider)
        .setString(lastBookingKey, jsonEncode(booking.toJson()));
  }
}

final lastBookingProvider =
    NotifierProvider<LastBookingController, ClientBooking?>(
      LastBookingController.new,
    );
