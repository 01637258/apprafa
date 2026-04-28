import 'dart:async';
import 'dart:convert';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../models/ecg_data.dart';

class BleService {
  static const _serviceUuid = "12345678-1234-1234-1234-123456789012";
  static const _characteristicUuid = "abcdefab-cdef-abcd-efab-cdefabcdefab";

  BluetoothDevice? _device;
  BluetoothCharacteristic? _char;

  final _dataController = StreamController<EcgData>.broadcast();
  final _stateController = StreamController<String>.broadcast();

  Stream<EcgData> get dataStream => _dataController.stream;
  Stream<String> get stateStream => _stateController.stream;

  // Escanear y conectar
  Future<void> connect() async {
    _stateController.add('Escaneando...');

    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 8));

    FlutterBluePlus.scanResults.listen((results) async {
      for (ScanResult r in results) {
        if (r.device.platformName == 'ECG_Monitor') {
          await FlutterBluePlus.stopScan();
          _device = r.device;
          _stateController.add('Conectando...');

          await _device!.connect(autoConnect: false);
          _stateController.add('Conectado ✓');
          await _discoverServices();
          break;
        }
      }
    });
  }

  Future<void> _discoverServices() async {
    List<BluetoothService> services = await _device!.discoverServices();
    for (var s in services) {
      if (s.uuid.toString().toLowerCase() == _serviceUuid.toLowerCase()) {
        for (var c in s.characteristics) {
          if (c.uuid.toString().toLowerCase() ==
              _characteristicUuid.toLowerCase()) {
            _char = c;
            await c.setNotifyValue(true);
            c.lastValueStream.listen(_onData);
          }
        }
      }
    }
  }

  void _onData(List<int> rawBytes) {
    try {
      final json = jsonDecode(utf8.decode(rawBytes)) as Map<String, dynamic>;
      _dataController.add(EcgData.fromJson(json));
    } catch (_) {}
  }

  Future<void> disconnect() async {
    await _char?.setNotifyValue(false);
    await _device?.disconnect();
    _stateController.add('Desconectado');
  }

  void dispose() {
    _dataController.close();
    _stateController.close();
  }
}
