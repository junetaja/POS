import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pos/core/services/bluetooth_printer_service.dart';
import 'package:pos/features/orders/models/receipt_item.dart';
import 'package:pos/features/orders/pages/print_receipt.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

class SelectPrinterPage extends ConsumerWidget {
  final ReceiptData receiptData;

  const SelectPrinterPage({super.key, required this.receiptData});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devices = ref.watch(printerListProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Bluetooth Printer')),
      body: devices.when(
        data: (list) {
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, index) {
              final printer = list[index];

              return ListTile(
                title: Text(printer.name),
                subtitle: Text(printer.macAdress),
                trailing: ElevatedButton(
                  onPressed: () async {
                    final connected = await PrintBluetoothThermal.connect(
                      macPrinterAddress: printer.macAdress,
                    );

                    if (connected) {
                      await PrintBluetoothThermal.connect(
                        macPrinterAddress: printer.macAdress,
                      );

                      final connected =
                          await PrintBluetoothThermal.connectionStatus;

                      if (!connected) {
                        throw Exception('Printer belum terkoneksi');
                      }

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Printer Connected ${printer.name}'),
                        ),
                      );
                      Timer(Duration(seconds: 2), () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ReceiptPage(receiptData: receiptData),
                          ),
                        );
                      });
                    }
                  },
                  child: const Text('Connect'),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
      ),
    );
  }
}
