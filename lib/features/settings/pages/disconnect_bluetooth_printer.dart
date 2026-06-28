import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/services/bluetooth_printer_service.dart';

class DisconnectBluetoothPrinter extends ConsumerWidget {
  const DisconnectBluetoothPrinter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final printerState = ref.watch(printerProvider);

    return printerState.when(
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(),
        ),
      ),

      error: (e, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(e.toString()),
        ),
      ),

      data: (printer) {
        print("-===================");
        print(printer);
        if (printer == null) {
          return Card(
            child: ListTile(
              leading: const Icon(Icons.print_disabled, color: Colors.red),
              title: const Text('Printer Belum Terkoneksi'),
              subtitle: const Text('Pilih printer di bawah'),
            ),
          );
        }

        final savedPrinter = printer;

        return Card(
          child: ListTile(
            leading: const Icon(Icons.print, color: Colors.green),
            title: Text(printer.printerName),
            subtitle: Text(printer.macAddress),
            trailing: Consumer(
              builder: (context, ref, _) {
                return TextButton.icon(
                  onPressed: () async {
                    await ref
                        .read(bluetoothPrinterServiceProvider)
                        .disconnect();

                    await ref.read(printerProvider.notifier).removePrinter();
                  },
                  icon: const Icon(Icons.link_off),
                  label: const Text('Disconnect'),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
