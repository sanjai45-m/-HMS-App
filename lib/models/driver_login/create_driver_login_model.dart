class CreateDriverLog {
  final DateTime driverLogDate;
  final String vehicleNumber;
  final DateTime returnedTime;
  final DateTime parkedTime;
  final List<DriverLogDescription> driverLogDescriptions;

  CreateDriverLog({
    required this.driverLogDate,
    required this.vehicleNumber,
    required this.returnedTime,
    required this.parkedTime,
    required this.driverLogDescriptions,
  });

  factory CreateDriverLog.fromJson(Map<String, dynamic> json) {
    return CreateDriverLog(
      driverLogDate: DateTime.parse(json['driverLogDate']),
      vehicleNumber: json['vehicleNumber'],
      returnedTime: DateTime.parse(json['returnedTime']),
      parkedTime: DateTime.parse(json['parkedTime']),
      driverLogDescriptions: (json['driverLogDescriptions'] as List)
          .map((item) => DriverLogDescription.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'driverLogDate': driverLogDate.toIso8601String(),
      'vehicleNumber': vehicleNumber,
      'returnedTime': returnedTime.toIso8601String(),
      'parkedTime': parkedTime.toIso8601String(),
      'driverLogDescriptions': driverLogDescriptions
          .map((description) => description.toJson())
          .toList(),
    };
  }
}

class DriverLogDescription {
  final bool isDamaged;
  final String description;
  final List<DriverLogImage> driverLogsImages;

  DriverLogDescription({
    required this.isDamaged,
    required this.description,
    required this.driverLogsImages,
  });

  factory DriverLogDescription.fromJson(Map<String, dynamic> json) {
    return DriverLogDescription(
      isDamaged: json['isDamaged'],
      description: json['description'],
      driverLogsImages: (json['driverLogsImages'] as List)
          .map((item) => DriverLogImage.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isDamaged': isDamaged,
      'description': description,
      'driverLogsImages': driverLogsImages
          .map((image) => image.toJson())
          .toList(),
    };
  }
}

class DriverLogImage {
  final int docId;
  final String document;

  DriverLogImage({
    required this.docId,
    required this.document,
  });

  factory DriverLogImage.fromJson(Map<String, dynamic> json) {
    return DriverLogImage(
      docId: json['docId'],
      document: json['document'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'docId': docId,
      'document': document,
    };
  }
}