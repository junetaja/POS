import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/providers/order_provider.dart';
import 'package:pos/features/dashboard/pages/dashboard_stats.dart';

class OwnersPage extends ConsumerWidget {
  const OwnersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Owner')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = constraints.maxWidth / 4;
                final cardHeight = cardWidth / 0.4;
                return SizedBox(
                  height: cardHeight,
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 1,
                    childAspectRatio: 1.6,
                    children: [
                      GestureDetector(
                        onTap: () async {
                          HapticFeedback.mediumImpact();
                          showConfirmDialog(context, ref);
                        },
                        child: DashboardStatisticCard(
                          title: 'OWNER',
                          value: '',
                          icon: Icons.security,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> showConfirmDialog(BuildContext context, WidgetRef ref) async {
    // Use showDialog and return its result, defaulting to false if dismissed
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false, // User must tap a button to close
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Confirm Action'),
              content: const Text(
                'Are you sure you want to proceed? This cannot be undone.',
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text('Cancel'),
                  onPressed: () {
                    // Dismisses dialog and returns false
                    Navigator.of(context).pop(false);
                  },
                ),
                TextButton(
                  child: const Text('Confirm'),
                  onPressed: () async {
                    HapticFeedback.mediumImpact();
                    await ref
                        .read(orderProvider.notifier)
                        .updateAllUnpaidOrder();
                    Navigator.of(context).pop(false);
                  },
                ),
              ],
            );
          },
        ) ??
        false;
  }
}
