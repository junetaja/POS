import 'dart:ffi';

import 'package:drift/drift.dart';
import 'package:pos/core/database/app_database.dart';

// Repository bertugas:
//
// CRUD
// Query
// Join
// Filter
// Sync API
// Business Rule

class ProductRepository {
  final AppDatabase db;

  ProductRepository(this.db);

  Future<List<Product>> getAllProducts() {
    return db.select(db.products).get();
  }

  Future<void> saveProduct(ProductsCompanion product) async {
    await db.into(db.products).insert(product);
  }

  Future<void> saveOrUpdateProductPrices({
    int? productId,
    required ProductsCompanion product,
    required List<ProductPrice> prices,
  }) async {
    productId = await db.transaction(() async {
      late final int id;

      if (productId == null) {
        id = await db.into(db.products).insert(product);
      } else {
        id = productId;

        await (db.update(db.products)..where((tbl) => tbl.id.equals(id))).write(
          product,
          // ProductsCompanion(
          //   name: Value(product.name),
          //   categoryId: Value(product.categoryId),
          //   description: Value(product.description),
          //   price: Value(product.price),
          //   costPrice: Value(product.costPrice),
          // ),
        );
      }

      await (db.delete(
        db.productPrices,
      )..where((tbl) => tbl.productId.equals(id))).go();

      await db.batch((batch) {
        batch.insertAll(
          db.productPrices,
          prices.map((item) {
            return ProductPricesCompanion.insert(
              productId: id,
              orderTypeId: item.orderTypeId,
              price: item.price,
            );
          }).toList(),
        );
      });
      return id;
    });
  }

  Future<void> deleteProduct(int productId) async {
    // await (db.delete(db.products)..where((i) => i.id.equals(productId))).go();
    try {
      final deletedRows = await (db.delete(
        db.products,
      )..where((i) => i.id.equals(productId))).go();

      if (deletedRows == 0) {
        print("Debug: Tidak ada produk ditemukan dengan ID $productId");
      } else {
        print("Debug: Berhasil menghapus $deletedRows baris");
      }
    } catch (e) {
      print("Error saat menghapus produk: $e");
      // Di sini Anda akan melihat error seperti: "FOREIGN KEY constraint failed"
    }
  }

  Future<List<Catagory>> getAllCatagories() {
    return db.select(db.catagories).get();
  }

  Future<List<Product>> getProductsByCategoryId(Int categoryId) {
    final query = db.select(db.products);

    query.where(
      (tbl) =>
          tbl.categoryId.equals(categoryId as int) & tbl.isActive.equals(true),
    );

    return query.get();
  }
}
