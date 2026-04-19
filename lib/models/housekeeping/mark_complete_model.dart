class MarkCompleteModel {
  final String message;

  MarkCompleteModel({
    required this.message,
  });

  factory MarkCompleteModel.fromJson(Map<String, dynamic> json) {
    return MarkCompleteModel(
      message: json['message'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
    };
  }
}