class DailyIssuesLogResponse {
  final String message;
  final DailyIssuesLogData data;

  DailyIssuesLogResponse({
    required this.message,
    required this.data,
  });

  factory DailyIssuesLogResponse.fromJson(Map<String, dynamic> json) {
    return DailyIssuesLogResponse(
      message: json['message'] as String,
      data: DailyIssuesLogData.fromJson(json['data'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'data': data.toJson(),
    };
  }
}

class DailyIssuesLogData {
  final DailyIssuesLog dailyIssuesLog;
  final Pagination pagination;

  DailyIssuesLogData({
    required this.dailyIssuesLog,
    required this.pagination,
  });

  factory DailyIssuesLogData.fromJson(Map<String, dynamic> json) {
    return DailyIssuesLogData(
      dailyIssuesLog: DailyIssuesLog.fromJson(json['dailyIssuesLog'] as Map<String, dynamic>),
      pagination: Pagination.fromJson(json['pagination'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dailyIssuesLog': dailyIssuesLog.toJson(),
      'pagination': pagination.toJson(),
    };
  }
}

class DailyIssuesLog {
  final int openIssues;
  final int completed;
  final List<DailyIssueLogResponse> dailyIssueLogResponses;

  DailyIssuesLog({
    required this.openIssues,
    required this.completed,
    required this.dailyIssueLogResponses,
  });

  factory DailyIssuesLog.fromJson(Map<String, dynamic> json) {
    return DailyIssuesLog(
      openIssues: json['openIssues'] as int,
      completed: json['completed'] as int,
      dailyIssueLogResponses: (json['dailyIssueLogResponses'] as List)
          .map((e) => DailyIssueLogResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'openIssues': openIssues,
      'completed': completed,
      'dailyIssueLogResponses': dailyIssueLogResponses.map((e) => e.toJson()).toList(),
    };
  }
}

class DailyIssueLogResponse {
  final int dailyIssueId;
  final String dailyIssueTime;
  final int dailyIssueCreatedBy;
  final int? createdBy;
  final int? updatedBy;
  final String dailyIssueCreatedByName;
  final String createdDate;
  final String? updatedDate;
  final int branchId;
  final String branchName;
  final String roomNumber;
  final String staffName;
  final String dailyIssueStatus;
  final bool status;
  final String description;
  final String? issueType;
  final List<DailyIssueDocument> documents; // Updated from dynamic

  DailyIssueLogResponse({
    required this.dailyIssueId,
    required this.dailyIssueTime,
    required this.dailyIssueCreatedBy,
    this.createdBy,
    this.updatedBy,
    required this.dailyIssueCreatedByName,
    required this.createdDate,
    this.updatedDate,
    required this.branchId,
    required this.branchName,
    required this.roomNumber,
    required this.staffName,
    required this.dailyIssueStatus,
    required this.status,
    required this.description,
    required this.documents,
    this.issueType,
  });

  factory DailyIssueLogResponse.fromJson(Map<String, dynamic> json) {
    return DailyIssueLogResponse(
      dailyIssueId: json['dailyIssueId'] as int,
      dailyIssueTime: json['dailyIssueTime'] as String,
      dailyIssueCreatedBy: json['dailyIssueCreatedBy'] as int,
      createdBy: json['createdBy'] as int?,
      updatedBy: json['updatedBy'] as int?,
      dailyIssueCreatedByName: json['dailyIssueCreatedByName'] as String,
      createdDate: json['createdDate'] as String,
      updatedDate: json['updatedDate'] as String?,
      branchId: json['branchId'] as int,
      branchName: json['branchName'] as String,
      roomNumber: json['roomNumber'] as String,
      staffName: json['staffName'] as String,
      dailyIssueStatus: json['dailyIssueStatus'] as String,
        issueType: json['issueType'],
      status: json['status'] as bool,
      description: json['description'] as String,
      documents: (json['documents'] as List)
          .map((e) => DailyIssueDocument.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dailyIssueId': dailyIssueId,
      'dailyIssueTime': dailyIssueTime,
      'dailyIssueCreatedBy': dailyIssueCreatedBy,
      'createdBy': createdBy,
      'updatedBy': updatedBy,
      'dailyIssueCreatedByName': dailyIssueCreatedByName,
      'createdDate': createdDate,
      'updatedDate': updatedDate,
      'branchId': branchId,
      'branchName': branchName,
      'roomNumber': roomNumber,
      'staffName': staffName,
      'dailyIssueStatus': dailyIssueStatus,
      'status': status,
      'description': description,
      'issueType': issueType,
      'documents': documents.map((e) => e.toJson()).toList(),
    };
  }
}

// Added this class to handle the document objects
class DailyIssueDocument {
  final int docId;
  final String document;

  DailyIssueDocument({
    required this.docId,
    required this.document,
  });

  factory DailyIssueDocument.fromJson(Map<String, dynamic> json) {
    return DailyIssueDocument(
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