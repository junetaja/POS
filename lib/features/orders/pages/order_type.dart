import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/services/bluetooth_printer_service.dart';
import 'package:pos/features/orders/providers/category_provider.dart';
import 'package:pos/features/orders/providers/new_order_provider.dart';
import 'package:pos/features/settings/providers/printer_setting_provider.dart';
import 'package:pos/main.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import '../providers/table_provider.dart';

final selectedCategoryProvider = StateProvider<String>((ref) => '');

class ValidateOrderType extends ConsumerWidget {
  const ValidateOrderType({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const OrderTypePage();
  }
}

class OrderTypePage extends ConsumerWidget {
  const OrderTypePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 1200;
    final isTablet = size.width > 800 && size.width <= 1200;

    var orderTypeProviders = ref.watch(orderTypeProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Padding(
          padding: EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Choose Service',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                GridView.builder(
                  shrinkWrap: true,
                  itemCount: orderTypeProviders.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: (isDesktop || isTablet) ? 3 : 1,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: (isDesktop || isTablet)
                        ? 5
                        : 4, // Membuat tombol lebih tinggi di mobile untuk memudahkan tap target
                  ),
                  itemBuilder: (context, index) {
                    var isActive =
                        orderTypeProviders[index].name ==
                        selectedCategory; // Cek berdasarkan ID kategori

                    final orderType = orderTypeProviders[index];
                    return _menu(
                      isActive,
                      orderType.name,
                      orderType.icon,
                      onTap: () async {
                        HapticFeedback.mediumImpact();
                        ref.read(selectedNavProvider.notifier).state = 1;
                        ref.read(selectedCategoryProvider.notifier).state =
                            orderType.name;
                        // Update new order provider dengan tipe pesanan yang dipilih
                        ref
                            .read(newOrderProvider.notifier)
                            .updateOrder(
                              id: orderType.id,
                              name: 'New Customer',
                              category: orderType.category,
                              orderType: orderType.name,
                            );
                        // Setelah memilih kategori, langsung navigasi ke halaman POSDashboardPage
                        if (orderType.name == 'Dine In') {
                          showModalBottomSheet(
                            context: context,
                            isDismissible: true,
                            enableDrag: true,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (BuildContext sheetContext) =>
                                TableSelection(sheetContext: sheetContext),
                          );
                          return; // Jika sudah dipilih, tidak melakukan apa-apa saat ditekan
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const MainPage(),
                            ),
                          );
                        }
                      },
                    );
                  },
                ),
                const SizedBox(height: 32),
                // if (selectedCategory == 'Dine In')
                //   const Text(
                //     'Select Table',
                //     style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                //   ),
                // const SizedBox(height: 6),
                // if (selectedCategory == 'Dine In')
                // TableSelection(), // Menambahkan widget TableSelection di sini
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Menambahkan parameter VoidCallback? onTap ke dalam method _menu
  Widget _menu(
    bool isActive,
    String title,
    IconData icon, {
    VoidCallback? onTap,
  }) {
    return Card(
      color: isActive ? const Color(0xFFFF7A00) : Colors.white,
      clipBehavior: Clip
          .antiAlias, // Supaya efek ripple rapi mengikuti border radius Card
      child: Center(
        child: InkWell(
          onTap: onTap,
          child: ListTile(
            leading: Icon(icon),
            title: Text(title),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          ),
        ),
      ),
    );
  }
}

class TableSelection extends ConsumerWidget {
  final BuildContext sheetContext;

  const TableSelection({super.key, required this.sheetContext});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tableProviders = ref.watch(tableProvider);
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
            'PILIH TABLE',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          GridView.builder(
            shrinkWrap: true,
            itemCount: tableProviders.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
            ),
            itemBuilder: (context, index) {
              var isActive = tableProviders[index].status == "BOOKED";

              return Card(
                clipBehavior: Clip
                    .antiAlias, // Memastikan efek InkWell tidak bocor keluar sudut Card
                color: isActive ? Colors.orange : Colors.white,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    if (isActive) {
                      return; // Jika sudah BOOKED, tidak melakukan apa-apa saat ditekan
                    } else {
                      ref
                          .read(tableProvider.notifier)
                          .updateTableStatus(
                            tableProviders[index].id,
                            'BOOKED',
                          );

                      ref
                          .read(newOrderProvider.notifier)
                          .updateOrder(
                            id: 1,
                            name: 'New Customer',
                            orderType: 'Dine In',
                            category: 'Dine In',
                            tableNumber: tableProviders[index].name,
                          );
                      Navigator.pop(sheetContext);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MainPage(),
                        ),
                      );
                    }
                  },
                  child: Center(child: Text(tableProviders[index].name)),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
