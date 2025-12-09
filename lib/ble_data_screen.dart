import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BleDataScreen extends StatefulWidget {
  final BluetoothDevice device;

  const BleDataScreen({super.key, required this.device});

  @override
  State<BleDataScreen> createState() => _BleDataScreenState();
}

class _BleDataScreenState extends State<BleDataScreen> {
  BluetoothCharacteristic? notifyCharacteristic;
  StreamSubscription<List<int>>? _subscription;
  StreamSubscription<BluetoothAdapterState>? _adapterSubscription;
  StreamSubscription<BluetoothConnectionState>? _connectionSubscription;
  String reps = "--";
  String heartRate = "--";
  String temperature = "--";
  String spo2 = "--";
  bool isLoading = true;
  String? errorMessage;
  bool isConnected = false;

  @override
  void initState() {
    super.initState();
    connectAndDiscover();
  }

  Future<void> connectAndDiscover() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
      // Check if Bluetooth is on
      var adapterState = await FlutterBluePlus.adapterState.first;
      if (adapterState != BluetoothAdapterState.on) {
        throw Exception("Bluetooth is not enabled");
      }

      // Connect to device if not already connected
      var connectionState = await widget.device.connectionState.first;
      if (connectionState != BluetoothConnectionState.connected) {
        await widget.device.connect(timeout: const Duration(seconds: 10));
        print("Connected to ${widget.device.platformName}");
      }

      setState(() => isConnected = true);

      // Monitor connection state
      widget.device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected) {
          setState(() {
            isConnected = false;
            errorMessage = "Device disconnected";
            isLoading = false;
          });
        }
      });

      // Connect to device if not already connected
      if (widget.device.connectionState != BluetoothConnectionState.connected) {
        await widget.device.connect(timeout: const Duration(seconds: 10));
        print("Connected to ${widget.device.platformName}");
      }
      setState(() => isConnected = true);

      // Monitor device connection state (fixed: use device.connectionState)
      _connectionSubscription = widget.device.connectionState.listen((state) {
        print("Connection state changed to: $state");
        if (state == BluetoothConnectionState.disconnected) {
          setState(() {
            isConnected = false;
            errorMessage = "Device disconnected";
            isLoading = false;
          });
        } else if (state == BluetoothConnectionState.connected) {
          setState(() => isConnected = true);
        }
      });

      // Discover services with timeout
      List<BluetoothService> services = await widget.device
          .discoverServices()
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw Exception("Service discovery timeout"),
          );

      print("Discovered ${services.length} services");

      // Find notify characteristics (customize UUIDs if known)
      // Example standard UUIDs: Heart Rate Service = "180d", Characteristic = "2a37"
      // For custom dumbbell data, use your device's UUIDs
      for (var service in services) {
        print("Service UUID: ${service.uuid}");
        for (var characteristic in service.characteristics) {
          print(
            "  Characteristic UUID: ${characteristic.uuid}, Notify: ${characteristic.properties.notify}",
          );
          if (characteristic.properties.notify) {
            // Optional: Filter by specific UUID, e.g.,
            // if (characteristic.uuid.toString().toLowerCase() == "your-data-uuid") {
            await characteristic.setNotifyValue(true);
            print("Enabled notifications for ${characteristic.uuid}");
            notifyCharacteristic = characteristic;

            // Listen to value stream for live notifications
            _subscription = characteristic.value.listen((value) {
              if (value.isNotEmpty) {
                print(
                  "Received data: ${value.map((b) => b.toRadixString(16)).join(' ')}",
                ); // Hex for debugging
                parseSensorData(value);
              }
            });

            setState(() => isLoading = false);
            return; // Found one, proceed (or continue for multiple if needed)
            // }
          }
        }
      }

      if (notifyCharacteristic == null) {
        throw Exception(
          "No notify characteristic found. Check device services.",
        );
      }
    } catch (e) {
      print("Error in connectAndDiscover: $e");
      setState(() {
        isLoading = false;
        errorMessage = "Error: $e";
      });
    }
  }

  void parseSensorData(List<int> value) {
    try {
      String data = utf8.decode(value).trim();
      print("Parsed string: $data");

      // Split by whitespace or newline since data seems line-separated
      var lines = data.split(RegExp(r'\s+'));

      for (var line in lines) {
        line = line.trim();
        if (line.isEmpty) continue;

        if (line.contains('/')) {
          var parts = line.split('/');
          if (parts.length == 2) {
            var key = parts[0];
            var val = parts[1];

            switch (key) {
              case 'VA':
                // Use as needed: vertical angle
                print("Vertical Angle: $val");
                break;
              case 'HA':
                // horizontal angle
                print("Horizontal Angle: $val");
                break;
              case 'C':
                reps = val; // count repititions
                break;
              case 'H':
                heartRate = val; // heart rate
                break;
              case 'O':
                spo2 = val; // oxygen level
                break;
              case 'T':
                temperature = val; // temperature
                break;
              case 'B':
                // battery percentage
                print("Battery %: $val");
                break;
              default:
                print("Unhandled key: $key with value: $val");
            }
          }
        } else {
          // Handle keys without values
          if (line == 'BAD') {
            print("Bad form detected");
            // Set variable or alert UI as needed
          }
        }
      }

      setState(() {}); // Update UI with new values
    } catch (e) {
      print(
        "Error parsing data: $e (Raw: ${value.map((b) => b.toRadixString(16)).join(' ')})",
      );
    }
  }

  Future<void> disconnect() async {
    await notifyCharacteristic?.setNotifyValue(false);
    _subscription?.cancel();
    _adapterSubscription?.cancel();
    _connectionSubscription?.cancel();
    await widget.device.disconnect();
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _adapterSubscription?.cancel();
    _connectionSubscription?.cancel();
    notifyCharacteristic?.setNotifyValue(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.device.platformName} - Live Data"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: isConnected ? connectAndDiscover : null,
          ),
          IconButton(
            icon: const Icon(Icons.bluetooth_disabled),
            onPressed: isConnected ? disconnect : null,
          ),
        ],
      ),
      body:
          isLoading
              ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text("Connecting and discovering services..."),
                  ],
                ),
              )
              : errorMessage != null
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(errorMessage!),
                    ElevatedButton(
                      onPressed: connectAndDiscover,
                      child: const Text("Retry"),
                    ),
                  ],
                ),
              )
              : Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!isConnected) ...[
                      const Icon(
                        Icons.bluetooth_disabled,
                        size: 64,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Not Connected",
                        style: TextStyle(fontSize: 18, color: Colors.red),
                      ),
                      ElevatedButton(
                        onPressed: connectAndDiscover,
                        child: const Text("Reconnect"),
                      ),
                      const SizedBox(height: 32),
                    ],
                    buildCard("🏋 Reps", reps),
                    buildCard("❤ Heart Rate (BPM)", heartRate),
                    buildCard("🌡 Temperature (°C)", temperature),
                    buildCard("🩸 SpO₂ (%)", spo2),
                  ],
                ),
              ),
    );
  }

  Widget buildCard(String title, String value) {
    return Card(
      elevation: 6,
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurpleAccent, Colors.blueAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
