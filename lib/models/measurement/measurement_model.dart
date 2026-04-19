// payroll/measurement/measurement_model.dart
class MeasurementListModel {
  final String message;
  final List<Measurement> data;

  MeasurementListModel({required this.message, required this.data});

  factory MeasurementListModel.fromJson(Map<String, dynamic> json) {
    return MeasurementListModel(
      message: json['message'] ?? '',
      data: (json['data'] as List? ?? [])
          .map((item) => Measurement.fromJson(item))
          .toList(),
    );
  }
}

class Measurement {
  final int measurementId;
  final String measurement;
  final String? description;

  Measurement({
    required this.measurementId,
    required this.measurement,
    this.description,
  });

  factory Measurement.fromJson(Map<String, dynamic> json) {
    return Measurement(
      measurementId: json['measurementId'] ?? 0,
      measurement: json['measurement'] ?? '',
      description: json['description'],
    );
  }

  // Helper method to get display text
  String get displayText {
    return measurement.toUpperCase();
  }
}
