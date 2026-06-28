import 'package:drift/drift.dart';
import 'package:pos/core/database/tables/ingredients.dart';
import 'package:pos/core/database/tables/users.dart';

class StockMovements extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get ingredientId => integer().references(Ingredients, #id)();

  TextColumn get movementType => text()();
  // PURCHASE
  // SALE
  // ADJUSTMENT
  // WASTE
  // RETURN

  IntColumn get referenceId => integer().nullable()();

  RealColumn get quantity => real()();

  RealColumn get beforeStock => real()();

  RealColumn get afterStock => real()();

  TextColumn get notes => text().nullable()();

  IntColumn get createdBy => integer().references(Users, #id)();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

enum StockMovementType { purchase, sale, adjustment, waste, returnStock }

extension StockMovementTypeX on StockMovementType {
  String get value {
    switch (this) {
      case StockMovementType.purchase:
        return 'PURCHASE';

      case StockMovementType.sale:
        return 'SALE';

      case StockMovementType.adjustment:
        return 'ADJUSTMENT';

      case StockMovementType.waste:
        return 'WASTE';

      case StockMovementType.returnStock:
        return 'RETURN';
    }
  }
}
