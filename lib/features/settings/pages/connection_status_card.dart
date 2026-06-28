import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/services/bluetooth_printer_service.dart';
import 'package:pos/features/settings/providers/printer_setting_provider.dart';

class ConnectionStatusCard extends ConsumerWidget {
  const ConnectionStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final printerState = ref.watch(printerProvider);
    final isConnected = ref.watch(printerConnectionProvider);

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
        if (printer == null) {
          return Card(
            child: ListTile(
              leading: const Icon(Icons.print_disabled, color: Colors.red),
              title: const Text('Printer Belum Terkoneksi'),
              subtitle: const Text('Pilih printer di bawah'),
            ),
          );
        }

        return Card(
          child: ListTile(
            leading: Icon(
              isConnected ? Icons.print : Icons.print_disabled,
              color: isConnected ? Colors.green : Colors.red,
            ),

            title: Text(
              isConnected
                  ? 'Printer ${printer.printerName} Connected'
                  : 'Printer Disconnected',
            ),
            trailing: ElevatedButton(
              onPressed: () async {
                try {
                  await ref.read(bluetoothPrinterServiceProvider).disconnect();

                  await ref.read(printerProvider.notifier).removePrinter();

                  printerState.when(
                    data: (printer) {
                      if (printer != null) {
                        ref.read(printerConnectionProvider.notifier).state =
                            false;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${printer.printerName} disconecting..',
                            ),
                          ),
                        );
                      }
                    },
                    error: (e, _) => {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${printer.printerName} ${e.toString()}',
                          ),
                        ),
                      ),
                    },
                    loading: () => {},
                  );

                  ref.invalidate(printerProvider);
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(e.toString())));
                  }
                }
              },
              child: ref.watch(printerConnectionProvider)
                  ? const Text('Disconnect')
                  : const Text('Connect'),
            ),
          ),
        );
      },
    );
  }
}
