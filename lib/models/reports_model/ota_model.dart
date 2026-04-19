class OtaModel {
  final int otaId;
  final String otaName;

  OtaModel({required this.otaId, required this.otaName});

  factory OtaModel.fromJson(Map<String, dynamic> json) {
    return OtaModel(
      otaId: json['otaId'] as int,
      otaName: json['otaName'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'otaId': otaId, 'otaName': otaName};
  }

  @override
  String toString() {
    return otaName;
  }
}
