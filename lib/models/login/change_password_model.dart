class ChangePasswordRequest {
  final String newPassword;
  final String confirmPassword;

  ChangePasswordRequest({
    required this.newPassword,
    required this.confirmPassword,
  });

  Map<String, dynamic> toJson() => {
    'newPassword': newPassword,
    'confirmPassword': confirmPassword,
  };
}

class ChangePasswordResponse {
  final String message;

  ChangePasswordResponse({
    required this.message,
  });

  factory ChangePasswordResponse.fromJson(Map<String, dynamic> json) {
    return ChangePasswordResponse(
      message: json['message'] ?? json['Message'] ?? 'Password updated successfully.',
    );
  }
}