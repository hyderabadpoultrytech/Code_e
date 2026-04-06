class Device {
  final String id;
  final int? farmId;
  final String? name;
  final String status;
  final DateTime? lastSeen;

  Device({
    required this.id,
    this.farmId,
    this.name,
    this.status = 'offline',
    this.lastSeen,
  });

  factory Device.fromJson(Map<String, dynamic> json) {
    return Device(
      id: json['id'],
      farmId: json['farm_id'],
      name: json['name'],
      status: json['status'] ?? 'offline',
      lastSeen: json['last_seen'] != null ? DateTime.parse(json['last_seen']) : null,
    );
  }
}
