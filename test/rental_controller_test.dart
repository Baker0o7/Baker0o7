import 'package:flutter_test/flutter_test.dart';
import 'package:royal_bikes/services/rental_controller.dart';

void main() {
  test('5 minute package is KES 1000', () {
    final controller = RentalController();
    controller.rideSeconds.value = 5 * 60;

    expect(controller.calculateCostKes(), 1000);
  });

  test('10 minute package is KES 1800', () {
    final controller = RentalController();
    controller.rideSeconds.value = 10 * 60;

    expect(controller.calculateCostKes(), 1800);
  });

  test('15 minute package is KES 2200', () {
    final controller = RentalController();
    controller.rideSeconds.value = 15 * 60;

    expect(controller.calculateCostKes(), 2200);
  });

  test('20 minute package is KES 2500', () {
    final controller = RentalController();
    controller.rideSeconds.value = 20 * 60;

    expect(controller.calculateCostKes(), 2500);
  });

  test('30 minute package is KES 3500', () {
    final controller = RentalController();
    controller.rideSeconds.value = 30 * 60;

    expect(controller.calculateCostKes(), 3500);
  });

  test('1 hour package is KES 6000', () {
    final controller = RentalController();
    controller.rideSeconds.value = 60 * 60;

    expect(controller.calculateCostKes(), 6000);
  });

  test('over 1 hour rounds up to next hour package', () {
    final controller = RentalController();
    controller.rideSeconds.value = 61 * 60;

    expect(controller.calculateCostKes(), 12000);
  });
}
