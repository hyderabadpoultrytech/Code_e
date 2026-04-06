import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/device.dart';
import '../models/telemetry.dart';

class ApiService {
  // Use 10.0.2.2 for Android emulator to access localhost, or 127.0.0.1 for iOS
  static final String baseUrl = Platform.isAndroid ? 'http://10.0.2.2:3000/api' : 'http://localhost:3000/api';

  Future<List<Device>> getDevices() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/devices'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Device.fromJson(json)).toList();
      }
      throw Exception('Failed to load devices');
    } catch (e) {
      print('ApiError(getDevices): $e');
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
      print('ApiError(getTelemetry): $e');
      return [];
    }
  }
}
