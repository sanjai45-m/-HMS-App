class DriverLogsResponse {
  final String message;
  final DriverLogData data;
  final Pagination? pagination;

  DriverLogsResponse({
    required this.message,
    required this.data,
    this.pagination,
  });

  factory DriverLogsResponse.fromJson(Map<String, dynamic> json) {
    return DriverLogsResponse(
      message: json['message'] as String,
      data: DriverLogData.fromJson(json['data'] as Map<String, dynamic>),
      pagination: json['pagination'] != null
          ? Pagination.fromJson(json['pagination'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'data': data.toJson(),
      if (pagination != null) 'pagination': pagination!.toJson(),
    };
  }
}

// Data model
class DriverLogData {
  final DriverLogLog driverLogLog;
  final Pagination pagination;

  DriverLogData({
    required this.driverLogLog,
    required this.pagination,
  });

  factory DriverLogData.fromJson(Map<String, dynamic> json) {
    return DriverLogData(
      driverLogLog: DriverLogLog.fromJson(json['driverLogLog'] as Map<String, dynamic>),
      pagination: Pagination.fromJson(json['pagination'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'driverLogLog': driverLogLog.toJson(),
      'pagination': pagination.toJson(),
    };
  }
}

// Driver log log model
class DriverLogLog {
  final int totalParked;
  final int totalReturned;
  final List<DriverLog> driverLogs;

  DriverLogLog({
    required this.totalParked,
    required this.totalReturned,
    required this.driverLogs,
  });

  factory DriverLogLog.fromJson(Map<String, dynamic> json) {
    return DriverLogLog(
      totalParked: json['totalParked'] as int,
      totalReturned: json['totalReturned'] as int,
      driverLogs: (json['driverLogs'] as List)
          .map((log) => DriverLog.fromJson(log as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalParked': totalParked,
      'totalReturned': totalReturned,
      'driverLogs': driverLogs.map((log) => log.toJson()).toList(),
    };
  }
}

// Individual driver log model
class DriverLog {
  final int driverLogId;
  final DateTime driverLogDate;
  final String vehicleNumber;
  final DateTime? returnedTime;
  final String driverLogStatus;
  final String duration;
  final DateTime? parkedTime;
  final List<DriverLogDescription> driverLogDescriptions;

  DriverLog({
    required this.driverLogId,
    required this.driverLogDate,
    required this.vehicleNumber,
    this.returnedTime,
    required this.driverLogStatus,
    required this.duration,
    this.parkedTime,
    required this.driverLogDescriptions,
  });

  factory DriverLog.fromJson(Map<String, dynamic> json) {
    return DriverLog(
      driverLogId: json['driverLogId'] as int,
      driverLogDate: DateTime.parse(json['driverLogDate'] as String),
      vehicleNumber: json['vehicleNumber'] as String,
      returnedTime: json['returnedTime'] != null
          ? DateTime.parse(json['returnedTime'] as String)
          : null,
      driverLogStatus: json['driverLogStatus'] as String,
      duration: json['duration']?.toString() ?? '',  // Handle null duration
      parkedTime: json['parkedTime'] != null
          ? DateTime.parse(json['parkedTime'] as String)
          : null,
      driverLogDescriptions: (json['driverLogDescriptions'] as List)
          .map((desc) => DriverLogDescription.fromJson(desc as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'driverLogId': driverLogId,
      'driverLogDate': driverLogDate.toIso8601String(),
      'vehicleNumber': vehicleNumber,
      'returnedTime': returnedTime?.toIso8601String(),
      'driverLogStatus': driverLogStatus,
      'duration': duration,
      'parkedTime': parkedTime?.toIso8601String(),
      'driverLogDescriptions': driverLogDescriptions.map((desc) => desc.toJson()).toList(),
    };
  }
}

// Driver log description model
class DriverLogDescription {
  final int driverDescriptionId;
  final String isDamaged;
  final String description;
  final List<DocumentImage> pickedUpImages;
  final List<DocumentImage> parkedImages;
  final List<DocumentImage> returnedImages;

  DriverLogDescription({
    required this.driverDescriptionId,
    required this.isDamaged,
    required this.description,
    required this.pickedUpImages,
    required this.parkedImages,
    required this.returnedImages,
  });

  factory DriverLogDescription.fromJson(Map<String, dynamic> json) {
    return DriverLogDescription(
      driverDescriptionId: json['driverDescriptionId'] as int,
      isDamaged: json['isDamaged'] as String,
      description: json['description'] as String,
      pickedUpImages: (json['pickedUpImages'] as List)
          .map((img) => DocumentImage.fromJson(img as Map<String, dynamic>))
          .toList(),
      parkedImages: (json['parkedImages'] as List)
          .map((img) => DocumentImage.fromJson(img as Map<String, dynamic>))
          .toList(),
      returnedImages: (json['returnedImages'] as List)
          .map((img) => DocumentImage.fromJson(img as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'driverDescriptionId': driverDescriptionId,
      'isDamaged': isDamaged,
      'description': description,
      'pickedUpImages': pickedUpImages.map((img) => img.toJson()).toList(),
      'parkedImages': parkedImages.map((img) => img.toJson()).toList(),
      'returnedImages': returnedImages.map((img) => img.toJson()).toList(),
    };
  }
}

// Document image model
class DocumentImage {
  final int docId;
  final String document;

  DocumentImage({
    required this.docId,
    required this.document,
  });

  factory DocumentImage.fromJson(Map<String, dynamic> json) {
    return DocumentImage(
      docId: json['docId'] as int,
      document: json['document'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'docId': docId,
      'document': document,
    };
  }
}

// Pagination model
class Pagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  Pagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      total: json['total'] as int,
      page: json['page'] as int,
      limit: json['limit'] as int,
      totalPages: json['totalPages'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'page': page,
      'limit': limit,
      'totalPages': totalPages,
    };
  }
}