import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/device.dart';
import '../models/telemetry.dart';

class ApiService {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000/api';
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    } else {
      return 'http://localhost:3000/api';
    }
  }

  Future<List<Device>> getDevices() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/devices'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Device.fromJson(json)).toList();
      }
      throw Exception('Failed to load devices');
    } catch (e) {
      debugPrint('ApiError(getDevices): $e');
      return [];
    }
  }

  Future<List<Telemetry>> getTelemetry(String deviceId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/telemetry/$deviceId'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Telemetry.fromJson(json)).toList();
      }
      throw Exception('Failed to load telemetry');
    } catch (e) {
      debugPrint('ApiError(getTelemetry): $e');
      return [];
    }
  }
}
