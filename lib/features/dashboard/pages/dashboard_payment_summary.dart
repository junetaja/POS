import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PaymentSummaryCard extends StatelessWidget {
  final String title;
  final int amount;
  final int transactions;

  const PaymentSummaryCard({
    super.key,
    required this.title,
    required this.amount,
    required this.transactions,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: Card(
        child: ListTile(
          leading: const Icon(Icons.payments),
          title: Text(title),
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
      onTap: () {},
    );
  }
}
