class Telemetry {
  final DateTime time;
  final String deviceId;
  final double temperature;
  final double humidity;
  final double ammoniaPpm;
  final int waterFlowCount;
  final double audioRms;

  Telemetry({
    required this.time,
    required this.deviceId,
    required this.temperature,
    required this.humidity,
    required this.ammoniaPpm,
    required this.waterFlowCount,
    required this.audioRms,
  });

  factory Telemetry.fromJson(Map<String, dynamic> json) {
    return Telemetry(
      time: DateTime.parse(json['time']),
      deviceId: json['device_id'],
      temperature: (json['temperature'] ?? 0).toDouble(),
      humidity: (json['humidity'] ?? 0).toDouble(),
      ammoniaPpm: (json['ammonia_ppm'] ?? 0).toDouble(),
      waterFlowCount: json['water_flow_count'] ?? 0,
      audioRms: (json['audio_rms'] ?? 0).toDouble(),
    );
  }
}
