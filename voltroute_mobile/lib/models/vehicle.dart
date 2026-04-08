class Vehicle {
  final String id;
  final String vehicleName;
  final String type;
  final double batteryCapacity;
  final double efficiencyKmPerKwh;
  final double fullRangeKm;
  final String connectorType;
  final String createdAt;

  const Vehicle({
    required this.id,
    required this.vehicleName,
    required this.type,
    required this.batteryCapacity,
    required this.efficiencyKmPerKwh,
    required this.fullRangeKm,
    required this.connectorType,
    required this.createdAt,
  });

  factory Vehicle.fromMap(Map<dynamic, dynamic> map) => Vehicle(
    id: map['id']?.toString() ?? '',
    vehicleName: map['vehicleName']?.toString() ?? map['name']?.toString() ?? '',
    type: map['type']?.toString() ?? '',
    batteryCapacity: (map['batteryCapacity'] as num?)?.toDouble() ?? 0,
    efficiencyKmPerKwh: (map['efficiencyKmPerKwh'] as num?)?.toDouble() ?? 0,
    fullRangeKm: (map['fullRangeKm'] as num?)?.toDouble() ?? 0,
    connectorType: map['connectorType']?.toString() ?? '',
    createdAt: map['createdAt']?.toString() ?? '',
  );

  factory Vehicle.fromPreset(Map<String, dynamic> preset) => Vehicle(
    id: 'preset_${preset['name']}',
    vehicleName: preset['name'] as String,
    type: preset['type'] as String,
    batteryCapacity: (preset['batteryCapacity'] as num).toDouble(),
    efficiencyKmPerKwh: (preset['efficiencyKmPerKwh'] as num).toDouble(),
    fullRangeKm: (preset['fullRangeKm'] as num).toDouble(),
    connectorType: preset['connectorType'] as String,
    createdAt: DateTime.now().toIso8601String(),
  );

  Map<String, dynamic> toMap() => {
    'id': id, 'vehicleName': vehicleName, 'type': type,
    'batteryCapacity': batteryCapacity, 'efficiencyKmPerKwh': efficiencyKmPerKwh,
    'fullRangeKm': fullRangeKm, 'connectorType': connectorType, 'createdAt': createdAt,
  };
}
