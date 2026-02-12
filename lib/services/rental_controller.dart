import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:royal_bikes/models/rental_record.dart';
import 'package:royal_bikes/services/location_service.dart';
import 'package:royal_bikes/services/payment_service.dart';

class RentalController {
  final ValueNotifier<int> tabIndex = ValueNotifier<int>(0);
  final ValueNotifier<bool> isRiding = ValueNotifier<bool>(false);
  final ValueNotifier<int> rideSeconds = ValueNotifier<int>(0);
  final ValueNotifier<double> distanceMeters = ValueNotifier<double>(0);
  final ValueNotifier<Position?> currentPosition = ValueNotifier<Position?>(null);
  final ValueNotifier<List<RentalRecord>> records =
      ValueNotifier<List<RentalRecord>>(<RentalRecord>[]);

  final LocationService _locationService = LocationService();
  final PaymentService _paymentService = PaymentService();
  Timer? _timer;
  DateTime? _startedAt;

  static const List<({int minutes, double kes})> pricingTiers = [
    (minutes: 5, kes: 1000),
    (minutes: 10, kes: 1800),
    (minutes: 15, kes: 2200),
    (minutes: 20, kes: 2500),
    (minutes: 30, kes: 3500),
    (minutes: 60, kes: 6000),
  ];

  Future<String?> startRide() async {
    final permissionGranted = await _locationService.ensurePermission();
    if (!permissionGranted) {
      return 'Location permission denied or location services disabled.';
    }

    isRiding.value = true;
    rideSeconds.value = 0;
    distanceMeters.value = 0;
    _startedAt = DateTime.now();

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      rideSeconds.value = rideSeconds.value + 1;
    });

    _locationService.startTracking(onUpdate: (distance, position) {
      distanceMeters.value += distance;
      currentPosition.value = position;
    });

    return null;
  }

  double calculateCostKes() {
    final minutes = (rideSeconds.value / 60).ceil().clamp(1, 100000);

    for (final tier in pricingTiers) {
      if (minutes <= tier.minutes) {
        return tier.kes;
      }
    }

    final extraMinutes = minutes - 60;
    final extraHours = (extraMinutes / 60).ceil();
    return 6000 + (extraHours * 6000);
  }

  String currentPricingTierLabel() {
    final minutes = (rideSeconds.value / 60).ceil().clamp(1, 100000);

    for (final tier in pricingTiers) {
      if (minutes <= tier.minutes) {
        return '${tier.minutes} min package';
      }
    }

    final billedHours = (minutes / 60).ceil();
    return '$billedHours hour package(s)';
  }

  Future<String?> endRideAndPay({
    required String bikeId,
    required String phoneNumber,
  }) async {
    if (!isRiding.value || _startedAt == null) {
      return 'No active ride found.';
    }

    final amount = calculateCostKes();
    final payment = await _paymentService.chargeMpesa(
      phoneNumber: phoneNumber,
      amountKes: amount,
    );

    if (!payment.success) {
      return payment.message;
    }

    _timer?.cancel();
    await _locationService.stopTracking();

    final completedRecord = RentalRecord(
      bikeId: bikeId,
      startTime: _startedAt!,
      endTime: DateTime.now(),
      durationSeconds: rideSeconds.value,
      distanceMeters: distanceMeters.value,
      amountKes: amount,
      paymentMethod: 'M-Pesa',
      transactionRef: payment.reference,
    );

    final nextRecords = List<RentalRecord>.from(records.value)
      ..insert(0, completedRecord);
    records.value = nextRecords;

    isRiding.value = false;
    rideSeconds.value = 0;
    distanceMeters.value = 0;
    _startedAt = null;

    return null;
  }
}
