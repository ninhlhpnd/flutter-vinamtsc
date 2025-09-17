import 'dart:async';
import 'dart:io';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:get_storage/get_storage.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus_windows/flutter_blue_plus_windows.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:progress_dialog_fork/progress_dialog_fork.dart';
import 'package:testproject/Model/sodocambien.dart';
import 'package:testproject/ultis/listcambien.dart' as globals;

class CustomDialogContent extends StatefulWidget {
  const CustomDialogContent({super.key});

  @override
  _CustomDialogContentState createState() => _CustomDialogContentState();
}

Future<void> openBluetoothSettings() async {
  if (Platform.isAndroid) {
    // Android: Mở màn hình cài đặt Bluetooth
    const androidIntent = 'android.settings.BLUETOOTH_SETTINGS';
    await launch(
        'intent://$androidIntent#Intent;scheme=android;package=com.android.settings;end');
  } else if (Platform.isIOS) {
    // iOS: Mở cài đặt hệ thống (không mở trực tiếp Bluetooth được)
    const url = 'App-Prefs:root=Bluetooth';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      // Nếu không mở được, fallback
      await launch('App-Prefs:');
    }
  } else if (Platform.isWindows) {
    // Windows: Mở Bluetooth settings
    const url = 'ms-settings:bluetooth';
    if (await canLaunch(url)) {
      await launch(url);
    }
  } else {
    print('Hệ điều hành không được hỗ trợ');
  }
}

class _CustomDialogContentState extends State<CustomDialogContent> {
  List<BluetoothDevice> foundDevices = [];
  List<BluetoothDevice> connectedDevices = [];
  StreamSubscription<List<ScanResult>>? subscription;
  late ProgressDialog pr;

// Helper để style tiêu đề từng phần
  Widget sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xFF333333),
      ),
    );
  }

