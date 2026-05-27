import 'dart:convert';
import 'dart:math' as math;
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
  
  final List<SensorData> _history = [];
  SensorData? _currentData;
  bool _isPolling = false;
  // Incremented every time we (re)connect or disconnect so that any
  // previously running loop can detect it is stale and exit. Without this,
  // tapping CONNECT/RECONNECT while already polling spawns a duplicate loop.
  int _pollGeneration = 0;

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
    // Stop any loop that may already be running so we never run two at once.
    _isPolling = false;
    _pollGeneration++;
    final int generation = _pollGeneration;

    _state = GatewayState.connecting;
    notifyListeners();

    _isPolling = true;
    if (_type == ConnectionType.wifi) {
      // Stay in "connecting" until the first successful poll confirms the
      // gateway is actually reachable.
      _startWifiPolling(generation);
    } else {
      // Simulated and (currently stubbed) serial both use the simulator.
      _startSimulation(generation);
      _state = GatewayState.connected;
      notifyListeners();
    }
  }

  void disconnect() {
    _isPolling = false;
    _pollGeneration++;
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

  void _startSimulation(int generation) async {
    final random = math.Random();
    double temp = 23.5;
    while (_isPolling && generation == _pollGeneration) {
      await Future.delayed(const Duration(seconds: 2));
      if (!_isPolling || generation != _pollGeneration) return;
      // Small zero-mean random walk kept within a plausible room range.
      temp = (temp + (random.nextDouble() - 0.5)).clamp(0.0, 50.0);
      _addDataPoint(SensorData(temperature: temp, status: 'STABLE', timestamp: DateTime.now()));
    }
  }

  void _startWifiPolling(int generation) async {
    while (_isPolling && generation == _pollGeneration) {
      try {
        final response = await http.get(Uri.parse('http://$_ipAddress/data')).timeout(const Duration(seconds: 2));
        if (!_isPolling || generation != _pollGeneration) return;
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          _addDataPoint(SensorData.fromJson(data));
          if (_state != GatewayState.connected) {
            _state = GatewayState.connected;
            notifyListeners();
          }
        }
      } catch (e) {
        if (generation != _pollGeneration) return;
        if (_state != GatewayState.error) {
          _state = GatewayState.error;
          notifyListeners();
        }
      }
      await Future.delayed(const Duration(seconds: 2));
    }
  }

  // Disabled Serial implementation to fix web/desktop compatibility.
}
