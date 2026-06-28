import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/providers/product_catagory_provider.dart';
import 'package:pos/core/database/providers/product_provider.dart';
import 'package:pos/features/orders/providers/category_provider.dart';

final _productName = StateProvider<String>((ref) => '');
final _productPricesProvider = StateProvider<Map<int, int>>((ref) => {});
final _category = StateProvider<String>((ref) => '');
final _basePrice = StateProvider<int>((ref) => 0);

class ProductInputPage extends ConsumerWidget {
  const ProductInputPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Product')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProductNameField(),
            const SizedBox(height: 16),

            ProductPriceSection(),
            const SizedBox(height: 16),

            CategorySection(),
            const SizedBox(height: 32),

            SaveButton(),
          ],
        ),
      ),
    );
  }
}

class SaveButton extends ConsumerWidget {
  const SaveButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prices = ref.watch(_productPricesProvider);
    var productName = ref.watch(_productName);
    return SizedBox(
      width: 200,
      height: 150,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 50, top: 30),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF7A00),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          onPressed: () {
            if (productName.isNotEmpty &&
                prices.isNotEmpty &&
                ref.watch(selectedCategoryIdProvider) > 0) {
              showConfirmDialog(
                context,
                ref,
                productName,
                prices,
                ref.watch(_category),
              );
            } else {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('Lengkapi semua form')));
            }
          },
          child: const Text(
            'SAVE',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}

class ProductNameField extends ConsumerWidget {
  const ProductNameField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextField(
      onChanged: (value) => {ref.read(_productName.notifier).state = value},
      decoration: InputDecoration(
        hintText: 'Product Name',
        prefixIcon: const Icon(Icons.shopping_cart_rounded),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class CategorySection extends ConsumerWidget {
  const CategorySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(selectedCategoryIdProvider);
    final catagory = ref.watch(productCategoryProvider);

    return catagory.when(
      data: (catagories) {
        return SizedBox(
          height: 54,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            shrinkWrap: true,
            itemCount: catagories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final category = catagories[index];
              final isSelected = category.id == selectedId;

              return GestureDetector(
                onTap: () {
                  ref.read(selectedCategoryIdProvider.notifier).state =
                      category.id;
                  ref.read(_category.notifier).state = category.name;
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFFF7A00) : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    category.name,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
      error: (e, _) => Text(e.toString()),
      loading: () => const CircularProgressIndicator(),
    );
  }
}

class ProductPriceSection extends ConsumerWidget {
  const ProductPriceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderTypes = ref.watch(orderTypeProvider);
    final prices = ref.watch(_productPricesProvider);

    return Column(
      children: orderTypes.map((type) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: TextField(
            keyboardType: TextInputType.number,
            onChanged: (value) {
              final price = int.tryParse(value) ?? 0;

              ref.read(_productPricesProvider.notifier).state = {
                ...prices,
                type.id: price,
              };
            },
            decoration: InputDecoration(
              hintText: 'Masukan Harga ${type.name}',
              prefixIcon: const Icon(Icons.monetization_on),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// class ProductPriceSection extends ConsumerWidget {
//   const ProductPriceSection({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final orderTypes = ref.watch(orderTypeProvider);

//     return ListView.builder(
//       itemCount: orderTypes.length,
//       itemBuilder: (_, index) {
//         return Expanded(
//           flex: 0,
//           child: Padding(
//             padding: const EdgeInsets.only(bottom: 40, top: 10),
//             child: TextField(
//               onChanged: (value) => {
//                 if (value.isNotEmpty)
//                   ref.read(_productPrice.notifier).state = int.parse(value),
//               },
//               keyboardType: TextInputType.number,
//               decoration: InputDecoration(
//                 hintText: 'Price',
//                 prefixIcon: const Icon(Icons.monetization_on),
//                 filled: true,
//                 fillColor: Colors.white,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(20),
//                   borderSide: BorderSide.none,
//                 ),
//               ),
//             ),
//           ),
//         );
//         // final type = orderTypes[index];

//         // return TextFormField(
//         //   controller: controllers[type.id],
//         //   decoration: InputDecoration(labelText: type.name),
//         //   keyboardType: TextInputType.number,
//         // );
//       },
//     );
//   }
// }

Future<bool> showConfirmDialog(
  BuildContext context,
  WidgetRef ref,
  String productName,
  Map<int, int> prices,
  String category,
) async {
  return await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: Colors.white,
            title: const Text('Coba Cek Ulang ya'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Produk : $productName'),
                Text('Kategori : $category'),
                const SizedBox(height: 10),

                ...prices.entries.map(
                  (e) => Text('Order Type ${e.key} : Rp ${e.value}'),
                ),
              ],
            ),
            actions: <Widget>[
              TextButton(
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.black),
                ),
                onPressed: () {
                  // Dismisses dialog and returns false
                  Navigator.of(context).pop(false);
                },
              ),
              TextButton(
                child: const Text(
                  'Confirm',
                  style: TextStyle(color: Color(0xFFFF7A00)),
                ),
                onPressed: () async {
                  HapticFeedback.mediumImpact();

                  // await ref
                  //     .read(productProvider.notifier)
                  //     .saveNewProduct(
                  //       0,
                  //       productName,
                  //       ref.watch(selectedCategoryIdProvider),
                  //       prices.entries.first.value,
                  //       prices,
                  //     );
                  Navigator.of(context).pop(false);
                },
              ),
            ],
          );
        },
      ) ??
      false;
}
