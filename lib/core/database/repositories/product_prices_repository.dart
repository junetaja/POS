import 'package:drift/drift.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/features/products/models/product_prices_model.dart'
    hide ProductPrice;

class ProductPriceRepository {
  final AppDatabase db;

  ProductPriceRepository(this.db);

  Future<List<ProductPrice>> getByProduct(int productId) async {
    return (db.select(
      db.productPrices,
    )..where((p) => p.productId.equals(productId))).get();
  }

  Future<void> savePrice({
    required int productId,
    required int orderTypeId,
    required int price,
  }) async {
    final existing =
        await (db.select(db.productPrices)..where(
              (p) =>
                  p.productId.equals(productId) &
                  p.orderTypeId.equals(orderTypeId),
            ))
            .getSingleOrNull();

    if (existing != null) {
      await (db.update(db.productPrices)
            ..where((p) => p.id.equals(existing.id)))
          .write(ProductPricesCompanion(price: Value(price)));
    } else {
      await db
          .into(db.productPrices)
          .insert(
            ProductPricesCompanion.insert(
              productId: productId,
              orderTypeId: orderTypeId,
              price: price,
            ),
          );
    }
  }

  Future<int> getSellingPrice({
    required int productId,
    required int orderTypeId,
  }) async {
    final specialPrice =
        await (db.select(db.productPrices)..where(
              (p) =>
                  p.productId.equals(productId) &
                  p.orderTypeId.equals(orderTypeId),
            ))
            .getSingleOrNull();

    if (specialPrice != null) {
      return specialPrice.price;
    }

    final product = await (db.select(
      db.products,
    )..where((p) => p.id.equals(productId))).getSingle();

    return product.price.toInt();
  }

  Future<List<ProductWithPrice>> getProductsByOrderType(int orderTypeId) async {
    final query = db.select(db.products).join([
      leftOuterJoin(
        db.productPrices,
        db.productPrices.productId.equalsExp(db.products.id) &
            db.productPrices.orderTypeId.equals(orderTypeId),
      ),
    ]);

    final rows = await query.get();

    return rows.map((row) {
      final product = row.readTable(db.products);

      final priceRow = row.readTableOrNull(db.productPrices);

      return ProductWithPrice(
        product: product,
        // sellingPrice = overridePrice ?? product.price
        sellingPrice: priceRow?.price ?? product.price.toInt(),
      );
    }).toList();
  }
}
