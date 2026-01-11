import 'package:flutter/material.dart';
import '../models/ipo_model.dart';
import '../theme.dart';

class IpoCard extends StatelessWidget {
  final IPO ipo;
  const IpoCard({super.key, required this.ipo});

  Color getStatusColor() {
    switch (ipo.status) {
      case 'LIVE':
        return Colors.red;
      case 'UPCOMING':
        return Colors.orange;
      case 'LISTED':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  label: Text(ipo.market),
                  backgroundColor: accentBlue.withOpacity(.1),
                ),
                Chip(
                  label: Text(ipo.status),
                  backgroundColor: getStatusColor().withOpacity(.15),
                  labelStyle: TextStyle(color: getStatusColor()),
                ),
              ],
            ),

            const SizedBox(height: 8),
            Text(ipo.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),

            Text('Offer: ${ipo.dates}'),
            Text('Price: ${ipo.price}'),

            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Lot: ${ipo.lot}'),
                Text(
                  'GMP: ${ipo.gmp}',
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    child: const Text('View'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: goldColor,
                      foregroundColor: primaryBlue,
                    ),
                    onPressed: () {},
                    child: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
