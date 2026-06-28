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

class UserRepository {
  final AppDatabase db;

  UserRepository(this.db);

  Future<User?> loginDB(String userName, String pass) {
    final query = db.select(db.users);

    query.where(
      (tbl) =>
          tbl.name.equals(userName) &
          tbl.password.equals(pass) &
          tbl.isActive.equals(true),
    );

    return query.getSingleOrNull();
  }
}
