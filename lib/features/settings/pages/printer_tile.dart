import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/services/bluetooth_printer_service.dart';
import 'package:pos/features/settings/providers/printer_setting_provider.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

class PrinterTile extends ConsumerWidget {
  final BluetoothInfo device;

  const PrinterTile({super.key, required this.device});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.print),

        title: Text(device.name),

        subtitle: Text(device.macAdress),

        trailing: ElevatedButton(
          onPressed: () async {
            try {
              final connected = await ref
                  .read(bluetoothPrinterServiceProvider)
                  .connect(device.macAdress);

              if (!connected) {
                throw Exception('Gagal connect printer');
              }

              await ref
                  .read(printerProvider.notifier)
                  .savePrinter(
                    printerName: device.name,
                    macAddress: device.macAdress,
                  );

              if (context.mounted) {
                if (connected) {
                  ref.read(printerConnectionProvider.notifier).state = true;
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${device.name} connected')),
                );
              }

              ref.invalidate(printerProvider);
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(e.toString())));
              }
            }
          },
          child: const Text('Connect'),
        ),
      ),
    );
  }
}
