import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/core/database/providers/product_catagory_provider.dart';
import 'package:pos/core/database/providers/product_prices_provider.dart';
import 'package:pos/core/database/providers/product_provider.dart';
import 'package:pos/core/database/tables/order_type.dart';
import 'package:pos/features/orders/providers/category_provider.dart';

final _productName = StateProvider<String>((ref) => '');
final _productPricesProvider = StateProvider<Map<int, int>>((ref) => {});
final _category = StateProvider<String>((ref) => '');
final productPriceControllerProvider =
    Provider.family<TextEditingController, int>((ref, orderTypeId) {
      return TextEditingController();
    });

class ProductInputPage extends ConsumerStatefulWidget {
  final Product? product;

  const ProductInputPage({super.key, this.product});

  @override
  ConsumerState<ProductInputPage> createState() => _ProductInputPageState();
}

class _ProductInputPageState extends ConsumerState<ProductInputPage> {
  final _nameController = TextEditingController();

  final _descriptionController = TextEditingController();

  final Map<int, TextEditingController> _priceControllers = {};

  int? selectedCategoryId;

  @override
  void initState() {
    super.initState();

    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _descriptionController.text = widget.product!.description;
      selectedCategoryId = widget.product!.categoryId;
    }

    final catagory = ref.watch(productCategoryProvider);

    final orderTypes = ref.watch(orderTypeProvider);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();

    for (final controller in _priceControllers.values) {
      controller.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Product')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ProductNameField(product: product),
            const SizedBox(height: 16),

            // ProductPriceSection(product: product),
            _buildPriceField(widget.product!),
            const SizedBox(height: 16),

            CategorySection(),
            const SizedBox(height: 32),

            SaveButton(save: _save()),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceField(Product product) {
    _priceControllers.putIfAbsent(product.id, () => TextEditingController());

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: _priceControllers[product.id],
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: product.name,
          prefixIcon: const Icon(Icons.monetization_on),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final Map<int, int> prices = {};

    for (final item in _priceControllers.entries) {
      prices[item.key] = int.tryParse(item.value.text) ?? 0;
    }

    await ref
        .read(productProvider.notifier)
        .saveNewProduct(
          widget.product?.id,

          _nameController.text,

          selectedCategoryId!,

          prices.values.first,

          prices,
        );
  }
}

class SaveButton extends ConsumerWidget {
  // final Product product;
  final Future save;
  const SaveButton({super.key, required this.save});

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
              save;
              // _save();
              // showConfirmDialog(
              //   context,
              //   ref,
              //   product,
              //   prices,
              //   ref.watch(_category),
              // );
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

class ProductInputPages extends ConsumerWidget {
  final Product? product;
  const ProductInputPages({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Product')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProductNameField(product: product),
            const SizedBox(height: 16),

            ProductPriceSection(product: product),
            const SizedBox(height: 16),

            CategorySection(),
            const SizedBox(height: 32),

            // SaveButton(product: product),
          ],
        ),
      ),
    );
  }
}

class ProductNameField extends ConsumerWidget {
  final Product? product;
  const ProductNameField({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextField(
      onChanged: (value) => {ref.read(_productName.notifier).state = value},
      decoration: InputDecoration(
        hintText: product != null ? product?.name : 'Product Name',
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
    final orderTypes = ref.watch(orderTypeProvider);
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
  final Product? product;
  const ProductPriceSection({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderTypes = ref.watch(orderTypeProvider);
    final prices = ref.watch(_productPricesProvider);
    if (product != null) {
      final oldPrices = ref
          .watch(productPriceRepositoryProvider)
          .getByProduct(product!.id);
    }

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

Future<bool> showConfirmDialog(
  BuildContext context,
  WidgetRef ref,
  Product product,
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
                Text('Produk : ${product.name}'),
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

                  await ref
                      .read(productProvider.notifier)
                      .saveNewProduct(
                        product.id,
                        product.name,
                        ref.watch(selectedCategoryIdProvider),
                        prices.entries.first.value,
                        prices,
                      );
                  Navigator.of(context).pop(false);
                },
              ),
            ],
          );
        },
      ) ??
      false;
}
