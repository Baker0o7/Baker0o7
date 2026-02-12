class RentalRecord {
  RentalRecord({
    required this.bikeId,
    required this.startTime,
    required this.endTime,
    required this.durationSeconds,
    required this.distanceMeters,
    required this.amountKes,
    required this.paymentMethod,
    required this.transactionRef,
  });

  final String bikeId;
  final DateTime startTime;
  final DateTime endTime;
  final int durationSeconds;
  final double distanceMeters;
  final double amountKes;
  final String paymentMethod;
  final String transactionRef;

  String get receiptNumber =>
      'RB-${startTime.millisecondsSinceEpoch.toString().substring(6)}';
}
