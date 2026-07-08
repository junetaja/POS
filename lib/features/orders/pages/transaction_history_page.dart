import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/database/providers/order_history_provider.dart';
import 'package:pos/core/database/providers/order_provider.dart';
import 'package:pos/core/database/providers/payment_method_provider.dart';
import 'package:pos/core/database/providers/payment_provider.dart';
import 'package:pos/features/orders/models/order_summary.dart';
import 'package:pos/features/orders/models/receipt_item.dart';
import 'package:pos/features/orders/models/transaction_filter.dart';
import 'package:pos/features/orders/pages/print_receipt.dart';
import 'package:pos/features/orders/pages/transaction_detail_page.dart';
import 'package:pos/features/orders/providers/transaction_history_provider.dart';

final expandWidget = StateProvider<bool>((ref) => false);

class TransactionHistoryPage extends ConsumerWidget {
  const TransactionHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Column(
        children: [
          _FilterSection(),
          Expanded(child: _TransactionList()),
        ],
      ),
    );
  }
}

Color getIconColors(String method) => switch (method) {
  'QRIS' => Colors.black,
  'Cash' => Colors.green,
  'Debit Card' => Colors.blue,
  'E-Wallet' => Colors.deepOrangeAccent,
  'Grab Food' => Colors.green,
  'Go Food' => Colors.green,
  'Shopee Food' => Colors.deepOrangeAccent,
  _ => Colors.black,
};

class _FilterSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(width: 250, child: SearchInvoiceField()),
            SizedBox(width: 180, child: StatusDropdown()),
            DateRangeButton(),
            ResetFilterButton(),
          ],
        ),
      ),
    );
  }
}

