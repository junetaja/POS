import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/core/database/providers/product_catagory_provider.dart';
import 'package:pos/core/database/providers/product_provider.dart';
import 'package:pos/features/orders/providers/new_order_provider.dart';
import 'package:pos/features/settings/pages/product_input_page.dart';

class ProductManagementPage extends ConsumerWidget {
  const ProductManagementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    IconData getIconMethod(int categoryId) => switch (categoryId) {
      1 => Icons.soup_kitchen_rounded,
      2 => Icons.fastfood_sharp,
      3 => Icons.emoji_food_beverage,
      4 => Icons.cookie,
      _ => Icons.help_outline,
    };
    final productItem = ref.watch(finalProductProvider);
    final selectedCategoryId = ref.watch(selectedCategoryIdProvider);

    Future<void> pullRefresh() async {
      ref.read(productProvider.notifier).refresh();
    }

    Widget categorySection() {
      final catagory = ref.watch(productCategoryProvider);
      return catagory.when(
        data: (catagories) {
          return SizedBox(
            height: 110,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              mainAxisSize: MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 15, bottom: 10, left: 20),
                  child: Text(
                    "Kategori",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.only(top: 7, left: 20),
                    scrollDirection: Axis.horizontal,
                    shrinkWrap: true,
                    itemCount: catagories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      var category = catagories[index];
                      var isSelected = category.id == selectedCategoryId;

                      return GestureDetector(
                        onTap: () {
                          ref.read(selectedCategoryIdProvider.notifier).state =
                              category.id;
                        },
                        child:
                            Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0xFFFF7A00)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Text(
                                    category.name,
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.black87,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                )
                                .animate()
                                .fadeIn(duration: 400.ms)
                                .slideY(begin: 0.15),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
        error: (e, _) => Text(e.toString()),
        loading: () => const CircularProgressIndicator(),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Product Management')),
      body: productItem.when(
        data: (product) {
          return RefreshIndicator(
            onRefresh: pullRefresh,
            child: Column(
              children: [
                categorySection(),
                const SizedBox(height: 16),

                Expanded(
                  child: Padding(
                    padding: EdgeInsetsGeometry.all(20),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final crossAxisCount = constraints.maxWidth > 1200
                            ? 5
                            : constraints.maxWidth > 800
                            ? 4
                            : 2;

                        return GridView.builder(
                          itemCount: product.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: 20,
                                mainAxisSpacing: 20,
                                childAspectRatio: 1.2,
                              ),
                          itemBuilder: (context, index) {
                            final item = product[index];

                            return Card(
                                  color: Colors.white,
                                  child: InkWell(
                                    onTap: () {
                                      HapticFeedback.mediumImpact();

                                      showModalBottomSheet(
                                        context: context,
                                        isDismissible: true,
                                        enableDrag: true,
                                        isScrollControlled: true,
                                        backgroundColor: Colors.transparent,
                                        builder: (BuildContext sheetContext) =>
                                            MenuSelection(
                                              sheetContext: sheetContext,
                                              product: item.product,
                                            ),
                                      );
                                    },
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          getIconMethod(
                                            item.product.categoryId,
                                          ),
                                          size: 30,
                                          color: Color(0xFFFF7A00),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          item.product.name,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          'Rp ${NumberFormat.decimalPattern('id').format(item.sellingPrice)}',
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .animate()
                                .fadeIn(duration: 400.ms)
                                .slideY(begin: 0.15);
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        error: (Object error, StackTrace stackTrace) {},
        loading: () {
          return null;
        },
      ),
    );
  }
}

Future<bool> showConfirmDialogDelete(
  BuildContext context,
  WidgetRef ref,
  Product productItem,
) async {
  return await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: Colors.white,
            title: const Text('Coba Cek Ulang'),
            content: Text(
              'Yakin mau hapus ${productItem.name} Harga Rp ${NumberFormat.decimalPattern('id').format(productItem.price.toInt())}',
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
                  await ref
                      .read(productProvider.notifier)
                      .deleteProduct(productItem.id);
                  Navigator.pop(context);
                  Navigator.of(context).pop(false);
                },
              ),
            ],
          );
        },
      ) ??
      false;
}

class MenuSelection extends ConsumerWidget {
  final BuildContext sheetContext;
  final Product product;

  const MenuSelection({
    super.key,
    required this.sheetContext,
    required this.product,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 1200;
    final isTablet = size.width > 800 && size.width <= 1200;

    final menu = ['UPDATE', 'DELETE'];

    return Container(
      height: MediaQuery.of(context).size.height * 0.40,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 4),
          Text(
            'PILIH MENU',
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            itemCount: menu.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
            ),
            itemBuilder: (context, index) {
              final item = menu[index];

              return Card(
                clipBehavior: Clip
                    .antiAlias, // Memastikan efek InkWell tidak bocor keluar sudut Card
                // color: isActive ? Colors.orange : Colors.white,
                color: Colors.white,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.mediumImpact();

                    item.contains('DELETE')
                        ? showConfirmDialogDelete(context, ref, product)
                        : Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ProductInputPage(product: product),
                            ),
                          );
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        item.contains('UPDATE')
                            ? Icons.tips_and_updates_rounded
                            : Icons.delete_forever_rounded,
                        size: 35,
                        color: const Color(0xFFFF7A00),
                      ),
                      Text(
                        menu[index],
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
