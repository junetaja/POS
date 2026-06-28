import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/features/reports/models/transaction_report_model.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final transactionReportServiceProvider =
    Provider<TransactionReportServiceProvider>((ref) {
      return TransactionReportServiceProvider();
    });

class TransactionReportServiceProvider {
  Future<void> printReport(TransactionReportModel dataModel) async {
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

    bytes += generator.text(
      'PERIODE',
      styles: const PosStyles(align: PosAlign.center),
    );

    bytes += generator.text(
      '${DateFormat("dd MMM yyyy").format(dataModel.startDate)}'
      ' - '
      '${DateFormat("dd MMM yyyy").format(dataModel.endDate)}',
      styles: const PosStyles(align: PosAlign.center),
    );

    bytes += generator.hr();

    for (final item in dataModel.products) {
      bytes += generator.text(item.name, styles: const PosStyles(bold: true));
      bytes += generator.row([
        PosColumn(
          text:
              '${item.quantity} x Rp ${NumberFormat.decimalPattern('id').format((item.revenue / item.quantity).toInt())}',
          width: 6,
        ),
        PosColumn(
          text: 'Rp ${NumberFormat.decimalPattern('id').format(item.revenue)}',
          width: 6,
          styles: const PosStyles(align: PosAlign.right),
        ),
      ]);
    }

    bytes += generator.hr();

    // bytes += generator.row([
    //   PosColumn(text: 'Tax', width: 6),
    //   PosColumn(
    //     text: receiptData.tax.toString(),
    //     width: 6,
    //     styles: const PosStyles(align: PosAlign.right),
    //   ),
    // ]);

    for (final item in dataModel.paymentSummary) {
      bytes += generator.row([
        PosColumn(text: item.paymentMethodName, width: 5),
        PosColumn(text: item.totalTransactions.toString(), width: 2),
        PosColumn(
          text:
              'Rp ${NumberFormat.decimalPattern('id').format(item.totalAmount)}',
          width: 5,
          styles: const PosStyles(align: PosAlign.right, bold: true),
        ),
      ]);
    }

    final total = dataModel.paymentSummary.fold<int>(
      0,
      (sum, item) => sum + item.totalAmount,
    );

    bytes += generator.row([
      PosColumn(text: 'TOTAL', width: 6),
      PosColumn(
        text: 'Rp ${NumberFormat.decimalPattern('id').format(total)}',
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
      'Untuk info, layanan, kritik dan saran jangan ragu untuk hubungi kami melalui saluran dibawah ini',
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
    debugPrint('Bytes : $bytes');
    debugPrint('Bytes length: ${bytes.length}');

    await PrintBluetoothThermal.writeBytes(bytes);
  }
}
