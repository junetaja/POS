import 'dart:typed_data';

import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/database/providers/payment_provider.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/features/orders/models/receipt_item.dart';

final printerServiceProvider = Provider<ReceiptDataService>((ref) {
  return ReceiptDataService();
});

class ReceiptDataService {
  Future<void> printReceipt(
    String paymentMethod,
    int cash,
    int change,
    ReceiptData receiptData,
  ) async {
    final profile = await CapabilityProfile.load();

    final generator = Generator(PaperSize.mm80, profile);

    List<int> bytes = [];

    bytes += generator.text(
      'SOTO MBAH POETRI',
      styles: const PosStyles(
        bold: true,
        align: PosAlign.center,
        height: PosTextSize.size2,
        width: PosTextSize.size2,
      ),
    );

    bytes += generator.text(
      'Jl. Pangeran Suryanegara, Pamijahan - Plumbon',
      styles: const PosStyles(align: PosAlign.center),
    );
    bytes += generator.text(
      'Info, Layanan, Kritik dan saran',
      styles: const PosStyles(align: PosAlign.center),
    );
    bytes += generator.text(
      '0877-9666-2939',
      styles: const PosStyles(align: PosAlign.center),
    );

    bytes += generator.hr();

    bytes += generator.row([
      PosColumn(text: 'Invoice', width: 4),
      PosColumn(text: receiptData.invoiceNo, width: 8),
    ]);

    bytes += generator.row([
      PosColumn(text: 'Tipe', width: 4),
      PosColumn(text: receiptData.orderType, width: 8),
    ]);

    bytes += generator.row([
      PosColumn(text: 'Method', width: 4),
      PosColumn(text: paymentMethod, width: 8),
    ]);

    bytes += generator.row([
      PosColumn(text: 'Date', width: 4),
      PosColumn(
        text: DateFormat('dd/MM/yyyy HH:mm').format(receiptData.createdAt),
        width: 8,
      ),
    ]);

    bytes += generator.hr();

    for (final item in receiptData.items) {
      bytes += generator.text(item.name, styles: const PosStyles(bold: true));

      bytes += generator.row([
        PosColumn(
          text:
              '${item.qty} x Rp ${NumberFormat.decimalPattern('id').format(item.price)}',
          width: 6,
        ),
        PosColumn(
          text: 'Rp ${NumberFormat.decimalPattern('id').format(item.subtotal)}',
          width: 6,
          styles: const PosStyles(align: PosAlign.right),
        ),
      ]);
    }

    bytes += generator.hr();

    bytes += generator.row([
      PosColumn(
        text: 'TOTAL',
        width: 6,
        styles: PosStyles(height: PosTextSize.size3, bold: true),
      ),
      PosColumn(
        text:
            'Rp ${NumberFormat.decimalPattern('id').format(receiptData.grandTotal)}',
        width: 6,
        styles: const PosStyles(
          align: PosAlign.right,
          height: PosTextSize.size3,
          bold: true,
        ),
      ),
    ]);

    bytes += generator.hr();

    bytes += generator.row([
      PosColumn(text: paymentMethod.toUpperCase(), width: 6),
      PosColumn(
        text: 'Rp ${NumberFormat.decimalPattern('id').format(cash)}',
        width: 6,
        styles: const PosStyles(align: PosAlign.right, bold: true),
      ),
    ]);
    bytes += generator.row([
      PosColumn(text: 'CHANGE', width: 6),
      PosColumn(
        text: 'Rp ${NumberFormat.decimalPattern('id').format(change)}',
        width: 6,
        styles: const PosStyles(align: PosAlign.right, bold: true),
      ),
    ]);

    bytes += generator.hr();

    bytes += generator.text(
      'Terima kasih',
      styles: const PosStyles(align: PosAlign.center, bold: true),
    );
    bytes += generator.text(
      'Untuk info, layanan, kritik dan saran',
      styles: const PosStyles(align: PosAlign.center, bold: true),
    );
    bytes += generator.text(
      'jangan ragu hubungi kami melalui saluran dibawah ini',
      styles: const PosStyles(align: PosAlign.center, bold: true),
    );
    bytes += generator.hr();

    bytes += generator.text(
      'Instagram : @sotombahpoetri',
      styles: const PosStyles(align: PosAlign.center, bold: true),
    );
    bytes += generator.text(
      'WhatsApp : 0877-9666-2939',
      styles: const PosStyles(align: PosAlign.center, bold: true),
    );

    bytes += generator.feed(3);
    bytes += generator.cut();

    final conn = await PrintBluetoothThermal.connectionStatus;

    debugPrint('Bluetooth status : $conn');

    debugPrint('Start printing...');
    debugPrint('Receipt Items: ${receiptData.items.length}');
    debugPrint('Bytes length: ${bytes.length}');

    await PrintBluetoothThermal.writeBytes(bytes);
  }
}