class _TransactionList extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionHistoryProvider);
    return transactions.when(
      data: (items) {
        if (items.isEmpty) {
          return const Center(child: Text('Belum ada transaksi'));
        }

        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, index) {
            final trx = items[index];

            return Card(
              color: Colors.white,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                title: Text(trx.invoiceNo),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(DateFormat('dd MMM yyyy HH:mm').format(trx.createdAt)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text('${trx.orderType} - '),
                        Text(
                          trx.paymentMethod,
                          style: TextStyle(
                            color: getIconColors(trx.paymentMethod),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      NumberFormat.currency(
                        locale: 'id',
                        symbol: 'Rp ',
                        decimalDigits: 0,
                      ).format(trx.grandTotal),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      trx.status,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: trx.status == 'PAID' ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
                onTap: () async {
                  HapticFeedback.mediumImpact();

                  final receiptData = await ref
                      .read(orderRepositoryProvider)
                      .getReceiptData(trx.id);

                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(
                  //     builder: (_) =>
                  //         TransactionDetailPage(receiptData: receiptData),
                  //   ),
                  // );

                  showModalBottomSheet(
                    context: context,
                    isDismissible: true,
                    enableDrag: true,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (BuildContext sheetContext) => DetailReceipt(
                      transactionData: trx,
                      receiptData: receiptData,
                      sheetContext: sheetContext,
                    ),
                  );
                },
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),

      error: (e, _) => Center(child: Text(e.toString())),
    );
  }
}

class StatusDropdown extends ConsumerStatefulWidget {
  const StatusDropdown({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _StatusDropdownState();
}

class _StatusDropdownState extends ConsumerState<StatusDropdown> {
  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String?>(
      initialValue: ref.watch(transactionFilterProvider).status,
      decoration: const InputDecoration(labelText: 'Status'),
      items: const [
        DropdownMenuItem(value: null, child: Text('Semua')),
        DropdownMenuItem(value: 'PAID', child: Text('PAID')),
        DropdownMenuItem(value: 'PENDING', child: Text('PENDING')),
        DropdownMenuItem(value: 'CANCELLED', child: Text('CANCELLED')),
      ],
      onChanged: (value) {
        final filter = ref.read(transactionFilterProvider);

        ref.read(transactionFilterProvider.notifier).state = filter.copyWith(
          status: value,
        );
      },
    );
  }
}

class DateRangeButton extends ConsumerStatefulWidget {
  const DateRangeButton({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _DateRangeButtonState();
}

class _DateRangeButtonState extends ConsumerState<DateRangeButton> {
  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () {
        HapticFeedback.mediumImpact();
        selectDateRange(context, ref);
      },
      icon: const Icon(Icons.date_range),
      label: const Text('Pilih Tanggal'),
    );
  }
}

class ResetFilterButton extends ConsumerStatefulWidget {
  const ResetFilterButton({super.key});
  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _ResetFilterButtonState();
}

class _ResetFilterButtonState extends ConsumerState<ResetFilterButton> {
  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(Color(0xFFFF7A00)),
      ),
      onPressed: () {
        HapticFeedback.mediumImpact();
        ref.read(transactionFilterProvider.notifier).state =
            const TransactionFilter();
      },
      icon: const Icon(Icons.refresh),
      label: const Text('Reset'),
    );
  }
}

class SearchInvoiceField extends ConsumerStatefulWidget {
  const SearchInvoiceField({super.key});

  @override
  ConsumerState<SearchInvoiceField> createState() => _SearchInvoiceFieldState();
}

class _SearchInvoiceFieldState extends ConsumerState<SearchInvoiceField> {
  Timer? _debounce;

  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: const InputDecoration(
        hintText: 'Cari Invoice...',
        prefixIcon: Icon(Icons.search),
      ),

      onChanged: (value) {
        _debounce?.cancel();

        _debounce = Timer(const Duration(milliseconds: 500), () {
          final filter = ref.read(transactionFilterProvider);

          ref.read(transactionFilterProvider.notifier).state = filter.copyWith(
            invoiceNo: value,
          );
          // ref.read(invoiceSearchProvider.notifier).state = value;
        });
      },
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

Future<void> selectDateRange(BuildContext context, WidgetRef ref) async {
  final picked = await showDateRangePicker(
    context: context,
    firstDate: DateTime(2024),
    lastDate: DateTime.now(),
  );

  if (picked == null) return;

  final filter = ref.read(transactionFilterProvider);

  ref.read(transactionFilterProvider.notifier).state = filter.copyWith(
    startDate: picked.start,
    endDate: DateTime(
      picked.end.year,
      picked.end.month,
      picked.end.day,
      23,
      59,
      59,
    ),
  );
}

// ignore: must_be_immutable
class DetailReceipt extends ConsumerWidget {
  final ReceiptData receiptData;
  final BuildContext sheetContext;
  final OrderSummary transactionData;

  const DetailReceipt({
    super.key,
    required this.transactionData,
    required this.receiptData,
    required this.sheetContext,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final openPIN = ref.watch(expandWidget);
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 1200;
    final isTablet = size.width > 800 && size.width <= 1200;

    return Container(
      // height: MediaQuery.of(context).size.height * 0.6,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      child: Column(
        children: [
          Container(
            width: 100,
            height: 3,
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 159, 159, 159),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 20),
          _headerButton(context, ref),
          const SizedBox(height: 35),
          _title(),
          const SizedBox(height: 35),
          Expanded(child: _receiptItems()),
          const SizedBox(height: 10),
          const Divider(color: Colors.orange),
          _summary(),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _headerButton(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        FilledButton.icon(
          style: ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(Colors.white),
          ),
          onPressed: () {
            HapticFeedback.mediumImpact();
            showConfirmDialog(context, ref);
          },
          icon: const Icon(Icons.cancel_rounded, color: Color(0xFFFF7A00)),
          label: const Text(
            'HAPUS',
            style: TextStyle(
              color: Color(0xFFFF7A00),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          style: ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(Color(0xFFFF7A00)),
          ),
          onPressed: () {
            HapticFeedback.mediumImpact();
            ref.read(cashPaymentProvider.notifier).state =
                transactionData.amount;
            ref.read(calculateCashProvider.notifier).state =
                transactionData.amount - receiptData.grandTotal;
            ref.read(currentPaymentMethodProvider.notifier).state =
                transactionData.paymentMethod;
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    //  (receiptData: receiptData),
                    ReceiptPage(receiptData: receiptData),
              ),
            );
          },
          icon: const Icon(Icons.print_outlined, color: Colors.white),
          label: const Text(
            'CETAK ULANG',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _title() {
    return Column(
      children: [
        Text(
          receiptData.invoiceNo,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),

        Text(
          DateFormat('dd/MM/yyyy HH:mm').format(receiptData.createdAt),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.normal),
        ),

        Text(
          transactionData.paymentMethod,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: getIconColors(transactionData.paymentMethod),
          ),
        ),
      ],
    );
  }

  Widget _receiptItems() {
    return ListView.builder(
      itemCount: receiptData.items.length,
      itemBuilder: (_, index) {
        final item = receiptData.items[index];

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text("${item.qty}x ${item.name}"),
            Text(NumberFormat.decimalPattern("id").format(item.subtotal)),
          ],
        );
      },
    );
  }

  Widget _summary() {
    int cash = transactionData.amount;
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('TOTAL', style: TextStyle(fontSize: 20)),
            Text(
              'Rp ${NumberFormat.decimalPattern('id').format(receiptData.grandTotal)}',
              style: TextStyle(fontSize: 20),
            ),
          ],
        ),
        const Divider(color: Colors.orange),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(transactionData.paymentMethod),
            Text('Rp ${NumberFormat.decimalPattern('id').format(cash)}'),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Change"),
            Text(
              'Rp ${NumberFormat.decimalPattern('id').format(cash - transactionData.grandTotal)}',
            ),
          ],
        ),
      ],
    );
  }

  Future<bool> showConfirmDialog(BuildContext context, WidgetRef ref) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false, // User must tap a button to close
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: const Text('HAPUS DATA'),
              content: Container(
                color: Colors.white,
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.2,
                ),
                child: Column(
                  children: [
                    const Divider(color: Colors.orange),
                    Text('No Invoice : ${receiptData.invoiceNo}'),
                    Text(
                      'Tanggal : ${DateFormat("dd MMM yyyy hh:mm").format(receiptData.createdAt)}',
                    ),
                    Text('Pembayaran : ${transactionData.paymentMethod}'),
                    Text(
                      'Jumlah : Rp ${NumberFormat.decimalPattern('id').format(transactionData.grandTotal)}',
                    ),
                    Text(
                      'Bayar : Rp ${NumberFormat.decimalPattern('id').format(transactionData.amount)}',
                    ),
                    const Divider(color: Colors.orange),
                    Spacer(),
                    Text('Yakin hapus receipt ini, coba cek dulu'),
                    Spacer(),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text(
                    'HAPUS',
                    style: TextStyle(color: Colors.white),
                  ),
                  onPressed: () async {
                    HapticFeedback.heavyImpact();
                    await ref
                        .read(orderProvider.notifier)
                        .cancelledOrder(receiptData.invoiceNo);

                    final filter = ref.read(transactionFilterProvider);

                    ref.read(transactionFilterProvider.notifier).state = filter
                        .copyWith(status: "PAID");

                    Navigator.of(context).pop(false);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${receiptData.invoiceNo} berhasil CANCELLED',
                        ),
                      ),
                    );
                    Navigator.pop(sheetContext);
                  },
                ),
                TextButton(
                  child: const Text(
                    'CANCEL',
                    style: TextStyle(color: Color(0xFFFF7A00)),
                  ),
                  onPressed: () {
                    // Dismisses dialog and returns false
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
