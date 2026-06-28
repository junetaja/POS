import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/database/providers/order_history_provider.dart';
import 'package:pos/core/database/providers/order_provider.dart';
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
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                title: Text(trx.invoiceNo),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(trx.orderType),
                    Text(DateFormat('dd/MM/yyyy HH:mm').format(trx.createdAt)),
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
                    ),
                    Text(
                      trx.status,
                      style: TextStyle(
                        color: trx.status == 'PAID'
                            ? Colors.green
                            : Colors.orange,
                      ),
                    ),
                  ],
                ),
                onTap: () async {
                  HapticFeedback.mediumImpact();

                  final receiptData = await ref
                      .read(orderRepositoryProvider)
                      .getReceiptData(trx.id);

                  showModalBottomSheet(
                    context: context,
                    isDismissible: true,
                    enableDrag: true,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (BuildContext sheetContext) =>
                        ConfirmationUpdateOrder(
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
class ConfirmationUpdateOrder extends ConsumerWidget {
  final ReceiptData receiptData;
  final BuildContext sheetContext;

  const ConfirmationUpdateOrder({
    super.key,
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
      height: MediaQuery.of(context).size.height * 0.40,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      child: Column(
        children: [
          Text(
            receiptData.invoiceNo,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(
            'Rp ${NumberFormat.decimalPattern('id').format(receiptData.grandTotal)}',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.normal),
          ),
          Text(
            DateFormat('dd/MM/yyyy HH:mm').format(receiptData.createdAt),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              InkWell(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF7A00),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'CANCELLED',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                onTap: () {
                  HapticFeedback.mediumImpact();
                  ref.read(expandWidget.notifier).state = !openPIN;
                },
              ),
              const SizedBox(height: 24),
              InkWell(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 255, 255, 255),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'CETAK ULANG',
                    style: const TextStyle(
                      color: Color(0xFFFF7A00),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                onTap: () {
                  HapticFeedback.mediumImpact();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          // TransactionDetailPage(receiptData: receiptData),
                          ReceiptPage(receiptData: receiptData),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (openPIN)
            Expanded(
              child: Padding(
                padding: EdgeInsetsGeometry.all(1),
                child: TextField(
                  keyboardType: TextInputType.number,
                  onChanged: (value) async => {
                    if (value == '12131213')
                      {
                        await ref
                            .read(orderProvider.notifier)
                            .cancelledOrder(receiptData.invoiceNo),
                        Navigator.pop(sheetContext),
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${receiptData.invoiceNo} berhasil CANCELLED',
                            ),
                          ),
                        ),
                      },
                  },
                  decoration: InputDecoration(
                    hintText: 'Masukkan PIN',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: const Color.fromARGB(255, 218, 218, 218),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
