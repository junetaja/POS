import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/services/bluetooth_printer_service.dart';
import 'package:pos/features/settings/pages/connection_status_card.dart';
import 'package:pos/features/settings/pages/printer_tile.dart';
import 'package:pos/features/settings/providers/printer_setting_provider.dart';

class SettingContent extends ConsumerWidget {
  const SettingContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final printerState = ref.watch(printerProvider);
    final printers = ref.watch(printerListProvider);
    final isConnected = ref.watch(printerConnectionProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Bluetooth Setting')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(printerListProvider);
          ref.invalidate(printerProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Bluetooth Printer',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            ConnectionStatusCard(),

            const SizedBox(height: 24),

            const Text(
              'Available Printers',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 12),

            printers.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              ),

              error: (e, _) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(e.toString()),
                ),
              ),

              data: (devices) {
                debugPrint('UI devices count = ${devices.length}');
                if (devices.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Tidak ada printer bluetooth yang terpairing',
                      ),
                    ),
                  );
                }

                return Column(
                  children: devices.map((device) {
                    return PrinterTile(device: device);
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
