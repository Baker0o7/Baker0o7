import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:royal_bikes/models/rental_record.dart';
import 'package:royal_bikes/services/rental_controller.dart';

class RentalScreen extends StatefulWidget {
  const RentalScreen({super.key, required this.controller});

  final RentalController controller;

  @override
  State<RentalScreen> createState() => _RentalScreenState();
}

class _RentalScreenState extends State<RentalScreen> {
  final _bikeIdController = TextEditingController(text: 'RB-001');
  final _phoneController = TextEditingController(text: '254712345678');

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Location: Kenya • Malindi, Mambrui Sand Dunes',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _bikeIdController,
          decoration: const InputDecoration(labelText: 'Bike ID'),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _phoneController,
          decoration: const InputDecoration(
            labelText: 'M-Pesa Phone Number',
            hintText: '2547XXXXXXXX',
          ),
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<bool>(
          valueListenable: widget.controller.isRiding,
          builder: (context, isRiding, _) {
            return ElevatedButton.icon(
              icon: Icon(isRiding ? Icons.stop_circle : Icons.play_circle_fill),
              label: Text(isRiding ? 'End Ride + Pay (KES)' : 'Start Ride'),
              onPressed: () => _handleRideAction(isRiding),
            );
          },
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Live Trip Details', style: TextStyle(fontSize: 16)),
                const SizedBox(height: 8),
                ValueListenableBuilder<int>(
                  valueListenable: widget.controller.rideSeconds,
                  builder: (_, seconds, __) => Text('Timer: ${_formatDuration(seconds)}'),
                ),
                ValueListenableBuilder<double>(
                  valueListenable: widget.controller.distanceMeters,
                  builder: (_, distance, __) =>
                      Text('Distance: ${(distance / 1000).toStringAsFixed(2)} km'),
                ),
                ValueListenableBuilder<int>(
                  valueListenable: widget.controller.rideSeconds,
                  builder: (_, __, ___) => Text(
                    'Package: ${widget.controller.currentPricingTierLabel()}',
                  ),
                ),
                ValueListenableBuilder<int>(
                  valueListenable: widget.controller.rideSeconds,
                  builder: (_, __, ___) => Text(
                    'Estimated Cost: KES ${widget.controller.calculateCostKes().toStringAsFixed(2)}',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Pricing (KES)', style: TextStyle(fontSize: 16)),
                const SizedBox(height: 8),
                ...RentalController.pricingTiers.map(
                  (tier) => Text('${tier.minutes} min • KES ${tier.kes.toStringAsFixed(0)}'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text('Latest Receipt', style: TextStyle(fontSize: 18)),
        const SizedBox(height: 8),
        ValueListenableBuilder<List<RentalRecord>>(
          valueListenable: widget.controller.records,
          builder: (_, records, __) {
            if (records.isEmpty) {
              return const Text('No rentals completed yet.');
            }
            return _ReceiptCard(record: records.first);
          },
        ),
      ],
    );
  }

  Future<void> _handleRideAction(bool isRiding) async {
    String? error;
    if (!isRiding) {
      error = await widget.controller.startRide();
    } else {
      error = await widget.controller.endRideAndPay(
        bikeId: _bikeIdController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
      );
    }

    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    } else {
      final text = isRiding
          ? 'Ride ended, payment received, receipt generated.'
          : 'Ride started, GPS tracking active.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  String _formatDuration(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final mins = (totalSeconds % 3600) ~/ 60;
    final secs = totalSeconds % 60;
    return '${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({required this.record});

  final RentalRecord record;

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('dd MMM yyyy, hh:mm a');
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Receipt #${record.receiptNumber}'),
            Text('Bike: ${record.bikeId}'),
            Text('Start: ${formatter.format(record.startTime)}'),
            Text('End: ${formatter.format(record.endTime)}'),
            Text('Duration: ${(record.durationSeconds / 60).toStringAsFixed(1)} mins'),
            Text('Distance: ${(record.distanceMeters / 1000).toStringAsFixed(2)} km'),
            Text('Amount Paid: KES ${record.amountKes.toStringAsFixed(2)}'),
            Text('Method: ${record.paymentMethod}'),
            Text('Transaction: ${record.transactionRef}'),
          ],
        ),
      ),
    );
  }
}
