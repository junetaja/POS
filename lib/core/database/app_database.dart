import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pos/core/database/tables/catagories.dart';
import 'package:pos/core/database/tables/ingredients.dart';
import 'package:pos/core/database/tables/order_items.dart';
import 'package:pos/core/database/tables/order_type.dart';
import 'package:pos/core/database/tables/orders.dart';
import 'package:pos/core/database/tables/payment_method.dart';
import 'package:pos/core/database/tables/payments.dart';
import 'package:pos/core/database/tables/printer_setting.dart';
import 'package:pos/core/database/tables/product_prices.dart';
import 'package:pos/core/database/tables/products.dart';
import 'package:pos/core/database/tables/purchase_items.dart';
import 'package:pos/core/database/tables/purchases.dart';
import 'package:pos/core/database/tables/recipe_detail.dart';
import 'package:pos/core/database/tables/recipe_header.dart';
import 'package:pos/core/database/tables/recipes.dart';
import 'package:pos/core/database/tables/roles.dart';
import 'package:pos/core/database/tables/stock_movements.dart';
import 'package:pos/core/database/tables/table_dine.dart';
import 'package:pos/core/database/tables/units.dart';
import 'package:pos/core/database/tables/user_sessions.dart';
import 'package:pos/core/database/tables/users.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Catagories,
    Products,
    ProductPrices,
    Orders,
    OrderType,
    OrderItems,
    TableDine,
    Users,
    UserSessions,
    Roles,
    Payments,
    PaymentMethods,
    Recipes,
    RecipeHeaders,
    RecipeDetails,
    Ingredients,
    Units,
    Purchases,
    PurchaseItems,
    PrinterSettings,
    StockMovements,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async => {
      await m.createAll(),
      await seedCategories(),
      await seedProducts(),
      await seedRoles(),
      await seedUsers(),
      await seedTables(),
      await seedUnit(),
      await seedIngredients(),
      await seedRecipes(),
      await seedOrderType(),
      await seedPaymentMethod(),
      await seedProductPrices(),
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(productPrices);
        await seedProductPrices();
        // await m.addColumn(orderItems, orderItems.discount);
      }

      if (from < 3) {
        addPaymentMethod();
      }

      if (from < 4) {
        await m.addColumn(payments, payments.cash);
      }
    },
  );

  Future<void> seedCategories() async {
    await batch((batch) {
      batch.insertAll(catagories, [
        CatagoriesCompanion.insert(
          createdAt: DateTime.now(),
          name: 'Soto Lamongan',
          description: 'Soto Lamongan dengan kuah autentik khas Mbah Poetri',
        ),
        CatagoriesCompanion.insert(
          createdAt: DateTime.now(),
          name: 'Condiments',
          description: 'Gorengan dan Sate pendamping makanan utama',
        ),
        CatagoriesCompanion.insert(
          createdAt: DateTime.now(),
          name: 'Minuman',
          description: 'Minuman segar pelepas dahaga',
        ),
        CatagoriesCompanion.insert(
          createdAt: DateTime.now(),
          name: 'Snack',
          description: 'Aneka macam jajan pasar',
        ),
      ]);
    });
  }

  Future<void> seedProducts() async {
    await batch((batch) {
      batch.insertAll(products, [
        ProductsCompanion.insert(
          name: 'Soto Campur Negri',
          categoryId: 1,
          description:
              'Soto dengan potongan ayam negri dipadukan dengan kuah autentik khas mbah poetri',
          price: 10000,
          costPrice: 7000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Soto Campur Kampung',
          categoryId: 1,
          description:
              'Soto dengan potongan ayam kampung dipadukan dengan kuah autentik khas mbah poetri',
          price: 18000,
          costPrice: 9000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Soto Istimewa Negri',
          categoryId: 1,
          description:
              'Soto dengan potongan ayam negri dipadukan dengan kuah autentik khas mbah poetri',
          price: 13000,
          costPrice: 7000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Soto Istimewa Kampung',
          categoryId: 1,
          description:
              'Soto dengan potongan ayam negri dipadukan dengan kuah autentik khas mbah poetri',
          price: 20000,
          costPrice: 7000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Nasi',
          categoryId: 1,
          description: 'Nasi Pulen',
          price: 5000,
          costPrice: 3000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Lontong',
          categoryId: 1,
          description: 'Lontong Lembut',
          price: 5000,
          costPrice: 2000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Sate Usus',
          categoryId: 2,
          description: 'Sate usus goreng',
          price: 4000,
          costPrice: 3000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Sate Ati Ampela',
          categoryId: 2,
          description: 'Sate ati dan ampela goreng',
          price: 4000,
          costPrice: 3000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Sate Telur Puyuh',
          categoryId: 2,
          description: 'Sate telur puyuh',
          price: 4000,
          costPrice: 3000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Bacem Tempe',
          categoryId: 2,
          description: 'Baceman Tempe',
          price: 3000,
          costPrice: 2000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Bacem Tahu',
          categoryId: 2,
          description: 'Baceman Tempe',
          price: 3000,
          costPrice: 2000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Sosis Solo',
          categoryId: 2,
          description: 'Sosis Solo',
          price: 3000,
          costPrice: 2000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Bakwan Jagung',
          categoryId: 2,
          description: 'Bakwan Jagung',
          price: 3000,
          costPrice: 2000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Bakwan Sayur',
          categoryId: 2,
          description: 'Bakwan Sayur',
          price: 2000,
          costPrice: 2000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Perkedel',
          categoryId: 2,
          description: 'Perkedel Kentang',
          price: 2000,
          costPrice: 2000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Tempe Mendoan',
          categoryId: 2,
          description: 'Tempe Mendoan',
          price: 2000,
          costPrice: 2000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Kerupuk',
          categoryId: 2,
          description: 'Kerupuk Renyah',
          price: 1000,
          costPrice: 1000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Kopi Hitam',
          categoryId: 3,
          description: 'Kopi Hitam Panas',
          price: 5000,
          costPrice: 3000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Teh Manis Es / Panas',
          categoryId: 3,
          description: 'Teh manis',
          price: 5000,
          costPrice: 3000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Jeruk Peras Es / Panas',
          categoryId: 3,
          description: 'Jeruk peras pilihan',
          price: 8000,
          costPrice: 5000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Air Mineral',
          categoryId: 3,
          description: 'Air Mineral',
          price: 5000,
          costPrice: 3000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Risol Sayur',
          categoryId: 4,
          description: 'Risol isi sayur',
          price: 3000,
          costPrice: 3000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Karamel',
          categoryId: 4,
          description: 'Bolu Karamel',
          price: 3000,
          costPrice: 3000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        ProductsCompanion.insert(
          name: 'Wingko',
          categoryId: 4,
          description: 'Wingko manis dan gurih',
          price: 3000,
          costPrice: 3000,
          isActive: true,
          createdAt: DateTime.now(),
        ),
      ]);
    });
  }

  Future<void> seedRoles() async {
    await batch((batch) {
      batch.insertAll(roles, [
        RolesCompanion.insert(
          createdAt: DateTime.now(),
          name: 'Admin',
          description: 'Super Admin',
        ),
        RolesCompanion.insert(
          createdAt: DateTime.now(),
          name: 'Owner',
          description: 'Owner',
        ),
        RolesCompanion.insert(
          createdAt: DateTime.now(),
          name: 'Cashier',
          description: 'Cashier',
        ),
        RolesCompanion.insert(
          createdAt: DateTime.now(),
          name: 'Kitchen',
          description: 'Kitchen',
        ),
      ]);
    });
  }

  Future<void> seedUsers() async {
    await batch((batch) {
      batch.insertAll(users, [
        UsersCompanion.insert(
          rolesId: 2,
          name: 'Fieda',
          description: 'Yang punya',
          password: 'owner1213',
          mobilePhone: '081911361384',
          isActive: true,
          createdAt: DateTime.now(),
        ),
        UsersCompanion.insert(
          rolesId: 1,
          name: 'Junet',
          description: 'Yang ngoding',
          password: 'admin1213',
          mobilePhone: '081911361348',
          isActive: true,
          createdAt: DateTime.now(),
        ),
        UsersCompanion.insert(
          rolesId: 3,
          name: 'Oma',
          description: 'Yang dagang',
          password: 'kasir01',
          mobilePhone: '081911361384',
          isActive: true,
          createdAt: DateTime.now(),
        ),
      ]);
    });
  }

  Future<void> seedTables() async {
    await batch((batch) {
      batch.insertAll(tableDine, [
        TableDineCompanion.insert(
          name: 'Table 1',
          description: '',
          capatity: 4,
          isActive: false,
          createdAt: DateTime.now(),
        ),
        TableDineCompanion.insert(
          name: 'Table 2',
          description: '',
          capatity: 4,
          isActive: false,
          createdAt: DateTime.now(),
        ),
        TableDineCompanion.insert(
          name: 'Table 3',
          description: '',
          capatity: 4,
          isActive: false,
          createdAt: DateTime.now(),
        ),
        TableDineCompanion.insert(
          name: 'Table 4',
          description: '',
          capatity: 2,
          isActive: false,
          createdAt: DateTime.now(),
        ),
        TableDineCompanion.insert(
          name: 'Table 5',
          description: '',
          capatity: 2,
          isActive: false,
          createdAt: DateTime.now(),
        ),
        TableDineCompanion.insert(
          name: 'Table 6',
          description: '',
          capatity: 2,
          isActive: false,
          createdAt: DateTime.now(),
        ),
      ]);
    });
  }

  Future<void> seedUnit() async {
    await batch((batch) {
      batch.insertAll(units, [
        UnitsCompanion.insert(
          name: 'Kilogram',
          symbol: 'Kg',
          createdAt: DateTime.now(),
        ),
        UnitsCompanion.insert(
          name: 'Gram',
          symbol: 'Gr',
          createdAt: DateTime.now(),
        ),
        UnitsCompanion.insert(
          name: 'Table Spoon',
          symbol: 'TBs',
          createdAt: DateTime.now(),
        ),
        UnitsCompanion.insert(
          name: 'Tea Spoon',
          symbol: 'Ts',
          createdAt: DateTime.now(),
        ),
        UnitsCompanion.insert(
          name: 'Mili Liter',
          symbol: 'ml',
          createdAt: DateTime.now(),
        ),
        UnitsCompanion.insert(
          name: 'Pieces',
          symbol: 'pcs',
          createdAt: DateTime.now(),
        ),
      ]);
    });
  }

  Future<void> seedIngredients() async {
    await batch((batch) {
      batch.insertAll(ingredients, [
        IngredientsCompanion.insert(
          unitId: 2,
          name: 'Ayam Negri',
          currentStock: 1700,
          minimumStock: 200,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        IngredientsCompanion.insert(
          unitId: 2,
          name: 'Ayam Kampung',
          currentStock: 1900,
          minimumStock: 400,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        IngredientsCompanion.insert(
          unitId: 2,
          name: 'Nasi',
          currentStock: 2500,
          minimumStock: 100,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        IngredientsCompanion.insert(
          unitId: 6,
          name: 'Lontong',
          currentStock: 20,
          minimumStock: 3,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        IngredientsCompanion.insert(
          unitId: 2,
          name: 'Sohun',
          currentStock: 300,
          minimumStock: 40,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        IngredientsCompanion.insert(
          unitId: 2,
          name: 'Kol',
          currentStock: 1200,
          minimumStock: 100,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        IngredientsCompanion.insert(
          unitId: 2,
          name: 'Toge',
          currentStock: 500,
          minimumStock: 50,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        IngredientsCompanion.insert(
          unitId: 2,
          name: 'Nipis',
          currentStock: 2000,
          minimumStock: 50,
          isActive: true,
          createdAt: DateTime.now(),
        ),
        IngredientsCompanion.insert(
          unitId: 2,
          name: 'Koya',
          currentStock: 2000,
          minimumStock: 50,
          isActive: true,
          createdAt: DateTime.now(),
        ),
      ]);
    });
  }

  Future<void> seedRecipes() async {
    print('SEED RECIPES =========');
    await batch((batch) {
      batch.insertAll(recipes, [
        RecipesCompanion.insert(
          productId: 1,
          ingredientId: 1,
          quantity: 40,
          createdAt: DateTime.now(),
        ),
        RecipesCompanion.insert(
          productId: 1,
          ingredientId: 3,
          quantity: 10,
          createdAt: DateTime.now(),
        ),
        RecipesCompanion.insert(
          productId: 1,
          ingredientId: 5,
          quantity: 40,
          createdAt: DateTime.now(),
        ),
        RecipesCompanion.insert(
          productId: 1,
          ingredientId: 6,
          quantity: 15,
          createdAt: DateTime.now(),
        ),
        RecipesCompanion.insert(
          productId: 1,
          ingredientId: 7,
          quantity: 15,
          createdAt: DateTime.now(),
        ),
        RecipesCompanion.insert(
          productId: 1,
          ingredientId: 8,
          quantity: 10,
          createdAt: DateTime.now(),
        ),
        RecipesCompanion.insert(
          productId: 1,
          ingredientId: 9,
          quantity: 10,
          createdAt: DateTime.now(),
        ),
      ]);
    });
  }

  Future<void> seedPaymentMethod() async {
    await batch((batch) {
      batch.insertAll(paymentMethods, [
        PaymentMethodsCompanion.insert(
          name: 'QRIS',
          description: '',
          isActive: true,
          createdAt: DateTime.now(),
        ),
        PaymentMethodsCompanion.insert(
          name: 'Cash',
          description: '',
          isActive: true,
          createdAt: DateTime.now(),
        ),
        PaymentMethodsCompanion.insert(
          name: 'Debit Card',
          description: '',
          isActive: true,
          createdAt: DateTime.now(),
        ),
        PaymentMethodsCompanion.insert(
          name: 'E-Wallet',
          description: '',
          isActive: true,
          createdAt: DateTime.now(),
        ),
        PaymentMethodsCompanion.insert(
          name: 'Grab',
          description: '',
          isActive: true,
          createdAt: DateTime.now(),
        ),
        PaymentMethodsCompanion.insert(
          name: 'GoFood',
          description: '',
          isActive: true,
          createdAt: DateTime.now(),
        ),
        PaymentMethodsCompanion.insert(
          name: 'Shopee',
          description: '',
          isActive: true,
          createdAt: DateTime.now(),
        ),
      ]);
    });
  }

  Future<void> seedOrderType() async {
    await batch((batch) {
      batch.insertAll(orderType, [
        OrderTypeCompanion.insert(
          name: 'Dine In',
          description: '',
          isActive: true,
          createdAt: DateTime.now(),
        ),
        OrderTypeCompanion.insert(
          name: 'Take Away',
          description: '',
          isActive: true,
          createdAt: DateTime.now(),
        ),
        OrderTypeCompanion.insert(
          name: 'Grab Food',
          description: '',
          isActive: true,
          createdAt: DateTime.now(),
        ),
        OrderTypeCompanion.insert(
          name: 'Go Food',
          description: '',
          isActive: true,
          createdAt: DateTime.now(),
        ),
        OrderTypeCompanion.insert(
          name: 'Shopee Food',
          description: '',
          isActive: true,
          createdAt: DateTime.now(),
        ),
        OrderTypeCompanion.insert(
          name: 'Dine In',
          description: '',
          isActive: true,
          createdAt: DateTime.now(),
        ),
      ]);
    });
  }

  Future<void> seedProductPrices() async {
    await batch((batch) {
      batch.insertAll(productPrices, [
        ProductPricesCompanion.insert(
          productId: 1,
          orderTypeId: 1,
          price: 10000,
        ),
        ProductPricesCompanion.insert(
          productId: 1,
          orderTypeId: 2,
          price: 10000,
        ),
        ProductPricesCompanion.insert(
          productId: 1,
          orderTypeId: 3,
          price: 12000,
        ),
        ProductPricesCompanion.insert(
          productId: 1,
          orderTypeId: 4,
          price: 12000,
        ),
        ProductPricesCompanion.insert(
          productId: 1,
          orderTypeId: 5,
          price: 12000,
        ),
        ProductPricesCompanion.insert(
          productId: 1,
          orderTypeId: 6,
          price: 10000,
        ),

        ProductPricesCompanion.insert(
          productId: 2,
          orderTypeId: 1,
          price: 18000,
        ),
        ProductPricesCompanion.insert(
          productId: 2,
          orderTypeId: 2,
          price: 18000,
        ),
        ProductPricesCompanion.insert(
          productId: 2,
          orderTypeId: 3,
          price: 20000,
        ),
        ProductPricesCompanion.insert(
          productId: 2,
          orderTypeId: 4,
          price: 20000,
        ),
        ProductPricesCompanion.insert(
          productId: 2,
          orderTypeId: 5,
          price: 20000,
        ),
        ProductPricesCompanion.insert(
          productId: 2,
          orderTypeId: 6,
          price: 18000,
        ),

        ProductPricesCompanion.insert(
          productId: 3,
          orderTypeId: 1,
          price: 13000,
        ),
        ProductPricesCompanion.insert(
          productId: 3,
          orderTypeId: 2,
          price: 13000,
        ),
        ProductPricesCompanion.insert(
          productId: 3,
          orderTypeId: 3,
          price: 15000,
        ),
        ProductPricesCompanion.insert(
          productId: 3,
          orderTypeId: 4,
          price: 15000,
        ),
        ProductPricesCompanion.insert(
          productId: 3,
          orderTypeId: 5,
          price: 15000,
        ),
        ProductPricesCompanion.insert(
          productId: 3,
          orderTypeId: 6,
          price: 13000,
        ),

        ProductPricesCompanion.insert(
          productId: 4,
          orderTypeId: 1,
          price: 20000,
        ),
        ProductPricesCompanion.insert(
          productId: 4,
          orderTypeId: 2,
          price: 20000,
        ),
        ProductPricesCompanion.insert(
          productId: 4,
          orderTypeId: 3,
          price: 22000,
        ),
        ProductPricesCompanion.insert(
          productId: 4,
          orderTypeId: 4,
          price: 22000,
        ),
        ProductPricesCompanion.insert(
          productId: 4,
          orderTypeId: 5,
          price: 22000,
        ),
        ProductPricesCompanion.insert(
          productId: 4,
          orderTypeId: 6,
          price: 10000,
        ),

        ProductPricesCompanion.insert(
          productId: 5,
          orderTypeId: 1,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 5,
          orderTypeId: 2,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 5,
          orderTypeId: 3,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 5,
          orderTypeId: 4,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 5,
          orderTypeId: 5,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 5,
          orderTypeId: 6,
          price: 5000,
        ),

        ProductPricesCompanion.insert(
          productId: 6,
          orderTypeId: 1,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 6,
          orderTypeId: 2,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 6,
          orderTypeId: 3,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 6,
          orderTypeId: 4,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 6,
          orderTypeId: 5,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 6,
          orderTypeId: 6,
          price: 5000,
        ),

        ProductPricesCompanion.insert(
          productId: 7,
          orderTypeId: 1,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 7,
          orderTypeId: 2,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 7,
          orderTypeId: 3,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 7,
          orderTypeId: 4,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 7,
          orderTypeId: 5,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 7,
          orderTypeId: 6,
          price: 4000,
        ),

        ProductPricesCompanion.insert(
          productId: 8,
          orderTypeId: 1,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 8,
          orderTypeId: 2,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 8,
          orderTypeId: 3,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 8,
          orderTypeId: 4,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 8,
          orderTypeId: 5,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 8,
          orderTypeId: 6,
          price: 4000,
        ),

        ProductPricesCompanion.insert(
          productId: 9,
          orderTypeId: 1,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 9,
          orderTypeId: 2,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 9,
          orderTypeId: 3,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 9,
          orderTypeId: 4,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 9,
          orderTypeId: 5,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 9,
          orderTypeId: 6,
          price: 4000,
        ),

        ProductPricesCompanion.insert(
          productId: 10,
          orderTypeId: 1,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 10,
          orderTypeId: 2,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 10,
          orderTypeId: 3,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 10,
          orderTypeId: 4,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 10,
          orderTypeId: 5,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 10,
          orderTypeId: 6,
          price: 3000,
        ),

        ProductPricesCompanion.insert(
          productId: 11,
          orderTypeId: 1,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 11,
          orderTypeId: 2,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 11,
          orderTypeId: 3,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 11,
          orderTypeId: 4,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 11,
          orderTypeId: 5,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 11,
          orderTypeId: 6,
          price: 3000,
        ),

        ProductPricesCompanion.insert(
          productId: 12,
          orderTypeId: 1,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 12,
          orderTypeId: 2,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 12,
          orderTypeId: 3,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 12,
          orderTypeId: 4,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 12,
          orderTypeId: 5,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 12,
          orderTypeId: 6,
          price: 3000,
        ),

        ProductPricesCompanion.insert(
          productId: 13,
          orderTypeId: 1,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 13,
          orderTypeId: 2,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 13,
          orderTypeId: 3,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 13,
          orderTypeId: 4,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 13,
          orderTypeId: 5,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 13,
          orderTypeId: 6,
          price: 3000,
        ),

        ProductPricesCompanion.insert(
          productId: 14,
          orderTypeId: 1,
          price: 2000,
        ),
        ProductPricesCompanion.insert(
          productId: 14,
          orderTypeId: 2,
          price: 2000,
        ),
        ProductPricesCompanion.insert(
          productId: 14,
          orderTypeId: 3,
          price: 2000,
        ),
        ProductPricesCompanion.insert(
          productId: 14,
          orderTypeId: 4,
          price: 2000,
        ),
        ProductPricesCompanion.insert(
          productId: 14,
          orderTypeId: 5,
          price: 2000,
        ),
        ProductPricesCompanion.insert(
          productId: 14,
          orderTypeId: 6,
          price: 2000,
        ),

        ProductPricesCompanion.insert(
          productId: 15,
          orderTypeId: 1,
          price: 2000,
        ),
        ProductPricesCompanion.insert(
          productId: 15,
          orderTypeId: 2,
          price: 2000,
        ),
        ProductPricesCompanion.insert(
          productId: 15,
          orderTypeId: 3,
          price: 2000,
        ),
        ProductPricesCompanion.insert(
          productId: 15,
          orderTypeId: 4,
          price: 2000,
        ),
        ProductPricesCompanion.insert(
          productId: 15,
          orderTypeId: 5,
          price: 2000,
        ),
        ProductPricesCompanion.insert(
          productId: 15,
          orderTypeId: 6,
          price: 2000,
        ),

        ProductPricesCompanion.insert(
          productId: 16,
          orderTypeId: 1,
          price: 2000,
        ),
        ProductPricesCompanion.insert(
          productId: 16,
          orderTypeId: 2,
          price: 2000,
        ),
        ProductPricesCompanion.insert(
          productId: 16,
          orderTypeId: 3,
          price: 2000,
        ),
        ProductPricesCompanion.insert(
          productId: 16,
          orderTypeId: 4,
          price: 2000,
        ),
        ProductPricesCompanion.insert(
          productId: 16,
          orderTypeId: 5,
          price: 2000,
        ),
        ProductPricesCompanion.insert(
          productId: 16,
          orderTypeId: 6,
          price: 2000,
        ),

        ProductPricesCompanion.insert(
          productId: 17,
          orderTypeId: 1,
          price: 1000,
        ),
        ProductPricesCompanion.insert(
          productId: 17,
          orderTypeId: 2,
          price: 1000,
        ),
        ProductPricesCompanion.insert(
          productId: 17,
          orderTypeId: 3,
          price: 1000,
        ),
        ProductPricesCompanion.insert(
          productId: 17,
          orderTypeId: 4,
          price: 1000,
        ),
        ProductPricesCompanion.insert(
          productId: 17,
          orderTypeId: 5,
          price: 1000,
        ),
        ProductPricesCompanion.insert(
          productId: 17,
          orderTypeId: 6,
          price: 1000,
        ),

        ProductPricesCompanion.insert(
          productId: 18,
          orderTypeId: 1,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 18,
          orderTypeId: 2,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 18,
          orderTypeId: 3,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 18,
          orderTypeId: 4,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 18,
          orderTypeId: 5,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 18,
          orderTypeId: 6,
          price: 5000,
        ),

        ProductPricesCompanion.insert(
          productId: 19,
          orderTypeId: 1,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 19,
          orderTypeId: 2,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 19,
          orderTypeId: 3,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 19,
          orderTypeId: 4,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 19,
          orderTypeId: 5,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 19,
          orderTypeId: 6,
          price: 5000,
        ),

        ProductPricesCompanion.insert(
          productId: 20,
          orderTypeId: 1,
          price: 8000,
        ),
        ProductPricesCompanion.insert(
          productId: 20,
          orderTypeId: 2,
          price: 8000,
        ),
        ProductPricesCompanion.insert(
          productId: 20,
          orderTypeId: 3,
          price: 8000,
        ),
        ProductPricesCompanion.insert(
          productId: 20,
          orderTypeId: 4,
          price: 8000,
        ),
        ProductPricesCompanion.insert(
          productId: 20,
          orderTypeId: 5,
          price: 8000,
        ),
        ProductPricesCompanion.insert(
          productId: 20,
          orderTypeId: 6,
          price: 8000,
        ),

        ProductPricesCompanion.insert(
          productId: 21,
          orderTypeId: 1,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 21,
          orderTypeId: 2,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 21,
          orderTypeId: 3,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 21,
          orderTypeId: 4,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 21,
          orderTypeId: 5,
          price: 5000,
        ),
        ProductPricesCompanion.insert(
          productId: 21,
          orderTypeId: 6,
          price: 5000,
        ),

        ProductPricesCompanion.insert(
          productId: 22,
          orderTypeId: 1,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 22,
          orderTypeId: 2,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 22,
          orderTypeId: 3,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 22,
          orderTypeId: 4,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 22,
          orderTypeId: 5,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 22,
          orderTypeId: 6,
          price: 3000,
        ),

        ProductPricesCompanion.insert(
          productId: 23,
          orderTypeId: 1,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 23,
          orderTypeId: 2,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 23,
          orderTypeId: 3,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 23,
          orderTypeId: 4,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 23,
          orderTypeId: 5,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 23,
          orderTypeId: 6,
          price: 3000,
        ),

        ProductPricesCompanion.insert(
          productId: 24,
          orderTypeId: 1,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 24,
          orderTypeId: 2,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 24,
          orderTypeId: 3,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 24,
          orderTypeId: 4,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 24,
          orderTypeId: 5,
          price: 3000,
        ),
        ProductPricesCompanion.insert(
          productId: 24,
          orderTypeId: 6,
          price: 3000,
        ),

        ProductPricesCompanion.insert(
          productId: 25,
          orderTypeId: 1,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 25,
          orderTypeId: 2,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 25,
          orderTypeId: 3,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 25,
          orderTypeId: 4,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 25,
          orderTypeId: 5,
          price: 4000,
        ),
        ProductPricesCompanion.insert(
          productId: 25,
          orderTypeId: 6,
          price: 4000,
        ),
      ]);
    });
  }

  Future<void> addPaymentMethod() async {
    await batch((batch) {
      batch.insertAll(paymentMethods, [
        PaymentMethodsCompanion.insert(
          name: 'Grab Food',
          description: '',
          isActive: true,
          createdAt: DateTime.now(),
        ),
        PaymentMethodsCompanion.insert(
          name: 'Go Food',
          description: '',
          isActive: true,
          createdAt: DateTime.now(),
        ),
        PaymentMethodsCompanion.insert(
          name: 'Shopee Food',
          description: '',
          isActive: true,
          createdAt: DateTime.now(),
        ),
      ]);
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();

    final file = File(p.join(dir.path, 'pos_restaurant.db'));

    return NativeDatabase(file);
  });
}
