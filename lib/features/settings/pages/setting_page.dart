import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/providers/product_catagory_provider.dart';
import 'package:pos/features/dashboard/pages/dashboard_stats.dart';
import 'package:pos/features/ingredients/pages/ingredient_page.dart';
import 'package:pos/features/settings/pages/bluetooth_setting.dart';
import 'package:pos/features/settings/pages/connection_status_card.dart';
import 'package:pos/features/settings/pages/owners_page.dart';
import 'package:pos/features/settings/pages/printer_tile.dart';
import 'package:pos/features/settings/pages/product_input_page.dart';
import 'package:pos/features/settings/pages/product_management_page.dart';
import 'package:pos/features/settings/providers/printer_setting_provider.dart';

import '../../../core/services/bluetooth_printer_service.dart';

class SettingPage extends ConsumerWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permission = ref.watch(bluetoothPermissionProvider);

    return permission.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text(e.toString()))),
      data: (_) {
        return Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cardWidth = constraints.maxWidth / 4;
                    final cardHeight = cardWidth / 0.4;
                    return SizedBox(
                      height: cardHeight,
                      child: GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        childAspectRatio: 1.6,
                        children: [
                          GestureDetector(
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                isDismissible: true,
                                enableDrag: true,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (BuildContext sheetContext) =>
                                    MenuSelection(sheetContext: sheetContext),
                              );

                              HapticFeedback.mediumImpact();
                            },
                            child: DashboardStatisticCard(
                              title: 'OWNER',
                              value: '',
                              icon: Icons.security,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SettingContent(),
                                ),
                              );
                              HapticFeedback.mediumImpact();
                            },
                            child: DashboardStatisticCard(
                              title: 'BLUETOOTH',
                              value: '',
                              icon: Icons.bluetooth,
                            ),
                          ),

                          GestureDetector(
                            onTap: () {},
                            child: DashboardStatisticCard(
                              title: 'STOCK',
                              value: '',
                              icon: Icons.add_shopping_cart_outlined,
                            ),
                          ),

                          GestureDetector(
                            onTap: () {
                              // Navigator.push(
                              //   context,
                              //   MaterialPageRoute(
                              //     builder: (_) => const IngredientPage(),
                              //   ),
                              // );
                              // HapticFeedback.mediumImpact();
                            },
                            child: DashboardStatisticCard(
                              title: 'Rata-rata',
                              value: '',
                              icon: Icons.bar_chart,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class MenuSelection extends ConsumerWidget {
  final BuildContext sheetContext;
  const MenuSelection({super.key, required this.sheetContext});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 1200;
    final isTablet = size.width > 800 && size.width <= 1200;

    final menu = ['TAMBAH PRODUCT', 'CARI PRODUCT'];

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
                    ref.read(selectedCategoryIdProvider.notifier).state = 0;
                    HapticFeedback.mediumImpact();
                    Navigator.pop(sheetContext);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => item.contains('TAMBAH')
                            ? const ProductInputPage()
                            : const ProductManagementPage(),
                      ),
                    );
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        item.contains('TAMBAH') ? Icons.add : Icons.search,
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
