import 'dart:convert';

class UpdateDailyIssue {
  DateTime? dailyIssueTime;
  int? createdBy;
  String? roomNumber;
  int? branchId;
  String? staffName;
  String? dailyIssueStatus;
  String? description;
  String? issueType;

  List<DailyIssueDocument>? dailyIssueDocuments;
  int? dailyIssueId;
  List<int>? docIdsToDelete;

  UpdateDailyIssue({
    this.dailyIssueTime,
    this.createdBy,
    this.roomNumber,
    this.branchId,
    this.staffName,
    this.dailyIssueStatus,
    this.description,
    this.dailyIssueDocuments,
    this.dailyIssueId,
    this.docIdsToDelete,
    this.issueType,
  });

  factory UpdateDailyIssue.fromJson(Map<String, dynamic> json) => UpdateDailyIssue(
    dailyIssueTime: json["dailyIssueTime"] == null
        ? null
        : DateTime.parse(json["dailyIssueTime"]),
    createdBy: json["createdBy"],
    roomNumber: json["roomNumber"],
    branchId: json["branchId"],
    staffName: json["staffName"],
    dailyIssueStatus: json["dailyIssueStatus"],
    description: json["description"],
    issueType: json["issueType"],
    dailyIssueDocuments: json["dailyIssueDocuments"] == null
        ? []
        : List<DailyIssueDocument>.from(json["dailyIssueDocuments"]
        .map((x) => DailyIssueDocument.fromJson(x))),
    dailyIssueId: json["dailyIssueId"],
    docIdsToDelete: json["docIdsToDelete"] == null
        ? []
        : List<int>.from(json["docIdsToDelete"].map((x) => x)),
  );

  Map<String, dynamic> toJson() => {
    "dailyIssueTime": dailyIssueTime?.toIso8601String(),
    "createdBy": createdBy,
    "roomNumber": roomNumber,
    "branchId": branchId,
    "staffName": staffName,
    "dailyIssueStatus": dailyIssueStatus,
    "description": description,
    "issueType": issueType,
    "dailyIssueDocuments": dailyIssueDocuments == null
        ? []
        : List<dynamic>.from(dailyIssueDocuments!.map((x) => x.toJson())),
    "dailyIssueId": dailyIssueId,
    "docIdsToDelete": docIdsToDelete == null
        ? []
        : List<dynamic>.from(docIdsToDelete!.map((x) => x)),
  };
}

class DailyIssueDocument {
  int? docId;
  String? document;

  DailyIssueDocument({
    this.docId,
    this.document,
  });

  factory DailyIssueDocument.fromJson(Map<String, dynamic> json) =>
      DailyIssueDocument(
        docId: json["docId"],
        document: json["document"],
      );

  Map<String, dynamic> toJson() => {
    "docId": docId,
    "document": document,
  };
}
