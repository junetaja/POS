import 'dart:async';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart' hide Column;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/core/database/providers/dashboard_provider.dart';
import 'package:pos/core/database/providers/order_provider.dart';
import 'package:pos/core/database/providers/payment_method_provider.dart';
import 'package:pos/core/database/providers/payment_provider.dart';
import 'package:pos/core/database/providers/product_catagory_provider.dart';
import 'package:pos/core/database/providers/product_provider.dart';
import 'package:pos/core/services/bluetooth_printer_service.dart';

import 'package:pos/features/auth/pages/login_page.dart';
import 'package:pos/features/dashboard/pages/dashboard_page.dart';
import 'package:pos/features/orders/pages/print_receipt.dart';
import 'package:pos/features/orders/pages/transaction_history_page.dart';

import 'package:pos/features/orders/providers/new_order_provider.dart';
import 'package:pos/features/orders/providers/table_provider.dart';
import 'package:pos/features/products/models/product_prices_model.dart';
import 'package:pos/features/purchases/pages/purchases_page.dart';

import 'package:pos/features/settings/pages/setting_page.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

import 'features/cart/models/cart_item.dart';
import 'features/cart/providers/cart_provider.dart';

void main() {
  runApp(const ProviderScope(child: RestaurantPOSApp()));
}

class RestaurantPOSApp extends ConsumerWidget {
  const RestaurantPOSApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Restaurant POS',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF7A00)),
      ),
      home: const AuthWrapper(),
    );
  }
}

final selectedNavProvider = StateProvider<int>((ref) => 0);
final expandCurrentOrder = StateProvider<bool>((ref) => false);
final clock = StateProvider<String>((ref) => '');
final activeIndicator = StateProvider<int>((ref) => 0);
final appMenuProvider = StateProvider<List<Map<String, String>>>(
  (ref) => [
    {
      'name': 'Home',
      'icon': 'assets/icons/home.svg',
      'route': '/home',
      'isActive': 'true',
    },
    {
      'name': 'POS',
      'icon': 'assets/icons/pos.svg',
      'route': '/pos',
      'isActive': 'false',
    },
    {
      'name': 'Stock',
      'icon': 'assets/icons/stock.svg',
      'route': '/stock',
      'isActive': 'false',
    },
    {
      'name': 'Reports',
      'icon': 'assets/icons/reports.svg',
      'route': '/reports',
      'isActive': 'false',
    },
    {
      'name': 'Settings',
      'icon': 'assets/icons/settings.svg',
      'route': '/settings',
      'isActive': 'false',
    },
  ],
);

final List<Widget> _screens = [
  DashboardPage(),
  POSDashboardPage(),
  PurchasesPage(),
  TransactionHistoryPage(),
  SettingPage(),
];

class MainPage extends ConsumerStatefulWidget {
  const MainPage({super.key});

  @override
  ConsumerState<MainPage> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.invalidate(printerListProvider);
      await ref.read(printerProvider.notifier).autoReconnect();
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedNav = ref.watch(selectedNavProvider);
    final cartItems = ref.watch(cartProvider);
    final productItem = ref.watch(productProvider);
    final appMenu = ref.watch(appMenuProvider);
    final stats = ref.watch(statisticsProvider);

    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 1200;
    final isTablet = size.width > 800 && size.width <= 1200;

