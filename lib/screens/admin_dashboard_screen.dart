import 'package:flutter/material.dart';
import 'package:royal_bikes/models/rental_record.dart';
import 'package:royal_bikes/services/rental_controller.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key, required this.controller});

  final RentalController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<RentalRecord>>(
      valueListenable: controller.records,
      builder: (_, records, __) {
        final totalSales = records.fold<double>(
          0,
          (sum, record) => sum + record.amountKes,
        );
        final totalDistance = records.fold<double>(
          0,
          (sum, record) => sum + record.distanceMeters,
        );

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Admin Dashboard',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _StatCard(label: 'Total Rentals', value: '${records.length}'),
                _StatCard(
                  label: 'Total Sales',
                  value: 'KES ${totalSales.toStringAsFixed(2)}',
                ),
                _StatCard(
                  label: 'Distance Covered',
                  value: '${(totalDistance / 1000).toStringAsFixed(2)} km',
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Sales Records Per Rent'),
            const SizedBox(height: 8),
            if (records.isEmpty)
              const Card(child: Padding(
                padding: EdgeInsets.all(12),
                child: Text('No sales records yet.'),
              ))
            else
              ...records.map((record) => _RecordTile(record: record)),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 6),
              Text(value, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({required this.record});

  final RentalRecord record;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.receipt_long),
        title: Text('${record.bikeId} • KES ${record.amountKes.toStringAsFixed(2)}'),
        subtitle: Text(
          '${(record.distanceMeters / 1000).toStringAsFixed(2)} km • ${record.paymentMethod}\n${record.transactionRef}',
        ),
        isThreeLine: true,
      ),
    );
  }
}
