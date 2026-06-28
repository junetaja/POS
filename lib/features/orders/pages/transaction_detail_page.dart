import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/features/orders/models/receipt_item.dart';
import 'package:pos/features/orders/pages/print_receipt.dart';

class TransactionDetailPage extends ConsumerWidget {
  final ReceiptData receiptData;

  const TransactionDetailPage({super.key, required this.receiptData});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Transaksi')),

      body: Text(receiptData.invoiceNo),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          // final receipt = await ref.read(receiptProvider(orderId).future);

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => ReceiptPage(receiptData: receiptData),
            ),
          );
        },

        icon: const Icon(Icons.print),

        label: const Text('Print'),
      ),
    );
  }
}