// Helper để style box chứa list
  BoxDecoration sectionBoxDecoration() {
    return BoxDecoration(
      color: const Color(0xFFF5F5F5),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Colors.grey.shade300),
    );
  }

  @override
  Widget build(BuildContext context) {
    var mediaQuery = MediaQuery.of(context);
    return SizedBox(
      height: mediaQuery.size.height * 0.7,
      width: mediaQuery.size.width * 0.55,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Material(
          color: Colors.white,
          child: Column(
            children: [
              // ✅ Header dùng AutoSizeText
              // ✅ Header dùng AutoSizeText + Bluetooth Icon
              Container(
                width: double.infinity,
                color: Color(globals.MyColors.mamau['xanhdatroi']!),
                padding: EdgeInsets.symmetric(
                  vertical: mediaQuery.size.height * 0.01,
                  horizontal: mediaQuery.size.width * 0.015, // padding ngang
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Center(
                      child: AutoSizeText(
                        'Giao Diện Kết Nối Cảm Biến',
                        style: TextStyle(
                          fontSize: mediaQuery.size.width * 0.012,
                          color: Colors.white,
                          fontWeight: FontWeight.normal,
                          decoration: TextDecoration.none,
                        ),
                        maxLines: 1,
                        minFontSize: 12,
                      ),
                    ),
                    Positioned(
                      right: 0,
                      child: IconButton(
                        onPressed: () {
                          openBluetoothSettings();
                        },
                        icon: Icon(
                          Icons.bluetooth,
                          color: Colors.white,
                          size: MediaQuery.of(context).size.width *
                              0.015, // 2% chiều rộng màn hình
                        ),
                        tooltip: 'Tìm thiết bị Bluetooth',
                      ),
                    ),
                  ],
                ),
              ),

              // Nội dung scroll, cũng responsive
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: mediaQuery.size.width * 0.02),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: mediaQuery.size.height * 0.02),
                        AutoSizeText(
                          'Các thiết bị đã kết nối',
                          style: TextStyle(
                            fontSize: mediaQuery.size.width * 0.014,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          minFontSize: 12,
                        ),
                        SizedBox(height: mediaQuery.size.height * 0.01),
                        Container(
                          padding: EdgeInsets.all(mediaQuery.size.width * 0.01),
                          decoration: sectionBoxDecoration(),
                          child: getListViewConnected(),
                        ),
                        SizedBox(height: mediaQuery.size.height * 0.02),
                        AutoSizeText(
                          'Thiết bị xung quanh',
                          style: TextStyle(
                            fontSize: mediaQuery.size.width * 0.014,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          minFontSize: 12,
                        ),
                        SizedBox(height: mediaQuery.size.height * 0.01),
                        Container(
                          padding: EdgeInsets.all(mediaQuery.size.width * 0.01),
                          decoration: sectionBoxDecoration(),
                          child: getListViewDevice(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ✅ Nút responsive
              Container(
                alignment: Alignment.center,
                padding: EdgeInsets.only(
                  top: 30,
                  bottom: mediaQuery.size.height * 0.02,
                ),
                child: SizedBox(
                  height: mediaQuery.size.height * 0.055,
                  child: ElevatedButton(
                    child: AutoSizeText(
                      'Hoàn thành',
                      style: TextStyle(
                        fontSize: mediaQuery.size.width * 0.012,
                      ),
                      maxLines: 1,
                      minFontSize: 10,
                      textAlign: TextAlign.center,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          Color(globals.MyColors.mamau['xanhdatroi']!),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    foundDevices.clear();
    checkConnectedDevices();
    startScan();
  }

  @override
  void dispose() {
    super.dispose();
    subscription?.cancel();
    FlutterBluePlus.stopScan();
  }

  Future<void> startScan() async {
    subscription = FlutterBluePlus.scanResults.listen((results) {
      for (ScanResult result in results) {
        final deviceName = result.device.localName;

        if (deviceName.isNotEmpty &&
            !foundDevices.contains(result.device) &&
            !connectedDevices.contains(result.device) &&
            globals.scanFilter.any((name) => deviceName.contains(name))) {
          if (mounted) {
            setState(() {
              foundDevices.add(result.device);
            });
            print('$deviceName found!');
          }
        }
      }
    });

    // Start scanning
    FlutterBluePlus.startScan(timeout: const Duration(seconds: 10));

    // Stop scanning
    // await Future.delayed(Duration(seconds: 10));
    // await FlutterBluePlus.stopScan();
    // subscription.cancel();
    // startScan();
  }

  ListView getListViewDevice() {
    return ListView.separated(
      scrollDirection: Axis.vertical,
      itemBuilder: (context, position) {
        return getRow(position);
      },
      separatorBuilder: (context, index) {
        return const Divider(
          color: Colors.grey,
          thickness: 1,
          indent: 24,
          endIndent: 24,
        );
      },
      itemCount: foundDevices.length,
      shrinkWrap: true,
    );
  }

  Widget getRow(int index) {
    return _FoundDevice(parent: this, device: foundDevices[index]);
  }

  ListView getListViewConnected() {
    return ListView.separated(
      scrollDirection: Axis.vertical,
      itemBuilder: (context, position) {
        return getRowConnected(position);
      },
      separatorBuilder: (context, index) {
        return const Divider(
          color: Colors.grey,
          thickness: 1,
          indent: 24,
          endIndent: 24,
        );
      },
      itemCount: connectedDevices.length,
      shrinkWrap: true,
    );
  }

  Widget getRowConnected(int index) {
    return _ConnectedDevice(parent: this, device: connectedDevices[index]);
  }

  final Map<String, StreamSubscription<BluetoothConnectionState>>
      _deviceStateSubscriptions = {};

  Future<void> connectBluetooth(BluetoothDevice device) async {
    showProgressdialog();
    try {
      // Connect to the device
      pr.show();
      await device.connect(timeout: const Duration(seconds: 5));
      // Hủy lắng nghe cũ nếu có
      // await _deviceStateSubscriptions[device.remoteId.str]?.cancel();

      // Lắng nghe trạng thái ngắt kết nối
      final subscription =
          device.connectionState.listen((BluetoothConnectionState state) {
        if (state == BluetoothConnectionState.disconnected) {
          print('⚠️ Device ${device.remoteId.str} disconnected');

          if (mounted) {
            setState(() {
              connectedDevices.remove(device);
              globals.SodoCambienList.removeWhere(
                  (sodo) => sodo.bluetoothDevice.remoteId == device.remoteId);
            });
          }

          _deviceStateSubscriptions[device.remoteId.str]?.cancel();
          _deviceStateSubscriptions.remove(device.remoteId.str);
        }
      });
      _deviceStateSubscriptions[device.remoteId.str] = subscription;

      setState(() {
        connectedDevices.add(device);
        foundDevices.remove(device);
        int vitri = device.name.indexOf('-');
        if (vitri > 0) {
          String tencambien = device.name.substring(0, vitri);
          if (globals.cambienMapping.containsKey(tencambien)) {
            List<int> indices = globals.cambienMapping[tencambien]!;
            List<SodoCambien> data = indices.map((i) {
              return SodoCambien(
                bluetoothDevice: device,
                tenCambien: globals.cambiens[i].name,
                donvi: globals.cambiens[i].donvi,
                icon: globals.cambiens[i].icon,
                heso: globals.cambiens[i].heso,
                daido: globals.cambiens[i].daido,
                doPhangiai: globals.cambiens[i].dophangiai,
              );
            }).toList();
            globals.SodoCambienList.addAll(data);
            globals.SodoCambienListHistory.addAll(data);
          } else {
            for (int i = 0; i < globals.cambiens.length; i++) {
              if (tencambien == globals.cambiens[i].id) {
                SodoCambien data = SodoCambien(
                    bluetoothDevice: device,
                    tenCambien: globals.cambiens[i].name,
                    donvi: globals.cambiens[i].donvi,
                    icon: globals.cambiens[i].icon,
                    heso: globals.cambiens[i].heso,
                    daido: globals.cambiens[i].daido,
                    doPhangiai: globals.cambiens[i].dophangiai);
                globals.SodoCambienList.add(data);
                globals.SodoCambienListHistory.add(data);
                break;
              }
            }
          }
        }

      });
      if (globals.historyViewMode.value) {
        globals.clearData.value = true;

        // Chờ 1 giây rồi mới thực hiện dòng dưới
        Future.delayed(Duration(seconds: 1), () {
          globals.historyViewMode.value = false;
        });
      }
      pr.hide();
    } catch (e) {
      // Handle connection errors
      pr.hide();
      print('Error connecting to device: $e');
    }
  }

  Future<void> disconnectBluetooth(BluetoothDevice device) async {
    // StreamSubscription<BluetoothConnectionState>? connectionSubscription;
    try {
      // Connect to the device
      await device.disconnect();
      if (mounted) {
        setState(() {
          connectedDevices.remove(device);
          globals.SodoCambienList.removeWhere((item) => item.bluetoothDevice == device);

        });
        // for (int i = 0; i < globals.SodoCambienList.length; i++) {
        //   if (device == globals.SodoCambienList[i].bluetoothDevice) {
        //     globals.SodoCambienList.removeAt(i);
        //     break;
        //   }
        // }

      }
    } catch (e) {
      // Handle connection errors
      print('Error disconnect to device: $e');
    }
  }

  Future<void> checkConnectedDevices() async {
    List<BluetoothDevice> devices = FlutterBluePlus.connectedDevices;
    setState(() {
      for (var device in devices) {
        if (!connectedDevices.contains(device)) {
          connectedDevices.add(device);
        }
      }
    });
  }

  void showProgressdialog() {
    pr = ProgressDialog(
      context,
      type: ProgressDialogType.Download,
      textDirection: TextDirection.ltr,
      isDismissible: false,
      customBody: Container(
        width:
            MediaQuery.of(context).size.width * 0.3, // 👈 Giảm chiều rộng ở đây
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Connecting...',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );

    pr.style(
      message: '', // Ẩn message mặc định nếu dùng customBody
      backgroundColor: Colors.white,
      elevation: 10.0,
      borderRadius: 10.0,
    );
  }
}

class _FoundDevice extends StatelessWidget {
  const _FoundDevice({
    required this.parent,
    required this.device,
  });

  final _CustomDialogContentState parent;
  final BluetoothDevice device;

  @override
  Widget build(BuildContext context) {
    String? image = 'assets/icons/temp.jpg';
    String? tencambien;
    int index = device.name.indexOf('-');
    if (index > 0) {
      for (var cambien in globals.cambiens) {
        if (device.name.substring(0, index) == cambien.id) {
          image = cambien.icon;
          tencambien = cambien.name;
          break;
        }
      }
    }

    double imageSize = MediaQuery.of(context).size.width * 0.035;
    imageSize =
        imageSize.clamp(20.0, 40.0); // 👈 Giới hạn để ảnh không quá nhỏ/lớn

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      // padding ngoài cùng
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8), // giống ListTile cũ
            child: Image.asset(
              image!,
              width: imageSize,
              height: imageSize,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12), // giống contentPadding của ListTile
          Expanded(
            child: InkWell(
              // 👉 để thay thế onTap ListTile
              onTap: () {
                parent.connectBluetooth(device);
              },
              borderRadius: BorderRadius.circular(4),
              // tùy, để có ripple đẹp hơn
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                // để nội dung chữ không sát nhau
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AutoSizeText(
                      tencambien!,
                      maxLines: 1,
                      minFontSize: 8,
                      maxFontSize: 12,
                      stepGranularity: 1,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        height: 1.0, // 👈 giảm line height
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    AutoSizeText(
                      device.name,
                      maxLines: 1,
                      minFontSize: 6,
                      maxFontSize: 11,
                      stepGranularity: 1,
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.0,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConnectedDevice extends StatelessWidget {
  const _ConnectedDevice({
    required this.parent,
    required this.device,
  });

  final _CustomDialogContentState parent;
  final BluetoothDevice device;

  @override
  Widget build(BuildContext context) {
    String? image = 'assets/icons/temp.jpg';
    String? tencambien;
    int index = device.name.indexOf('-');
    if (index > 0) {
      for (var cambien in globals.cambiens) {
        if (device.name.substring(0, index) == cambien.id) {
          image = cambien.icon;
          tencambien = cambien.name;
          break;
        }
      }
    }
    double imageSize = MediaQuery.of(context).size.width * 0.035;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      // 👈 giảm padding ngoài
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.asset(
              image!,
              width: imageSize,
              height: imageSize,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 8), // 👈 giảm khoảng cách giữa image và text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min, // 👈 không chiếm chiều cao thừa
              children: [
                AutoSizeText(
                  tencambien!,
                  maxLines: 1,
                  minFontSize: 8,
                  maxFontSize: 12,
                  stepGranularity: 1,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.0, // 👈 giảm line height
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                AutoSizeText(
                  device.name,
                  maxLines: 1,
                  minFontSize: 6,
                  maxFontSize: 11,
                  stepGranularity: 1,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.0,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              FontAwesomeIcons.xmark,
              size: 14, // 👈 icon nhỏ gọn
              color: const Color.fromARGB(255, 145, 191, 227),
            ),
            onPressed: () {
              parent.disconnectBluetooth(device);
            },
            padding: EdgeInsets.zero, // 👈 loại bỏ padding mặc định
            constraints:
                const BoxConstraints(), // 👈 không chiếm diện tích thừa
          ),
        ],
      ),
    );
  }
}
