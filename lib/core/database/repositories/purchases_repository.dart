import 'package:drift/drift.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/core/database/repositories/stock_movement_repository.dart';
import 'package:pos/features/purchases/models/purchases_model.dart';

class PurchasingRepository {
  final AppDatabase db;
  final StockMovementRepository stockRepository;

  PurchasingRepository(this.db, this.stockRepository);

  Future<int> createPurchase({
    required String invoiceNo,
    required int createdBy,
    required List<PurchaseDetailInput> items,
  }) async {
    return await db.transaction(() async {
      final total = items.fold<int>(
        0,
        (sum, item) => sum + (item.qty * item.price),
      );

      final purchaseId = await db
          .into(db.purchases)
          .insert(
            PurchasesCompanion.insert(
              invoiceNo: invoiceNo,
              purchaseDate: DateTime.now(),
              status: 'RECEIVED',
              totalAmount: total,
              createdBy: createdBy,
              createdAt: DateTime.now(),
            ),
          );

      for (final item in items) {
        await db
            .into(db.purchaseItems)
            .insert(
              PurchaseItemsCompanion.insert(
                purchaseId: purchaseId,
                ingredientId: item.ingredientId,
                quantity: item.qty,
                unitPrice: item.price,
                subTotal: item.qty * item.price,
              ),
            );
      }

      await stockRepository.receivePurchase(purchaseId);

      // await (db.update(db.ingredients)
      //       ..where((i) => i.id.equals(item.ingredientId)))
      //     .write(IngredientsCompanion(lastUnitCost: Value(item.unitPrice)));

      return purchaseId;
    });
  }
}
