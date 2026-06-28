import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/core/database/providers/printer_setting_repository_provider.dart';
import 'package:pos/core/database/repositories/printer_setting_repository.dart';
import 'package:pos/core/services/bluetooth_printer_service.dart';

// class PrinterSettingNotifier extends AsyncNotifier<PrinterSetting?> {
//   late final PrinterSettingRepository _repository;

class PrinterSettingNotifier extends AsyncNotifier<PrinterSetting?> {
  PrinterSettingRepository get _repository =>
      ref.read(printerRepositoryProvider);

  @override
  Future<PrinterSetting?> build() async {
    return await _repository.getSavedPrinter();
  }

  Future<void> savePrinter({
    required String printerName,
    required String macAddress,
  }) async {
    state = const AsyncLoading();

    try {
      await _repository.savePrinter(
        printerName: printerName,
        macAddress: macAddress,
      );

      final printer = await _repository.getSavedPrinter();

      state = AsyncData(printer);
    } catch (e, st) {
      state = AsyncError(e, st);

      rethrow;
    }
  }

  Future<void> removePrinter() async {
    state = const AsyncLoading();
    try {
      await _repository.deletePrinter();
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<bool> autoReconnect() async {
    try {
      debugPrint('COBA RECONNECT AUTO');

      final printer = await _repository.getSavedPrinter();

      if (printer == null) {
        debugPrint('Tidak ada printer tersimpan');
        return false;
      }

      final connected = await ref
          .read(bluetoothPrinterServiceProvider)
          .connect(printer.macAddress);

      debugPrint('Auto reconnect result = $connected');
      ref.read(printerConnectionProvider.notifier).state = connected;

      return connected;
    } catch (e, st) {
      debugPrint('Auto reconnect error: $e');
      debugPrintStack(stackTrace: st);

      return false;
    }
  }

  //   Future<bool> autoReconnect() async {
  //     final savedPrinter = await _repository.getSavedPrinter();

  //     if (savedPrinter == null) {
  //       return false;
  //     }

  //     final connected = await ref
  //         .read(bluetoothPrinterServiceProvider)
  //         .autoReconnect(savedPrinter.macAddress);
  //     print('UPDATE CONNECTED DEVICE ${savedPrinter.macAddress} ==> $connected');
  //     ref.read(printerConnectionProvider.notifier).state = connected;

  //     return connected;
  //   }
}

final printerConnectionProvider = StateProvider<bool>((ref) => false);
