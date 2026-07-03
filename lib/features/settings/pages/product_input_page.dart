import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/core/database/providers/product_catagory_provider.dart';
import 'package:pos/core/database/providers/product_prices_provider.dart';
import 'package:pos/core/database/providers/product_provider.dart';
import 'package:pos/features/orders/models/category_item.dart';
import 'package:pos/features/orders/providers/category_provider.dart';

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
  String? selectedCategory;
  bool newProduct = false;

  @override
  void initState() {
    super.initState();
    newProduct = widget.product == null;
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _descriptionController.text = widget.product!.description;
      selectedCategoryId = widget.product!.categoryId;
      _loadPrices();
    }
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
    final orderTypes = ref.watch(orderTypeProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(newProduct ? 'Tambah Produk Baru' : 'Ubah Produk'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _categorySection(),

            _productNameField(),

            Text(
              "Harga",
              style: const TextStyle(
                fontSize: 20,
                height: 3.3,
                fontWeight: FontWeight.normal,
              ),
            ),

            Column(
              children: orderTypes.map((type) {
                _priceControllers.putIfAbsent(
                  type.id,
                  () => TextEditingController(),
                );
                return _buildPriceField(type);
              }).toList(),
            ),
            const SizedBox(height: 16),

            // const SizedBox(height: 32),
            _saveButton(_save),
          ],
        ),
      ),
    );
  }

  Widget _productNameField() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Produk",
          style: const TextStyle(
            fontSize: 20,
            height: 3.3,
            fontWeight: FontWeight.normal,
          ),
        ),
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            hintText: 'Nama Produk ${_nameController.text}',
            labelText: 'Nama Produk',
            prefixIcon: const Icon(Icons.shopping_cart_rounded),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _categorySection() {
    final catagory = ref.watch(productCategoryProvider);
    return catagory.when(
      data: (catagories) {
        return SizedBox(
          height: 90,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Kategori",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.normal,
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.only(top: 7),
                  scrollDirection: Axis.horizontal,
                  shrinkWrap: true,
                  itemCount: catagories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final category = catagories[index];
                    final isSelected = category.id == selectedCategoryId;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedCategoryId = category.id;
                          selectedCategory = category.name;
                        });
                      },
                      child: Container(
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
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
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

  Future<void> _loadPrices() async {
    final prices = await ref
        .read(productPriceRepositoryProvider)
        .getByProduct(widget.product!.id);

    for (final item in prices) {
      _priceControllers[item.orderTypeId] = TextEditingController(
        text: item.price.toString(),
      );
    }

    if (mounted) {
      setState(() {});
    }
  }

  Widget _buildPriceField(CategoryItem category) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: _priceControllers[category.id],
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          hintText: 'Masukan Harga ${category.name}',
          labelText: category.name,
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

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('BERHASIL')));
  }

  Widget _saveButton(Future<void> Function() save) {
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
          onPressed: () async {
            if (_nameController.text.isNotEmpty &&
                selectedCategoryId != null &&
                _priceControllers.values.every(
                  (key) => key.value.text.isNotEmpty,
                )) {
              showConfirmDialog(context);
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

  Future<bool> showConfirmDialog(BuildContext context) async {
    final Map<String, int> prices = {};
    final orderTypes = ref.watch(orderTypeProvider);

    final controllerEntries = _priceControllers.entries.toList();

    for (int i = 0; i < orderTypes.length; i++) {
      if (i < controllerEntries.length) {
        final order = orderTypes[i];
        final controller = controllerEntries[i].value;

        prices[order.name] = int.tryParse(controller.text) ?? 0;
      }
    }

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
                  Text('NAMA PRODUK : ${_nameController.text}'),
                  Text('KATEGORI : $selectedCategory'),
                  const SizedBox(height: 10),

                  ...prices.entries.map(
                    (e) => Text(
                      '${e.key.toUpperCase()} : Rp ${NumberFormat.decimalPattern('id').format(e.value)}',
                    ),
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
                    Navigator.of(context).pop(false);
                  },
                ),
                TextButton(
                  child: const Text(
                    'Confirm',
                    style: TextStyle(color: Color(0xFFFF7A00)),
                  ),
                  onPressed: () async {
                    HapticFeedback.heavyImpact();
                    _save();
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
