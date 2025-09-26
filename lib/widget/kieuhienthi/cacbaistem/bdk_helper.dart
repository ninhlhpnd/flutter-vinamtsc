import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus_windows/flutter_blue_plus_windows.dart';
import '../../../Model/sodocambien.dart';
import '../../../ultis/listcambien.dart' as globals;

/// Map cổng số D3–D6 sang giá trị số
const Map<String, int> pinMap = {
  "D3": 3,
  "D4": 4,
  "D5": 5,
  "D6": 6,
};

/// Gửi dữ liệu điều khiển tới BDK qua BLE
Future<void> writeDataToBDK(List<int> data) async {
  for (SodoCambien sodocambien in globals.SodoCambienList) {
    BluetoothDevice device = sodocambien.bluetoothDevice;

    // chỉ gửi cho thiết bị có tên bắt đầu bằng "Mlab"
    final name = device.platformName;
    if (!name.startsWith("Mlab")) {
      continue;
    }
    debugPrint('Đang gửi tới: $name');
    List<BluetoothService> services = await device.discoverServices();

    for (BluetoothService service in services) {
      if (globals.serviceUuid.contains(service.uuid.toString())) {
        for (BluetoothCharacteristic characteristic
        in service.characteristics) {
          if (globals.characteristicUuid
              .contains(characteristic.uuid.toString())) {
            try {
              await characteristic.write(data, withoutResponse: true);
              debugPrint("✅ Đã gửi $data tới $name (${characteristic.uuid})");
            } catch (e) {
              debugPrint("❌ Lỗi khi gửi tới $name: $e");
            }
          }
        }
      }
    }
  }
}
