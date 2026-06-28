import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/providers/ingredient_provider.dart';

class PurchasesPage extends ConsumerWidget {
  const PurchasesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ingredients = ref.watch(ingredientsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Stock')),
      body: ingredients.when(
        data: (ingredient) {
          print(ingredient.length);
          return Column(children: [
            
          ],);
          GridView.builder(
            padding: EdgeInsets.all(30),
            shrinkWrap: true,
            itemCount: ingredient.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (context, index) {
              final item = ingredient[index];
              return ProductCard(
                name: item.name,
                price: item.currentStock,
                image: '',
                onAdd: () {},
              );
            },
          );
        },

        loading: () => const CircularProgressIndicator(),

        error: (e, _) => Text(e.toString()),
      ),
    );
  }
}

// class PurchasedItem extends ConsumerWidget {
//   const PurchasedItem({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {

//     return transactions.when(
//       data: (items) {
//         if (items.isEmpty) {
//           return const Center(child: Text('Belum ada transaksi'));
//         }

//         return ListView.builder(
//           itemCount: items.length,
//           itemBuilder: (_, index) {
//             final trx = items[index];

//             return Card(
//               margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               child: ListTile(
//                 title: Text(trx.invoiceNo),
//                 subtitle: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(trx.orderType),
//                     Text(DateFormat('dd/MM/yyyy HH:mm').format(trx.createdAt)),
//                   ],
//                 ),
//                 trailing: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     Text(
//                       NumberFormat.currency(
//                         locale: 'id',
//                         symbol: 'Rp ',
//                         decimalDigits: 0,
//                       ).format(trx.grandTotal),
//                     ),
//                     Text(
//                       trx.status,
//                       style: TextStyle(
//                         color: trx.status == 'PAID'
//                             ? Colors.green
//                             : Colors.orange,
//                       ),
//                     ),
//                   ],
//                 ),
//                 onTap: () async {
//                   HapticFeedback.mediumImpact();

//                   final receiptData = await ref
//                       .read(orderRepositoryProvider)
//                       .getReceiptData(trx.id);

//                   showModalBottomSheet(
//                     context: context,
//                     isDismissible: true,
//                     enableDrag: true,
//                     isScrollControlled: true,
//                     backgroundColor: Colors.transparent,
//                     builder: (BuildContext sheetContext) =>
//                         ConfirmationUpdateOrder(
//                           receiptData: receiptData,
//                           sheetContext: sheetContext,
//                         ),
//                   );
//                 },
//               ),
//             );
//           },
//         );
//       },
//       loading: () => const Center(child: CircularProgressIndicator()),

//       error: (e, _) => Center(child: Text(e.toString())),
//     );
//   }
// }

class ProductCard extends StatelessWidget {
  final VoidCallback onAdd;
  final String name;
  final int price;
  final String image;

  const ProductCard({
    super.key,
    required this.name,
    required this.price,
    required this.image,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 1200;
    final isTablet = size.width > 800 && size.width <= 1200;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              // child: Image.asset(
              //   'assets/images/soto.jpg',
              //   width: double.infinity,
              //   fit: BoxFit.cover,
              // ),

              // Image.network(
              //   image,
              //   width: double.infinity,
              //   fit: BoxFit.cover,
              // ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: onAdd,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            name,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${(price)}',
                          style: TextStyle(
                            color: price >= 100
                                ? const Color.fromARGB(255, 119, 229, 115)
                                : const Color.fromARGB(255, 253, 69, 69),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // GestureDetector(
                //   onTap: onAdd,
                //   child: Container(
                //     width: isDesktop || isTablet ? 52 : 40,
                //     height: isDesktop || isTablet ? 52 : 40,
                //     decoration: BoxDecoration(
                //       color: const Color(0xFFFF7A00),
                //       borderRadius: BorderRadius.circular(18),
                //     ),
                //     child: const Icon(Icons.add, color: Colors.white),
                //   ),
                // ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