    return Scaffold(
      bottomNavigationBar: !isDesktop || isTablet
          ? NavigationBar(
              // labelBehavior: NavigationDestination(icon: icon, label: label),
              backgroundColor: const Color.fromARGB(255, 255, 255, 255),
              indicatorColor: const Color(0xFFFF7A00),
              selectedIndex: selectedNav,
              onDestinationSelected: (index) {
                HapticFeedback.mediumImpact();
                ref.read(selectedNavProvider.notifier).state = index;
                ref.read(dashboardFilterProvider.notifier).state =
                    DashboardFilter.weekly;

                if (index == 0) {
                  ref.read(dashboardFilterProvider.notifier).state =
                      DashboardFilter.daily;
                }
                // if (index == 0) {
                //   ref.read(appMenuProvider.notifier).update((menus) {
                //     return menus.map((m) {
                //       if (m['name'] == 'Home') {
                //         return {...m, 'isActive': 'true'};
                //       } else {
                //         return {...m, 'isActive': 'false'};
                //       }
                //     }).toList();
                //   });
                // } else if (index == 1) {
                //   ref.read(appMenuProvider.notifier).update((menus) {
                //     return menus.map((m) {
                //       if (m['name'] == 'POS') {
                //         return {...m, 'isActive': 'true'};
                //       } else {
                //         return {...m, 'isActive': 'false'};
                //       }
                //     }).toList();
                //   });
                // } else if (index == 2) {
                //   ref.read(appMenuProvider.notifier).update((menus) {
                //     return menus.map((m) {
                //       if (m['name'] == 'Stock') {
                //         return {...m, 'isActive': 'true'};
                //       } else {
                //         return {...m, 'isActive': 'false'};
                //       }
                //     }).toList();
                //   });
                // } else if (index == 3) {
                //   ref.read(appMenuProvider.notifier).update((menus) {
                //     return menus.map((m) {
                //       if (m['name'] == 'Reports') {
                //         return {...m, 'isActive': 'true'};
                //       } else {
                //         return {...m, 'isActive': 'false'};
                //       }
                //     }).toList();
                //   });
                // } else if (index == 4) {
                //   ref.read(appMenuProvider.notifier).update((menus) {
                //     return menus.map((m) {
                //       if (m['name'] == 'Settings') {
                //         return {...m, 'isActive': 'true'};
                //       } else {
                //         return {...m, 'isActive': 'false'};
                //       }
                //     }).toList();
                //   });
                // }
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_rounded),
                  label: 'Home',
                  selectedIcon: Icon(Icons.home_rounded, color: Colors.white),
                ),
                NavigationDestination(
                  icon: Icon(Icons.restaurant_menu_rounded),
                  label: 'POS',
                  selectedIcon: Icon(
                    Icons.restaurant_menu_rounded,
                    color: Colors.white,
                  ),
                ),
                NavigationDestination(
                  icon: Icon(Icons.inventory_2_rounded),
                  label: 'Stock',
                  selectedIcon: Icon(
                    Icons.inventory_2_rounded,
                    color: Colors.white,
                  ),
                ),
                NavigationDestination(
                  icon: Icon(Icons.bar_chart_rounded),
                  label: 'Reports',
                  selectedIcon: Icon(
                    Icons.bar_chart_rounded,
                    color: Colors.white,
                  ),
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_rounded),
                  label: 'Settings',
                  selectedIcon: Icon(
                    Icons.settings_rounded,
                    color: Colors.white,
                  ),
                ),
              ],
            )
          : null,
      body: SafeArea(
        child: Row(
          children: [
            if (isDesktop || isTablet)
              Expanded(
                flex: 1,
                child: NavigationRail(
                  backgroundColor: const Color(0xFF0F172A),
                  destinations: [
                    NavigationRailDestination(
                      padding: EdgeInsets.all(30),
                      icon: Icon(Icons.home_rounded),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      padding: EdgeInsets.all(30),
                      icon: Icon(Icons.restaurant_menu_rounded),
                      label: Text('POS'),
                    ),
                    NavigationRailDestination(
                      padding: EdgeInsets.all(30),
                      icon: Icon(Icons.inventory_2_rounded),
                      label: Text('Stock'),
                    ),
                    NavigationRailDestination(
                      padding: EdgeInsets.all(30),
                      icon: Icon(Icons.bar_chart_rounded),
                      label: Text('Reports'),
                    ),
                    NavigationRailDestination(
                      padding: EdgeInsets.all(30),
                      icon: Icon(Icons.settings_rounded),
                      label: Text('Settings'),
                    ),
                  ],
                  selectedIndex: selectedNav,
                  onDestinationSelected: (index) {
                    HapticFeedback.mediumImpact();
                    ref.read(selectedNavProvider.notifier).state = index;
                    print('Selected Nav: $index');
                  },
                ),
              ),
            const VerticalDivider(
              thickness: 1,
              width: 1,
              color: Color.fromARGB(255, 255, 149, 0),
            ),
            Expanded(
              flex: 11,
              child: IndexedStack(index: selectedNav, children: _screens),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeDashboardPage extends StatefulWidget {
  const HomeDashboardPage({super.key});

  @override
  State<HomeDashboardPage> createState() => _HomeDashboardPage();
}

class _HomeDashboardPage extends State<HomeDashboardPage> {
  String _timeString = "";
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    // Set waktu awal
    _timeString = _formatDateTime(DateTime.now());
    // Update setiap detik
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (Timer t) => _getCurrentTime(),
    );
  }

  void _getCurrentTime() {
    setState(() {
      _timeString = _formatDateTime(DateTime.now());
    });
  }

  String _formatDateTime(DateTime dateTime) {
    // Format HH:MM:SS
    return "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}";
  }

  @override
  void dispose() {
    _timer.cancel(); // Hentikan timer saat widget ditutup
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Text(
          _timeString,
          style: const TextStyle(
            color: Colors.greenAccent,
            fontSize: 60,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
      ),
    );
  }
}

// ignore: must_be_immutable
class POSDashboardPage extends ConsumerWidget {
  bool isLoading = false;
  POSDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final extendCurrentOrder = ref.watch(expandCurrentOrder);
    final cartItems = ref.watch(cartProvider);
    final productItem = ref.watch(finalProductProvider);
    final catagory = ref.watch(productCategoryProvider);

    List<Catagory> catagories = [];
    catagory.when(
      data: (List<Catagory> data) {
        catagories = List.from(data);
      },
      error: (Object error, StackTrace stackTrace) {},
      loading: () {},
    );

    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 1200;
    final isTablet = size.width > 800 && size.width <= 1200;

    List<ProductWithPrice> product = [];
    productItem.when(
      data: (List<ProductWithPrice> data) {
        product = data;
      },
      error: (Object error, StackTrace stackTrace) {
        print(error);
      },
      loading: () {},
    );

    return SafeArea(
      child: Row(
        children: [
          Expanded(
            flex: 8,
            child: Column(
              children: [
                Column(
                  children: [
                    const HeaderSection(),
                    const SizedBox(height: 5),
                    CategorySection(catagories: catagories),
                    SizedBox(height: 10),
                  ],
                ),
                Expanded(
                  child:
                      // const ProductSkeletonGrid(),
                      isLoading
                      ? const ProductSkeletonGrid()
                      : ProductWithCategory(products: product),
                ),
                if (!isTablet && !isDesktop)
                  if (cartItems.isNotEmpty)
                    Expanded(
                      flex: extendCurrentOrder ? 120 : 0,
                      child: OrderPanelMobile(cartItems: cartItems),
                    ),
              ],
            ),
          ),
          if (isDesktop || isTablet)
            Expanded(flex: 4, child: OrderPanel(cartItems: cartItems)),
        ],
      ),
    );
  }
}

class SidebarMenu extends ConsumerWidget {
  const SidebarMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appMenu = ref.watch(appMenuProvider);
    return Container(
      width: 110,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFFFF7A00),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Center(
              child: Text(
                'R',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: const Color.fromARGB(
                        255,
                        248,
                        3,
                        3,
                      ).withValues(alpha: 0.04),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: appMenu.map((menu) {
                    return SidebarButton(
                      menu: menu,
                      icon: menu['name'] == 'Home'
                          ? Icons.home_rounded
                          : menu['name'] == 'POS'
                          ? Icons.restaurant_menu_rounded
                          : menu['name'] == 'Stock'
                          ? Icons.inventory_2_rounded
                          : menu['name'] == 'Reports'
                          ? Icons.bar_chart_rounded
                          : menu['name'] == 'Settings'
                          ? Icons.settings_rounded
                          : Icons.help_rounded,
                      active: menu['isActive'] == 'true',
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          // const SidebarButton(icon: Icons.home_rounded, active: false),
          // const SidebarButton(
          //   icon: Icons.restaurant_menu_rounded,
          //   active: true,
          // ),
          // const SidebarButton(icon: Icons.inventory_2_rounded, active: false),
          // const SidebarButton(icon: Icons.bar_chart_rounded, active: false),
          // const SidebarButton(icon: Icons.settings_rounded, active: false),
        ],
      ),
    );
  }
}

class SidebarButton extends ConsumerWidget {
  final IconData icon;
  final bool active;
  final Map<String, String>? menu;

  const SidebarButton({
    super.key,
    required this.icon,
    required this.active,
    this.menu,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      onTap: () {
        // Update active state in appMenuProvider
        ref.read(appMenuProvider.notifier).update((menus) {
          return menus.map((m) {
            if (m['name'] == menu?['name']) {
              return {...m, 'isActive': 'true'};
            } else {
              return {...m, 'isActive': 'false'};
            }
          }).toList();
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: active ? const Color(0xFFFF7A00) : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }
}

class HeaderSection extends ConsumerWidget {
  const HeaderSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 1200;
    final isTablet = size.width > 800 && size.width <= 1200;

    return Row(
      children: [
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: EdgeInsetsGeometry.all(15),
            child: TextField(
              onChanged: (value) => {
                if (value.length > 3 || value.isEmpty)
                  ref.read(searchProvider.notifier).state = value.toLowerCase(),
              },
              decoration: InputDecoration(
                hintText: 'Search menu...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),

        const Padding(
          padding: EdgeInsetsGeometry.directional(end: 20, start: 10),
          child: CircleAvatar(
            radius: 26,
            backgroundColor: Colors.white,
            child: Icon(Icons.person),
          ),
        ),
      ],
    );
  }
}

// ignore: must_be_immutable
class CategorySection extends ConsumerWidget {
  final List<Catagory> catagories;

  const CategorySection({super.key, required this.catagories});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(selectedCategoryIdProvider);

    final List<Catagory> completeCategories = [
      Catagory(
        id: 0,
        name: 'All Menu',
        description: '',
        createdAt: DateTime.now(),
      ),
      ...catagories,
    ];
    return Padding(
      padding: const EdgeInsets.only(left: 25, right: 25),
      child: SizedBox(
        height: 54,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          shrinkWrap: true,
          itemCount: completeCategories.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final category = completeCategories[index];
            final isSelected = category.id == selectedId;

            return GestureDetector(
              onTap: () {
                ref.read(selectedCategoryIdProvider.notifier).state =
                    category.id;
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
      ),
    );
  }
}

// ignore: must_be_immutable
class ProductWithCategory extends ConsumerWidget {
  List<ProductWithPrice> products;

  ProductWithCategory({super.key, required this.products});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 1200;
    final isTablet = size.width > 800 && size.width <= 1200;
    return GridView.builder(
      padding: EdgeInsets.all(20),
      shrinkWrap: true,
      itemCount: products.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isDesktop || isTablet ? 3 : 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductCard2(
          name: product.product.name,
          price: product.sellingPrice.toDouble(),
          image: "product.image.toString()",
          category: product.product.categoryId,
          onAdd: () {
            HapticFeedback.heavyImpact();
            ref
                .read(cartProvider.notifier)
                .addItem(
                  product.product.id,
                  product.product.name,
                  product.sellingPrice.toInt(),
                  product.sellingPrice.toInt(),
                );
          },
        ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.15);
      },
    );
  }
}

class ProductSkeletonGrid extends StatelessWidget {
  const ProductSkeletonGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      itemCount: 6,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 18,
                        width: 120,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 16,
                        width: 80,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(duration: 300.ms);
      },
    );
  }
}

class ProductCard extends StatelessWidget {
  final VoidCallback onAdd;
  final String name;
  final double price;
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
                        'Rp ${NumberFormat.decimalPattern('id').format(price)}',
                        style: const TextStyle(
                          color: Color(0xFFFF7A00),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: onAdd,
                  child: Container(
                    width: isDesktop || isTablet ? 52 : 40,
                    height: isDesktop || isTablet ? 52 : 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF7A00),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProductCard2 extends StatelessWidget {
  final VoidCallback onAdd;
  final String name;
  final double price;
  final String image;
  final int category;
  const ProductCard2({
    super.key,
    required this.onAdd,
    required this.name,
    required this.price,
    required this.image,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    IconData getIconMethod(int categoryId) => switch (categoryId) {
      1 => Icons.soup_kitchen_rounded,
      2 => Icons.fastfood_sharp,
      3 => Icons.emoji_food_beverage,
      4 => Icons.cookie,
      _ => Icons.help_outline,
    };

    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: Icon(
                    getIconMethod(category),
                    size: 50,
                    color: const Color.fromARGB(255, 255, 244, 231),
                  ),
                ),
              ),

              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                "Rp ${NumberFormat.decimalPattern('id').format(price)}",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFFF7A00),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                height: 42,
                child: ElevatedButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text("Tambah"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7A00),
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class OrderPanelMobile extends ConsumerWidget {
  final List<CartItem> cartItems;
  const OrderPanelMobile({super.key, required this.cartItems});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newOrder = ref.watch(newOrderProvider);
    final tableProviders = ref.watch(tableProvider);
    final extendCurrentOrder = ref.watch(expandCurrentOrder);

    // final _expandCurrentOrder = ref.watch(expandCurrentOrder);
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(32),
      ),
      child: (Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          ref.read(expandCurrentOrder.notifier).state =
                              !extendCurrentOrder;
                        },
                        child: (Text(
                          '${cartItems.fold(0, (sum, item) => sum + item.qty)} items -',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        )),
                      ),

                      InkWell(
                        onTap: () {
                          // Cari index meja berdasarkan TableNumber yang ada di newOrder
                          var tableIndex = tableProviders.indexWhere(
                            (table) => table.name == newOrder.tableNumber,
                          );
                          Navigator.pop(context);

                          // Jika ditemukan, update status meja menjadi 'Available' dan reset tableNumber di newOrder
                          ref
                              .read(tableProvider.notifier)
                              .updateTableStatus(tableIndex + 1, 'Available');
                          ref.read(newOrderProvider.notifier).resetOrder();
                        },

                        child: Container(
                          margin: EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF7A00),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            newOrder.orderType,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Text(
                      //   newOrder.tableNumber.isNotEmpty
                      //       ? newOrder.tableNumber.toString()
                      //       : newOrder.name,
                      //   style: const TextStyle(color: Colors.white),
                      // ),
                      Text(
                        'Rp ${NumberFormat.decimalPattern('id').format(cartItems.fold(0.0, (sum, item) => sum + item.price).round())}',
                        style: const TextStyle(color: Color(0xFFFF7A00)),
                      ),
                    ],
                  ),
                ],
              ),

              InkWell(
                onTap: () {
                  // // Cari index meja berdasarkan TableNumber yang ada di newOrder
                  // var tableIndex = tableProviders.indexWhere(
                  //   (table) => table.name == newOrder.tableNumber,
                  // );
                  // Navigator.pop(context);

                  // // Jika ditemukan, update status meja menjadi 'Available' dan reset tableNumber di newOrder
                  // ref
                  //     .read(tableProvider.notifier)
                  //     .updateTableStatus(tableIndex + 1, 'Available');
                  // ref.read(newOrderProvider.notifier).resetOrder();
                },
                child: SizedBox(
                  height: 60,
                  width: 60,
                  child: IconButton.filled(
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(
                        const Color(0xFFFF7A00),
                      ),
                    ),
                    color: Colors.white,
                    iconSize: 45,
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      ref.read(expandCurrentOrder.notifier).state =
                          !extendCurrentOrder;
                    },

                    icon: Icon(
                      extendCurrentOrder
                          ? Icons.keyboard_arrow_down_rounded
                          : Icons.navigate_next_rounded,
                    ),
                  ),
                ),
              ),
            ],
          ),

          if (extendCurrentOrder)
            Expanded(
              child: ListView.separated(
                itemCount: cartItems.length,
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final item = cartItems[index];

                  return Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      // color: const Color(0xFF1E293B),
                      color: Color.fromARGB(255, 255, 255, 255),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: const TextStyle(
                                  color: Color(0xFF1E293B),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Qty: ${item.qty}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Rp ${NumberFormat.decimalPattern('id').format(item.price)}',
                              style: const TextStyle(
                                color: Color(0xFFFF7A00),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                ActionButton(
                                  icon: Icons.remove,
                                  dark: true,
                                  onTap: () {
                                    HapticFeedback.mediumImpact();
                                    ref
                                        .read(cartProvider.notifier)
                                        .removeItem(item.name, item.basePrice);

                                    if (ref.watch(cartProvider).isEmpty) {
                                      ref
                                              .read(expandCurrentOrder.notifier)
                                              .state =
                                          false;
                                    }
                                  },
                                ),
                                const SizedBox(width: 10),
                                ActionButton(
                                  icon: Icons.add,
                                  dark: false,
                                  onTap: () {
                                    HapticFeedback.mediumImpact();
                                    ref
                                        .read(cartProvider.notifier)
                                        .addItem(
                                          item.productId,
                                          item.name,
                                          item.price,
                                          item.basePrice,
                                        );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          // const SizedBox(height: 10),
          // SummaryRow(
          //   title: 'Subtotal',
          //   value:
          //       'Rp ${NumberFormat.decimalPattern('id').format(cartItems.fold(0, (sum, item) => sum + item.price))}',
          // ),
          // with TAX
          // const SizedBox(height: 10),
          // SummaryRow(
          //   title: 'Tax',
          //   value:
          //       'Rp ${NumberFormat.decimalPattern('id').format(cartItems.fold(0.0, (sum, item) => sum + item.price * 10 / 100))}',
          // ),
          // const SizedBox(height: 10),
          !extendCurrentOrder
              ? const SizedBox(height: 1)
              : _buttonNext(context, ref),
        ],
      )).animate().shimmer(duration: extendCurrentOrder ? 700.ms : 100.ms),
    );
  }

  Widget _buttonNext(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        const SizedBox(height: 15),
        SummaryRow(
          title: 'Total',
          value:
              // with TAX
              // 'Rp ${NumberFormat.decimalPattern('id').format(cartItems.fold(0.0, (sum, item) => sum + item.price * 1.1).round())}',
              'Rp ${NumberFormat.decimalPattern('id').format(cartItems.fold(0.0, (sum, item) => sum + item.price).round())}',
          big: true,
        ).animate().shimmer(duration: 900.ms),

        const SizedBox(height: 15),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF7A00),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            onPressed: () {
              if (cartItems.isEmpty) return;
              ref.read(expandCurrentOrder.notifier).state = false;
              ref.watch(paymentMethodsProvider);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PaymentSelectionPage()),
              );
            },
            child: const Text(
              'BAYAR',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}

