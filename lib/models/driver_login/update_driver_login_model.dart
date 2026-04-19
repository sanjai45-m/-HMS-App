class UpdateDriverLog {
  int? driverLogId;
  String? actionType;
  DateTime? returnedTime;
  DateTime? parkedTime;
  List<DriverLogDescription>? driverLogDescriptions;

  UpdateDriverLog({
    this.driverLogId,
    this.actionType,
    this.returnedTime,
    this.parkedTime,
    this.driverLogDescriptions,
  });

  factory UpdateDriverLog.fromJson(Map<String, dynamic> json) => UpdateDriverLog(
    driverLogId: json['driverLogId'],
    actionType: json['actionType'],
    returnedTime: json['returnedTime'] != null
        ? DateTime.parse(json['returnedTime'])
        : null,
    parkedTime: json['parkedTime'] != null
        ? DateTime.parse(json['parkedTime'])
        : null,
    driverLogDescriptions: json['driverLogDescriptions'] != null
        ? List<DriverLogDescription>.from(
        json['driverLogDescriptions'].map((x) => DriverLogDescription.fromJson(x))
    )
        : null,
  );

  Map<String, dynamic> toJson() => {
    'driverLogId': driverLogId,
    'actionType': actionType,
    'returnedTime': returnedTime?.toIso8601String(),
    'parkedTime': parkedTime?.toIso8601String(),
    'driverLogDescriptions': driverLogDescriptions != null
        ? List<dynamic>.from(driverLogDescriptions!.map((x) => x.toJson()))
        : null,
  };
}

class DriverLogDescription {
  bool? isDamaged;
  String? description;
  List<DriverLogImage>? driverLogsImages;
  List<int>? docIdsToDelete;

  DriverLogDescription({
    this.isDamaged,
    this.description,
    this.driverLogsImages,
    this.docIdsToDelete,
  });

  factory DriverLogDescription.fromJson(Map<String, dynamic> json) => DriverLogDescription(
    isDamaged: json['isDamaged'],
    description: json['description'],
    driverLogsImages: json['driverLogsImages'] != null
        ? List<DriverLogImage>.from(
        json['driverLogsImages'].map((x) => DriverLogImage.fromJson(x))
    )
        : null,
    docIdsToDelete: json['docIdsToDelete'] != null
        ? List<int>.from(json['docIdsToDelete'].map((x) => x))
        : null,
  );

  Map<String, dynamic> toJson() => {
    'isDamaged': isDamaged,
    'description': description,
    'driverLogsImages': driverLogsImages != null
        ? List<dynamic>.from(driverLogsImages!.map((x) => x.toJson()))
        : null,
    'docIdsToDelete': docIdsToDelete,
  };
}

class DriverLogImage {
  int? docId;
  String? document;

  DriverLogImage({
    this.docId,
    this.document,
  });

  factory DriverLogImage.fromJson(Map<String, dynamic> json) => DriverLogImage(
    docId: json['docId'],
    document: json['document'],
  );

  Map<String, dynamic> toJson() => {
    'docId': docId,
    'document': document,
  };
}