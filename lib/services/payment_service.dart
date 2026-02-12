class PaymentResult {
  PaymentResult({
    required this.success,
    required this.reference,
    required this.message,
  });

  final bool success;
  final String reference;
  final String message;
}

class PaymentService {
  Future<PaymentResult> chargeMpesa({
    required String phoneNumber,
    required double amountKes,
  }) async {
    await Future<void>.delayed(const Duration(seconds: 2));

    if (phoneNumber.length < 10) {
      return PaymentResult(
        success: false,
        reference: '',
        message: 'Invalid phone number for M-Pesa payment.',
      );
    }

    return PaymentResult(
      success: true,
      reference: 'MPESA-${DateTime.now().millisecondsSinceEpoch}',
      message: 'M-Pesa payment successful.',
    );
  }
}