class OrderPanel extends ConsumerWidget {
  final List<CartItem> cartItems;

  const OrderPanel({super.key, required this.cartItems});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newOrder = ref.watch(newOrderProvider);
    final tableProviders = ref.watch(tableProvider);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Current Order',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    newOrder.tableNumber.isNotEmpty
                        ? newOrder.tableNumber.toString()
                        : newOrder.name,
                    style: const TextStyle(color: Colors.white54),
                  ),
                ],
              ),
              InkWell(
                onTap: () {
                  // Cari index meja berdasarkan TableNumber yang ada di newOrder
                  var tableIndex = tableProviders.indexWhere(
                    (table) => table.name == newOrder.tableNumber,
                  );
                  Navigator.pop(context);

                  // Jika ditemukan, update status meja menjadi 'Available' dan reset tableNumber di newOrder
                  ref
                      .read(tableProvider.notifier)
                      .updateTableStatus(tableIndex + 1, 'Available');
                },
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
                    newOrder.orderType,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.separated(
              itemCount: cartItems.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final item = cartItems[index];

                return Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Qty: ${item.qty}',
                              style: const TextStyle(color: Colors.white54),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Rp ${NumberFormat.decimalPattern('id').format(item.price)}',
                            style: const TextStyle(
                              color: Color(0xFFFF7A00),
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              ActionButton(
                                icon: Icons.remove,
                                dark: true,
                                onTap: () {
                                  HapticFeedback.mediumImpact();
                                  ref
                                      .read(cartProvider.notifier)
                                      .removeItem(item.name, item.basePrice);
                                },
                              ),
                              const SizedBox(width: 10),
                              ActionButton(
                                icon: Icons.add,
                                dark: false,
                                onTap: () {
                                  HapticFeedback.mediumImpact();
                                  ref
                                      .read(cartProvider.notifier)
                                      .addItem(
                                        item.productId,
                                        item.name,
                                        item.price,
                                        item.basePrice,
                                      );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          SummaryRow(
            title: 'Subtotal',
            value:
                'Rp ${NumberFormat.decimalPattern('id').format(cartItems.fold(0, (sum, item) => sum + item.price))}',
          ),
          const SizedBox(height: 12),
          SummaryRow(
            title: 'Tax',
            value:
                'Rp ${NumberFormat.decimalPattern('id').format(cartItems.fold(0.0, (sum, item) => sum + item.price * 10 / 100))}',
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white24),
          const SizedBox(height: 16),
          SummaryRow(
            title: 'Total',
            value:
                'Rp ${NumberFormat.decimalPattern('id').format(cartItems.fold(0.0, (sum, item) => sum + item.price * 1.1).round())}',
            big: true,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF7A00),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              onPressed: () {
                HapticFeedback.mediumImpact();
                if (cartItems.isEmpty) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PaymentSelectionPage(),
                  ),
                );
              },
              child: const Text(
                'Proceed Payment',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SummaryRow extends StatelessWidget {
  final String title;
  final String value;
  final bool big;

  const SummaryRow({
    super.key,
    required this.title,
    required this.value,
    this.big = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: big ? Colors.white : Colors.white70,
            fontSize: big ? 22 : 16,
            fontWeight: big ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: const Color(0xFFFF7A00),
            fontSize: big ? 24 : 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class QRISPaymentSheet extends ConsumerStatefulWidget {
  final PaymentMethod paymentMethod;
  const QRISPaymentSheet({super.key, required this.paymentMethod});

  @override
  ConsumerState<QRISPaymentSheet> createState() => QRISPaymentSheetState();
}

class QRISPaymentSheetState extends ConsumerState<QRISPaymentSheet> {
  final scrollController = ScrollController();
  bool hasScrolled = false;

  @override
  void initState() {
    super.initState();

    ref.listenManual<int>(cashPaymentProvider, (_, _) async {
      await Future.delayed(const Duration(milliseconds: 500));
      _checkAndScroll();
    });

    ref.listenManual<int>(calculateCashProvider, (_, _) async {
      await Future.delayed(const Duration(milliseconds: 500));
      _checkAndScroll();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final cartItems = ref.read(cartProvider);
      final total = cartItems
          .fold(0.0, (sum, item) => sum + item.price)
          .round();
      if (widget.paymentMethod.name == 'QRIS') {
        ref.read(cashPaymentProvider.notifier).state = total;
      }

      if (!mounted || !scrollController.hasClients) return;

      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 1600),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  void _checkAndScroll() {
    final cartItems = ref.read(cartProvider);
    final total = cartItems.fold(0.0, (sum, item) => sum + item.price).round();

    final cash = ref.read(cashPaymentProvider);
    final change = ref.read(calculateCashProvider);

    if (cash >= total &&
        change >= 0 &&
        !hasScrolled &&
        scrollController.hasClients) {
      hasScrolled = true;

      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    }

    if (cash <= total) {
      hasScrolled = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = ref.watch(cartProvider);
    final newOrder = ref.watch(newOrderProvider);
    final total = cartItems.fold(0.0, (sum, item) => sum + item.price).round();
    final cash = ref.watch(cashPaymentProvider);
    final String generatedInvoice =
        'INV-${DateTime.now().millisecondsSinceEpoch}';

    int totalQty = cartItems.fold(
      0,
      (previousValue, item) => previousValue + item.qty,
    );

    Widget moneyButton(int value, bool highlight) {
      final cartItems = ref.watch(cartProvider);
      final total = cartItems
          .fold(0.0, (sum, item) => sum + item.price)
          .round();
      return SizedBox(
        width: 130,
        height: 130,
        child: ElevatedButton(
          style: ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(
              highlight ? const Color(0xFFFF7A00) : Colors.white,
            ),
          ),
          onPressed: () {
            HapticFeedback.heavyImpact();
            ref.read(cashPaymentProvider.notifier).state += value;
            ref.read(calculateCashProvider.notifier).state =
                ref.read(cashPaymentProvider) - total;
          },
          child: Text(
            NumberFormat.decimalPattern('id').format(value),
            style: TextStyle(
              overflow: TextOverflow.ellipsis,
              color: highlight ? Colors.white : const Color(0xFFFF7A00),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }

    return Container(
      height: MediaQuery.of(context).size.height * 0.95,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      child: SingleChildScrollView(
        controller: scrollController,
        child: Column(
          children: [
            Container(
              width: 100,
              height: 3,
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 159, 159, 159),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              widget.paymentMethod.name,
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            // const Text(
            //   'Scan QR Code to complete payment',
            //   style: TextStyle(color: Colors.grey, fontSize: 16),
            // ),
            const SizedBox(height: 10),

            // Container(
            //       padding: const EdgeInsets.all(20),
            //       decoration: BoxDecoration(
            //         color: const Color.fromARGB(255, 215, 218, 222),
            //         borderRadius: BorderRadius.circular(32),
            //         boxShadow: [
            //           BoxShadow(
            //             color: Colors.black.withValues(alpha: 0.04),
            //             blurRadius: 20,
            //             offset: const Offset(0, 10),
            //           ),
            //         ],
            //       ),
            //       child: Column(
            //         children: [
            //           ClipRRect(
            //             borderRadius: BorderRadius.circular(24),
            //             child: Image.network(
            //               'https://api.qrserver.com/v1/create-qr-code/?size=400x400&data=restaurant-pos-payment',
            //               width: 260,
            //               height: 260,
            //               fit: BoxFit.cover,
            //             ),
            //           ),
            //           const SizedBox(height: 20),
            //           Container(
            //             padding: const EdgeInsets.symmetric(
            //               horizontal: 18,
            //               vertical: 10,
            //             ),
            //             decoration: BoxDecoration(
            //               color: const Color(0xFFFFF7ED),
            //               borderRadius: BorderRadius.circular(18),
            //             ),
            //             child: const Row(
            //               mainAxisSize: MainAxisSize.min,
            //               children: [
            //                 Icon(Icons.timer_outlined, color: Color(0xFFFF7A00)),
            //                 SizedBox(width: 8),
            //                 Text(
            //                   'Expires in 14:59',
            //                   style: TextStyle(
            //                     color: Color(0xFFFF7A00),
            //                     fontWeight: FontWeight.bold,
            //                   ),
            //                 ),
            //               ],
            //             ),
            //           ),
            //         ],
            //       ),
            //     )
            //     .animate()
            //     .fadeIn(duration: 500.ms)
            //     .scale(begin: const Offset(0.92, 0.92)),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                children: [
                  const PaymentInfoRow(
                    title: 'Merchant',
                    value: 'Soto Mbah Poetri',
                  ),
                  const SizedBox(height: 14),
                  PaymentInfoRow(
                    title: 'Transaction ID',
                    value: generatedInvoice,
                  ),
                  const SizedBox(height: 12),
                  PaymentInfoRow(
                    title: 'Payment Method',
                    value: widget.paymentMethod.name,
                  ),
                  const SizedBox(height: 8),
                  PaymentInfoRow(
                    title: 'Total Items',
                    value: totalQty.toString(),
                  ),
                  const Divider(color: Colors.white24),
                  const SizedBox(height: 20),
                  PaymentInfoRow(
                    title: 'Total Payment',
                    value:
                        'Rp ${NumberFormat.decimalPattern('id').format(total)}',
                    highlight: true,
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1),

            const SizedBox(height: 18),

            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                children: [
                  Text(
                    "KALKULATOR",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // TextField(
                  //   keyboardType: TextInputType.number,
                  //   onChanged: (value) => {
                  //     HapticFeedback.mediumImpact(),
                  //     if (value.length < 2 || value.isEmpty)
                  //       {ref.read(cashPaymentProvider.notifier).state = 0}
                  //     else
                  //       {
                  //         ref.read(cashPaymentProvider.notifier).state =
                  //             int.parse(value),
                  //         ref.read(calculateCashProvider.notifier).state =
                  //             (int.parse(value) - total),
                  //       },
                  //   },
                  //   decoration: InputDecoration(
                  //     hintText: 'Cash...',
                  //     prefixIcon: const Icon(Icons.monetization_on_sharp),
                  //     filled: true,
                  //     fillColor: Colors.white,
                  //     border: OutlineInputBorder(
                  //       borderRadius: BorderRadius.circular(20),
                  //       borderSide: BorderSide.none,
                  //     ),
                  //   ),
                  // ),
                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Cash',
                        style: TextStyle(color: Colors.white70, fontSize: 18),
                      ),

                      // PaymentInfoRow(
                      //   title: 'Cash',
                      //   value:
                      //       'Rp ${NumberFormat.decimalPattern('id').format(ref.watch(cashPaymentProvider))}',
                      //   highlight: true,
                      // ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            'Rp ${NumberFormat.decimalPattern('id').format(ref.watch(cashPaymentProvider))}',
                            style: TextStyle(
                              color: const Color(0xFFFF7A00),
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          if (cash >= total)
                            Row(
                              children: [
                                SizedBox(width: 5),
                                GestureDetector(
                                  child: Icon(
                                    Icons.cancel_rounded,
                                    size: 25,
                                    color: Colors.white,
                                  ),
                                  onTap: () {
                                    HapticFeedback.heavyImpact();
                                    ref
                                            .read(cashPaymentProvider.notifier)
                                            .state =
                                        0;
                                    ref
                                            .read(
                                              calculateCashProvider.notifier,
                                            )
                                            .state =
                                        0;
                                  },
                                ),
                              ],
                            ),
                        ],
                      ),

                      // SizedBox(
                      //   width: 40,
                      //   child: ElevatedButton.icon(
                      //     icon: Icon(Icons.refresh),
                      //     style: ElevatedButton.styleFrom(
                      //       backgroundColor: cash > total
                      //           ? Colors.white
                      //           : const Color(0xFFFF7A00),
                      //       foregroundColor: cash > total
                      //           ? const Color(0xFFFF7A00)
                      //           : Colors.white,
                      //       padding: const EdgeInsets.symmetric(vertical: 14),
                      //       shape: RoundedRectangleBorder(
                      //         borderRadius: BorderRadius.circular(24),
                      //       ),
                      //     ),
                      //     onPressed: () {
                      //       HapticFeedback.mediumImpact();
                      //       ref.read(cashPaymentProvider.notifier).state = 0;
                      //       ref.read(calculateCashProvider.notifier).state = 0;
                      //     },
                      //     label: Text(
                      //       '',
                      //       style: const TextStyle(
                      //         fontSize: 18,
                      //         fontWeight: FontWeight.bold,
                      //       ),
                      //     ),
                      //   ),
                      // ).animate().fadeIn(duration: 700.ms).slideY(begin: 0.15),
                    ],
                  ),

                  const SizedBox(height: 15),

                  PaymentInfoRow(
                    title: 'Kembali',
                    value:
                        'Rp ${NumberFormat.decimalPattern('id').format(ref.watch(cashPaymentProvider) == 0 ? 0 : ref.watch(calculateCashProvider))}',
                    highlight: false,
                  ),

                  const SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: cash > total
                            ? Colors.white
                            : const Color(0xFFFF7A00),
                        foregroundColor: cash > total
                            ? const Color(0xFFFF7A00)
                            : Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      onPressed: () {
                        HapticFeedback.heavyImpact();
                        ref.read(cashPaymentProvider.notifier).state = total;
                        ref.read(calculateCashProvider.notifier).state =
                            ref.read(cashPaymentProvider.notifier).state -
                            total;
                      },
                      label: Text(
                        'UANG PAS',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ).animate().fadeIn(duration: 700.ms).slideY(begin: 0.15),
                  const SizedBox(height: 10),

                  const Divider(color: Colors.white24),

                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 30,
                    runSpacing: 5,
                    children: [
                      moneyButton(1000, false),
                      moneyButton(5000, true),
                      moneyButton(10000, true),
                      moneyButton(20000, false),
                      moneyButton(50000, false),
                      moneyButton(100000, true),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1),

            // const Spacer(),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child:
                  ref.watch(calculateCashProvider) >= 0 &&
                      ref.watch(cashPaymentProvider) >= total
                  ? ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF7A00),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 30),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      onPressed: () async {
                        HapticFeedback.mediumImpact();
                        final tableNum = newOrder.name == 'Dine In'
                            ? newOrder.tableNumber
                            : 0;

                        final tax = 10 / 100;

                        final order = OrdersCompanion.insert(
                          orderTypeId: newOrder.id,
                          invoiceNo: generatedInvoice,
                          grandTotal: total,
                          status: 'PENDING',
                          notes: Value(''),
                          tableId: Value(int.parse(tableNum.toString())),
                          subTotal: 0,
                          tax: total * tax.toInt(),
                          createdAt: DateTime.now(),
                        );

                        await ref
                            .read(orderProvider.notifier)
                            .makeOrder(
                              order: order,
                              items: cartItems,
                              paymentMethod: widget.paymentMethod.name,
                              cash: ref.watch(cashPaymentProvider),
                            );
                        await ref
                            .read(paymentProvider.notifier)
                            .makePaymentNow(
                              paymentMethodId: widget.paymentMethod.id,
                              amount: total,
                              cash: ref.watch(cashPaymentProvider),
                            );

                        // Navigator.pop(context);
                        cartItems.clear();
                        // Reset expand order
                        ref.read(expandCurrentOrder.notifier).state = false;
                        ref.read(newOrderProvider.notifier).resetOrder();

                        final printService = await ref
                            .read(orderRepositoryProvider)
                            .getReceiptData(ref.watch(currentOrderIdProvider));

                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            // builder: (_) => const OrderTypePage(),
                            builder: (_) => ReceiptPage(
                              receiptData: printService,
                              // cash: ref.watch(cashPaymentProvider),
                            ),
                            // SelectPrinterPage(receiptData: printService),
                          ),
                        );
                      },
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: const Text(
                        'CETAK STRUK',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : null,
            ).animate().fadeIn(duration: 700.ms).slideY(begin: 0.15),
          ],
        ),
      ),
    );
  }
}

class PaymentInfoRow extends StatelessWidget {
  final String title;
  final String value;
  final bool highlight;

  const PaymentInfoRow({
    super.key,
    required this.title,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white70,
            fontSize: highlight ? 18 : 15,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: highlight ? const Color(0xFFFF7A00) : Colors.white,
            fontSize: highlight ? 22 : 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class ActionButton extends StatelessWidget {
  final IconData icon;
  final bool dark;
  final VoidCallback? onTap;

  const ActionButton({
    super.key,
    required this.icon,
    required this.dark,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF334155) : const Color(0xFFFF7A00),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

class OfflineService {
  static Future<void> savePendingOrder(Map<String, dynamic> order) async {
    final box = Hive.box('offline_orders');

    final orders = List<Map<String, dynamic>>.from(
      box.get('pending_orders', defaultValue: []),
    );

    orders.add(order);

    await box.put('pending_orders', orders);
  }
}

class PaymentSelectionPage extends ConsumerWidget {
  const PaymentSelectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 1200;
    final isTablet = size.width > 800 && size.width <= 1200;
    final paymentMethods = ref.watch(paymentMethodsProvider);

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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Payment'),
        leading: IconButton(
          onPressed: () {
            ref.read(cashPaymentProvider.notifier).state = 0;
            ref.read(calculateCashProvider.notifier).state = 0;
            HapticFeedback.heavyImpact();
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(50),
        child: GridView.builder(
          itemCount: paymentMethods.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isDesktop || isTablet ? 4 : 2,
            crossAxisSpacing: 30,
            mainAxisSpacing: 30,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            final payment = paymentMethods[index];

            return InkWell(
              borderRadius: BorderRadius.circular(28),
              onTap: () {
                HapticFeedback.heavyImpact();
                ref.read(currentPaymentMethodProvider.notifier).state =
                    payment.name;
                showModalBottomSheet(
                  context: context,
                  isDismissible: true,
                  enableDrag: true,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => QRISPaymentSheet(paymentMethod: payment),
                );
              },

              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 12)],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      getIconMethod(payment.name),
                      size: 54,
                      color: payment.name == 'QRIS'
                          ? Colors.black
                          : payment.name == 'Cash'
                          ? Colors.green
                          : payment.name == 'E-Wallet' ||
                                payment.name == "Shopee Food"
                          ? Color(0xFFFF7A00)
                          : payment.name == 'Debit Card'
                          ? Colors.blue
                          : Colors.green,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      payment.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
