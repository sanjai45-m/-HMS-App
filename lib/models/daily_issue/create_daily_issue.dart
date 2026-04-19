import 'dart:convert';

class CreateDailyIssue {
  DateTime? dailyIssueTime;
  int? createdBy;
  String? roomNumber;
  int? branchId;
  String? staffName;
  String? dailyIssueStatus;
  String? description;
  String? issueType;
  List<DailyIssueDocument>? dailyIssueDocuments;

  CreateDailyIssue({
    this.dailyIssueTime,
    this.createdBy,
    this.roomNumber,
    this.branchId,
    this.staffName,
    this.dailyIssueStatus,
    this.description,
    this.dailyIssueDocuments,
    this.issueType
  });

  factory CreateDailyIssue.fromRawJson(String str) =>
      CreateDailyIssue.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory CreateDailyIssue.fromJson(Map<String, dynamic> json) =>
      CreateDailyIssue(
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
            : List<DailyIssueDocument>.from(
                json["dailyIssueDocuments"].map(
                  (x) => DailyIssueDocument.fromJson(x),
                ),
              ),
      );

  Map<String, dynamic> toJson() => {
    "dailyIssueTime": dailyIssueTime == null
        ? null
        : dailyIssueTime!.toIso8601String(),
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
  };
}

class DailyIssueDocument {
  int? docId;
  String? document;

  DailyIssueDocument({this.docId, this.document});

  factory DailyIssueDocument.fromRawJson(String str) =>
      DailyIssueDocument.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory DailyIssueDocument.fromJson(Map<String, dynamic> json) =>
      DailyIssueDocument(docId: json["docId"], document: json["document"]);

  Map<String, dynamic> toJson() => {"docId": docId, "document": document};
}
