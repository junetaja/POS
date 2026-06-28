import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/providers/database_provider.dart';
import 'package:pos/core/database/repositories/printer_setting_repository.dart';

final printerRepositoryProvider = Provider<PrinterSettingRepository>((ref) {
  return PrinterSettingRepository(ref.read(databaseProvider));
});
