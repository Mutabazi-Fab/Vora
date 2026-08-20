/// Mirrors the driver work-schedule resource (spec §5C.3, §6.5): an
/// availability block for a given landmark zone.
class ScheduleModel {
  final int? id;
  final int driverId;
  final String zoneName;
  final int dayOfWeek; // 1 = Monday ... 7 = Sunday (ISO-8601)
  final String startTime; // "HH:mm"
  final String endTime; // "HH:mm"

  const ScheduleModel({
    this.id,
    required this.driverId,
    required this.zoneName,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      id: (json['id'] as num?)?.toInt(),
      driverId: (json['driverId'] as num).toInt(),
      zoneName: json['zoneName'] as String? ?? '',
      dayOfWeek: (json['dayOfWeek'] as num?)?.toInt() ?? 1,
      startTime: json['startTime'] as String? ?? '08:00',
      endTime: json['endTime'] as String? ?? '17:00',
    );
  }

  Map<String, dynamic> toJson() => {
    'driverId': driverId,
    'zoneName': zoneName,
    'dayOfWeek': dayOfWeek,
    'startTime': startTime,
    'endTime': endTime,
  };
}
