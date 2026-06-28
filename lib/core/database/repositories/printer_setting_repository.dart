import 'package:pos/core/database/app_database.dart';

// Repository bertugas:
//
// CRUD
// Query
// Join
// Filter
// Sync API
// Business Rule

class PrinterSettingRepository {
  final AppDatabase db;

  PrinterSettingRepository(this.db);

  Future<PrinterSetting?> getSavedPrinter() async {
    return await db.select(db.printerSettings).getSingleOrNull();
  }

  // Future<void> savePrinter({
  //   required String printerName,
  //   required String macAddress,
  // }) async {
  //   await db
  //       .into(db.printerSettings)
  //       .insertOnConflictUpdate(
  //         PrinterSettingsCompanion.insert(
  //           printerName: printerName,
  //           macAddress: macAddress,
  //           connectedAt: DateTime.now(),
  //         ),
  //       );
  // }

  Future<void> savePrinter({
    required String printerName,
    required String macAddress,
  }) async {
    await db.delete(db.printerSettings).go();
    print("SAVEE PRINTER $printerName");
    print(
      await db
          .into(db.printerSettings)
          .insert(
            PrinterSettingsCompanion.insert(
              printerName: printerName,
              macAddress: macAddress,
              connectedAt: DateTime.now(),
            ),
          ),
    );
  }

  Future<void> deletePrinter() async {
    await db.delete(db.printerSettings).go();
  }
}
