class HealthData {
  final int heartRate;
  final int spo2;
  final bool fallDetected;
  final DateTime timestamp;
  final String status;
  final double lat;
  final double lng;
  final String indoor;
  final String zone;

  HealthData({
    required this.heartRate,
    required this.spo2,
    required this.fallDetected,
    required this.timestamp,
    required this.status,
    this.lat = 0.0,
    this.lng = 0.0,
    this.indoor = 'Unknown',
    this.zone = 'none',
  });

  /// Parse từ Firebase map, key là timestamp millisecond
  factory HealthData.fromMap(Map<dynamic, dynamic> map, String key) {
    final heartRate = _parseInt(map['bpm'] ?? map['heartRate']);
    final spo2      = _parseInt(map['spo2']);
    final fall      = map['fallState'] == true || map['fallState'] == 'true';

    double lat = 0.0, lng = 0.0;
    if (map['gps'] is Map) {
      final gps = Map<dynamic, dynamic>.from(map['gps']);
      lat = _parseDouble(gps['lat']);
      lng = _parseDouble(gps['lng']);
    }

    final ts = DateTime.tryParse(map['datetime']?.toString() ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(
          int.tryParse(key) ?? DateTime.now().millisecondsSinceEpoch,
        );

    return HealthData(
      heartRate:    heartRate,
      spo2:         spo2,
      fallDetected: fall,
      timestamp:    ts,
      status:       getStatus(heartRate),
      lat:          lat,
      lng:          lng,
      indoor:       map['indoor']?.toString() ?? 'Unknown',
      zone:         map['zone']?.toString()   ?? 'none',
    );
  }

  // ─── Helpers ────────────────────────────────────────────────────────────────

  static int _parseInt(dynamic raw) {
    if (raw == null || raw == '--') return 0;
    return int.tryParse(raw.toString()) ?? 0;
  }

  static double _parseDouble(dynamic raw) =>
      double.tryParse(raw?.toString() ?? '0') ?? 0.0;

  /// Single source of truth cho status — dùng chung mọi nơi
  static String getStatus(int hr) {
    if (hr == 0)   return 'Đang chờ dữ liệu...';
    if (hr < 30)   return 'Nguy kịch - Cần cấp cứu ngay';
    if (hr < 40)   return 'Nguy hiểm - Nhịp tim quá thấp';
    if (hr < 60)   return 'Thấp - Cần theo dõi';
    if (hr <= 110) return 'Bình thường';
    if (hr <= 130) return 'Cao - Cần theo dõi';
    return 'Nguy hiểm - Nhịp tim quá cao';
  }

  bool get hasLocation => lat != 0.0 && lng != 0.0;
}
