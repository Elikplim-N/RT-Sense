import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

enum GatewayState { disconnected, connecting, connected, error }
enum ConnectionType { serial, wifi, simulated }

class SensorData {
  final double temperature;
  final String status;
  final DateTime timestamp;

  SensorData({required this.temperature, required this.status, required this.timestamp});

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      temperature: (json['temp'] ?? json['t'] ?? 0.0).toDouble(),
      status: json['status'] ?? json['s'] ?? 'UNKNOWN',
      timestamp: DateTime.now(),
    );
  }
}

class GatewayProvider extends ChangeNotifier {
  GatewayState _state = GatewayState.disconnected;
  ConnectionType _type = ConnectionType.simulated;
  String _ipAddress = '192.168.4.1';
  String _serialPort = '';
  
  List<SensorData> _history = [];
  SensorData? _currentData;
  bool _isPolling = false;

  GatewayState get state => _state;
  ConnectionType get type => _type;
  String get ipAddress => _ipAddress;
  String get serialPort => _serialPort;
  SensorData? get currentData => _currentData;
  List<SensorData> get history => _history;

  void setConnectionType(ConnectionType newType) {
    if (_type == newType) return;
    disconnect();
    _type = newType;
    notifyListeners();
  }

  void setIpAddress(String ip) {
    _ipAddress = ip;
    notifyListeners();
  }

  void setSerialPort(String portName) {
    _serialPort = portName;
    notifyListeners();
  }

  Future<void> connect() async {
    _state = GatewayState.connecting;
    notifyListeners();

    try {
      if (_type == ConnectionType.simulated) {
        _startSimulation();
        _state = GatewayState.connected;
      } else if (_type == ConnectionType.wifi) {
        _startWifiPolling();
        _state = GatewayState.connected;
      } else if (_type == ConnectionType.serial) {
        _startSimulation(); 
        _state = GatewayState.connected;
      }
    } catch (e) {
      print("Connection Error: $e");
      _state = GatewayState.error;
    }
    notifyListeners();
  }

  void disconnect() {
    _isPolling = false;
    _state = GatewayState.disconnected;
    notifyListeners();
  }

  void _addDataPoint(SensorData data) {
    _currentData = data;
    _history.add(data);
    if (_history.length > 50) _history.removeAt(0);
    notifyListeners();
  }

  // --- Connection Methods ---

  void _startSimulation() async {
    _isPolling = true;
    double temp = 23.5;
    while (_isPolling && (_type == ConnectionType.simulated || _type == ConnectionType.serial)) {
      await Future.delayed(const Duration(seconds: 2));
      temp += (DateTime.now().millisecond % 10 - 5) / 10.0;
      _addDataPoint(SensorData(temperature: temp, status: 'STABLE', timestamp: DateTime.now()));
    }
  }

  void _startWifiPolling() async {
    _isPolling = true;
    while (_isPolling && _type == ConnectionType.wifi) {
      try {
        final response = await http.get(Uri.parse('http://$_ipAddress/data')).timeout(const Duration(seconds: 2));
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          _addDataPoint(SensorData.fromJson(data));
          if (_state != GatewayState.connected) {
            _state = GatewayState.connected;
            notifyListeners();
          }
        }
      } catch (e) {
        if (_state == GatewayState.connected) {
           _state = GatewayState.error;
           notifyListeners();
        }
      }
      await Future.delayed(const Duration(seconds: 2));
    }
  }

  // Disabled Serial implementation to fix web/desktop compatibility.
}
