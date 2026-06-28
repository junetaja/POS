import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pos/core/database/app_database.dart';
import 'package:pos/features/settings/pages/select_printer.dart';
import 'package:pos/features/settings/providers/printer_setting_provider.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

class BluetoothPrinterService {
  Future<List<BluetoothInfo>> getDevices() async {
    final devices = await PrintBluetoothThermal.pairedBluetooths;

    debugPrint('Printer ditemukan: ${devices.length}');

    for (final d in devices) {
      debugPrint('${d.name} - ${d.macAdress}');
    }

    return devices;
  }

  Future<bool> connect(String macAddress) async {
    return await PrintBluetoothThermal.connect(macPrinterAddress: macAddress);
  }

  Future<bool> disconnect() async {
    return await PrintBluetoothThermal.disconnect;
  }

  Future<bool> isConnected() async {
    return await PrintBluetoothThermal.connectionStatus;
  }

  Future<bool> autoReconnect(String macAddress) async {
    try {
      return await PrintBluetoothThermal.connect(macPrinterAddress: macAddress);
    } catch (_) {
      return false;
    }
  }
}

final bluetoothPrinterServiceProvider = Provider<BluetoothPrinterService>((
  ref,
) {
  return BluetoothPrinterService();
});

// final printerListProvider = FutureProvider<List<BluetoothInfo>>((ref) async {
//   return ref.read(bluetoothPrinterServiceProvider).getDevices();
// });

final printerListProvider = FutureProvider.autoDispose<List<BluetoothInfo>>((
  ref,
) async {
  return ref.read(bluetoothPrinterServiceProvider).getDevices();
});

final bluetoothPermissionProvider = FutureProvider<void>((ref) async {
  await requestBluetoothPermissions();
});

final printerProvider =
    AsyncNotifierProvider<PrinterSettingNotifier, PrinterSetting?>(
      PrinterSettingNotifier.new,
    );

Future<void> requestBluetoothPermissions() async {
  // Minta izin runtime untuk Android 12+
  Map<Permission, PermissionStatus> statuses = await [
    Permission.bluetooth,
    Permission.bluetoothScan,
    Permission.bluetoothConnect,
    Permission.location, // Tetap sertakan untuk jaga-jaga di Android lama
  ].request();

  if (statuses[Permission.bluetoothConnect]!.isGranted) {
    // Izin diberikan, Anda bisa lanjut hubungkan ke printer
    await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location, // Tetap sertakan untuk jaga-jaga di Android lama
    ].request();
  } else {
    // Izin ditolak, beri tahu user kenapa aplikasi butuh Bluetooth
    await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.location, // Tetap sertakan untuk jaga-jaga di Android lama
    ].request();
  }
}
