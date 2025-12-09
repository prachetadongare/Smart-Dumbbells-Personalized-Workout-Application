import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'ble_data_screen.dart';

class BleController extends GetxController {
  FlutterBluePlus ble = FlutterBluePlus();

  // Function to scan nearby BLE devices
  Future scanDevices() async {
    // Request necessary permissions
    if (await Permission.bluetoothScan.request().isGranted &&
        await Permission.bluetoothConnect.request().isGranted) {
      // Check if Bluetooth is ON
      if (await FlutterBluePlus.isOn) {
        // Start scanning
        FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));

        // Log discovered devices
        FlutterBluePlus.scanResults.listen((results) {
          for (ScanResult r in results) {
            print(
              "Device found: ${r.device.platformName} "
              "(${r.device.remoteId}) RSSI: ${r.rssi}",
            );
          }
        });

        // Stop scan after timeout
        Future.delayed(const Duration(seconds: 15), () {
          FlutterBluePlus.stopScan();
        });
      } else {
        // Show dialog if Bluetooth is OFF
        Get.dialog(
          AlertDialog(
            title: const Text("Bluetooth is OFF"),
            content: const Text("Please turn on Bluetooth to scan devices."),
            actions: [
              TextButton(
                onPressed: () {
                  Get.back();
                },
                child: const Text("OK"),
              ),
            ],
          ),
        );
      }
    }
  }

  // Function to connect to BLE device
  Future<void> connectToDevice(BluetoothDevice device) async {
    try {
      print("🔗 Connecting to ${device.platformName}...");
      await device.connect(timeout: const Duration(seconds: 15));

      // Listen to connection state
      device.connectionState.listen((state) async {
        if (state == BluetoothConnectionState.connected) {
          print("✅ Device connected: ${device.platformName}");

          // Discover all available services
          List<BluetoothService> services = await device.discoverServices();
          print("🧩 Discovered ${services.length} services");

          for (var service in services) {
            print("➡️ Service UUID: ${service.uuid}");

            // Match your target service
            if (service.uuid.toString().toLowerCase() ==
                "12345678-1234-1234-1234-123456789abc") {
              print("🎯 Target service found!");

              for (var characteristic in service.characteristics) {
                print("🔹 Characteristic UUID: ${characteristic.uuid}");

                // READ/NOTIFY characteristic
                if (characteristic.uuid.toString().toLowerCase() ==
                    "abcd1234-abcd-1234-abcd-123456789abc") {
                  print("📡 Enabling notifications...");

                  await characteristic.setNotifyValue(true);
                  characteristic.lastValueStream.listen((value) {
                    print("📥 Received data: $value");
                    // TODO: you can update state or send this to BleDataScreen
                  });
                }

                // WRITE characteristic (example UUID — replace if needed)
                if (characteristic.uuid.toString().toLowerCase() ==
                    "abcd5678-abcd-1234-abcd-123456789abc") {
                  print("✍️ Write characteristic found!");

                  // Example write operation
                  List<int> dataToSend = [0x01, 0x02, 0x03];
                  await characteristic.write(dataToSend, withoutResponse: true);
                  print("✅ Data written: $dataToSend");
                }
              }
            }
          }

          // Navigate only after successful connection & setup
          if (Get.isRegistered<BleController>()) {
            Get.to(() => BleDataScreen(device: device));
          } else {
            print("⚠️ GetX controller not found, check GetMaterialApp setup.");
          }
        } else if (state == BluetoothConnectionState.disconnected) {
          print("❌ Device disconnected");
        }
      });
    } catch (e) {
      print("⚠️ Connection error: $e");
    }
  }

  // Stream of scan results
  Stream<List<ScanResult>> get scanResults => FlutterBluePlus.scanResults;
}
