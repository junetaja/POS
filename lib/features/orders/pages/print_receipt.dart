import 'dart:typed_data';

import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/database/providers/payment_method_provider.dart';
import 'package:pos/core/database/providers/payment_provider.dart';
import 'package:pos/features/orders/models/receipt_item.dart';
import 'package:pos/features/orders/pages/order_type.dart';
import 'package:pos/features/orders/providers/table_provider.dart';
import 'package:pos/features/settings/providers/receipt_data_service_provider.dart';

class ReceiptPage extends ConsumerWidget {
  final ReceiptData receiptData;

  const ReceiptPage({super.key, required this.receiptData});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentMethod = ref.watch(currentPaymentMethodProvider);
    return PopScope(
      canPop: false, // Prevents the user from popping this route
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        // Optional: Add custom logic here, like showing a confirmation dialog
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Center(child: (Text("Receipt"))),
          automaticallyImplyLeading: false,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text(
                "SOTO MBAH POETRI",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const Text(
                "Jl. Pangeran Suryanegara, Pamijahan - Plumbon",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.normal),
              ),
              const Text(
                "Info, Layanan, Kritik dan Saran",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.normal),
              ),
              const Text(
                "0877-9666-2939",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.normal,
                  letterSpacing: 1,
                ),
              ),
              const Divider(),

              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment
                        .start, // Posisikan di tengah horizontal
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Invoice   '),
                      const Text('Tipe   '),
                      const Text('Method   '),
                      const Text('Date   '),
                    ],
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment
                        .start, // Posisikan di tengah horizontal
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(': ${receiptData.invoiceNo}'),
                      Text(': ${receiptData.orderType}'),
                      Text(': $paymentMethod'),
                      Text(
                        ': ${DateFormat('dd/MM/yyyy HH:mm').format(receiptData.createdAt)}',
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(),

              Expanded(
                child: ListView.builder(
                  itemCount: receiptData.items.length,
                  itemBuilder: (context, index) {
                    final item = receiptData.items[index];

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment
                                .start, // Posisikan di tengah horizontal
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.name),
                              Text(
                                '${item.qty.toString()} x Rp ${NumberFormat.decimalPattern('id').format(item.price)}',
                              ),
                            ],
                          ),
                        ),
                        Text(
                          'Rp ${NumberFormat.decimalPattern('id').format(item.subtotal)}',
                        ),
                      ],
                    );
                  },
                ),
              ),

              const Divider(),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment
                        .start, // Posisikan di tengah horizontal
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('TOTAL'),
                      const Text('CASH'),
                      const Text('CHANGE'),
                    ],
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment
                        .center, // Posisikan di tengah horizontal
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rp ${NumberFormat.decimalPattern('id').format(receiptData.grandTotal)}',
                      ),
                      Text(
                        'Rp ${NumberFormat.decimalPattern('id').format(ref.watch(cashPaymentProvider))}',
                      ),
                      Text(
                        'Rp ${NumberFormat.decimalPattern('id').format(ref.watch(calculateCashProvider))}',
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: 350,
                height: 80,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    HapticFeedback.mediumImpact();
                    // ====================================================

                    // final profile = await CapabilityProfile.load();

                    // final generator = Generator(PaperSize.mm80, profile);

                    // List<int> bytes = [];

                    // bytes += generator.text(
                    //   'SOTO MBAH POETRI',
                    //   styles: const PosStyles(
                    //     bold: true,
                    //     align: PosAlign.center,
                    //     height: PosTextSize.size2,
                    //     width: PosTextSize.size2,
                    //   ),
                    // );

                    // bytes += generator.text(
                    //   'Jl. Pangeran Suryanegara, Pamijahan - Plumbon',
                    //   styles: const PosStyles(align: PosAlign.center),
                    // );
                    // bytes += generator.text(
                    //   'Info, Layanan, Kritik dan saran',
                    //   styles: const PosStyles(align: PosAlign.center),
                    // );
                    // bytes += generator.text(
                    //   '0877-9666-2939',
                    //   styles: const PosStyles(align: PosAlign.center),
                    // );

                    // bytes += generator.hr();

                    // bytes += generator.row([
                    //   PosColumn(text: 'Invoice', width: 4),
                    //   PosColumn(text: receiptData.invoiceNo, width: 8),
                    // ]);

                    // bytes += generator.row([
                    //   PosColumn(text: 'Tipe', width: 4),
                    //   PosColumn(text: receiptData.orderType, width: 8),
                    // ]);

                    // bytes += generator.row([
                    //   PosColumn(text: 'Method', width: 4),
                    //   PosColumn(text: paymentMethod, width: 8),
                    // ]);

                    // bytes += generator.row([
                    //   PosColumn(text: 'Date', width: 4),
                    //   PosColumn(
                    //     text: DateFormat(
                    //       'dd/MM/yyyy HH:mm',
                    //     ).format(receiptData.createdAt),
                    //     width: 8,
                    //   ),
                    // ]);

                    // bytes += generator.hr();

                    // for (final item in receiptData.items) {
                    //   bytes += generator.text(
                    //     item.name,
                    //     styles: const PosStyles(bold: true),
                    //   );

                    //   bytes += generator.row([
                    //     PosColumn(
                    //       text:
                    //           '${item.qty} x Rp ${NumberFormat.decimalPattern('id').format(item.price)}',
                    //       width: 6,
                    //     ),
                    //     PosColumn(
                    //       text:
                    //           'Rp ${NumberFormat.decimalPattern('id').format(item.subtotal)}',
                    //       width: 6,
                    //       styles: const PosStyles(align: PosAlign.right),
                    //     ),
                    //   ]);
                    // }

                    // bytes += generator.hr();

                    // // bytes += generator.row([
                    // //   PosColumn(text: 'Tax', width: 6),
                    // //   PosColumn(
                    // //     text: receiptData.tax.toString(),
                    // //     width: 6,
                    // //     styles: const PosStyles(align: PosAlign.right),
                    // //   ),
                    // // ]);

                    // bytes += generator.row([
                    //   PosColumn(text: 'TOTAL', width: 6),
                    //   PosColumn(
                    //     text:
                    //         'Rp ${NumberFormat.decimalPattern('id').format(receiptData.grandTotal)}',
                    //     width: 6,
                    //     styles: const PosStyles(
                    //       align: PosAlign.right,
                    //       bold: true,
                    //     ),
                    //   ),
                    // ]);
                    // bytes += generator.row([
                    //   PosColumn(text: 'CASH', width: 6),
                    //   PosColumn(
                    //     text:
                    //         'Rp ${NumberFormat.decimalPattern('id').format(ref.watch(cashPaymentProvider))}',
                    //     width: 6,
                    //     styles: const PosStyles(
                    //       align: PosAlign.right,
                    //       bold: true,
                    //     ),
                    //   ),
                    // ]);
                    // bytes += generator.row([
                    //   PosColumn(text: 'CHANGE', width: 6),
                    //   PosColumn(
                    //     text:
                    //         'Rp ${NumberFormat.decimalPattern('id').format(ref.watch(calculateCashProvider))}',
                    //     width: 6,
                    //     styles: const PosStyles(
                    //       align: PosAlign.right,
                    //       bold: true,
                    //     ),
                    //   ),
                    // ]);

                    // bytes += generator.hr();

                    // bytes += generator.text(
                    //   'Terima kasih dan selamat menikmati',
                    //   styles: const PosStyles(
                    //     align: PosAlign.center,
                    //     bold: true,
                    //   ),
                    // );
                    // bytes += generator.text(
                    //   'Untuk info, layanan, kritik dan saran jangan ragu untuk hubungi kami melalui saluran dibawah ini',
                    //   styles: const PosStyles(
                    //     align: PosAlign.center,
                    //     bold: true,
                    //   ),
                    // );
                    // bytes += generator.hr();

                    // bytes += generator.text(
                    //   'Instagram : @sotombahpoetri',
                    //   styles: const PosStyles(
                    //     align: PosAlign.center,
                    //     bold: true,
                    //   ),
                    // );
                    // bytes += generator.text(
                    //   'WhatsApp : 0877-9666-2939',
                    //   styles: const PosStyles(
                    //     align: PosAlign.center,
                    //     bold: true,
                    //   ),
                    // );

                    // bytes += generator.feed(3);
                    // bytes += generator.cut();

                    // final conn = await PrintBluetoothThermal.connectionStatus;

                    // debugPrint('Bluetooth status : $conn');

                    // debugPrint('Start printing...');
                    // debugPrint('Receipt Items: ${receiptData.items.length}');
                    // debugPrint('Bytes length: ${bytes.length}');

                    // await PrintBluetoothThermal.writeBytes(bytes);
                    debugPrint('Print command sent');

                    await ref
                        .read(printerServiceProvider)
                        .printReceipt(
                          paymentMethod,
                          ref.watch(cashPaymentProvider),
                          ref.watch(calculateCashProvider),
                          receiptData,
                        );
                    ref.read(tableProvider.notifier).resetTables();
                    ref.read(cashPaymentProvider.notifier).state = 0;
                    // ====================================================
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const OrderTypePage()),
                    );
                  },
                  icon: const Icon(Icons.print),
                  label: const Text("PRINT"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
