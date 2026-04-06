import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/device.dart';
import '../models/telemetry.dart';
import '../services/api_service.dart';

class DashboardProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Device> _devices = [];
  Map<String, List<Telemetry>> _telemetryMap = {};
  Device? _selectedDevice;
  bool _isLoading = true;
  Timer? _refreshTimer;

  List<Device> get devices => _devices;
  Device? get selectedDevice => _selectedDevice;
  List<Telemetry> get currentTelemetry => _selectedDevice != null ? (_telemetryMap[_selectedDevice!.id] ?? []) : [];
  bool get isLoading => _isLoading;

  DashboardProvider() {
    _initData();
    // Poll every 10 seconds to update charts
    _refreshTimer = Timer.periodic(const Duration(seconds: 10), (_) => _refreshTelemetry());
  }

  Future<void> _initData() async {
    _isLoading = true;
    notifyListeners();

    _devices = await _apiService.getDevices();
    if (_devices.isNotEmpty) {
      _selectedDevice = _devices.first;
      await _refreshTelemetry();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _refreshTelemetry() async {
    if (_selectedDevice == null) return;
    
    final data = await _apiService.getTelemetry(_selectedDevice!.id);
    _telemetryMap[_selectedDevice!.id] = data;
    notifyListeners();
  }

  void selectDevice(Device device) {
    if (_selectedDevice?.id != device.id) {
      _selectedDevice = device;
      notifyListeners();
      _refreshTelemetry();
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }
}
