import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/main.dart';

class PaymentSummaryCard extends ConsumerWidget {
  final String title;
  final int amount;
  final int transactions;

  const PaymentSummaryCard({
    super.key,
    required this.title,
    required this.amount,
    required this.transactions,
  });

  IconData getIconMethod(String method) => switch (method) {
    'QRIS' => Icons.qr_code_rounded,
    'Cash' => Icons.payments_rounded,
    'Debit Card' => Icons.credit_card_rounded,
    'E-Wallet' => Icons.account_balance_wallet_rounded,
    'Grab Food' => Icons.delivery_dining_rounded,
    'Go Food' => Icons.delivery_dining_rounded,
    'Shopee Food' => Icons.delivery_dining_rounded,
    _ => Icons.help_outline,
  };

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      child: Card(
        color: Colors.white,
        child: ListTile(
          leading: Icon(getIconMethod(title), color: getIconColors(title)),
          title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('$transactions transaksi'),
          trailing: Text(
            NumberFormat.currency(
              locale: 'id',
              symbol: 'Rp ',
              decimalDigits: 0,
            ).format(amount),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
      onTap: () {
        ref.read(selectedNavProvider.notifier).state = 3;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainPage()),
        );
      },
    );
  }
}
