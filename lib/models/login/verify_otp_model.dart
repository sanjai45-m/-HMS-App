class VerifyOtpRequest {
  final String phoneOrEmail;
  final String code;

  VerifyOtpRequest({required this.phoneOrEmail, required this.code});

  Map<String, dynamic> toJson() => {'phoneOrEmail': phoneOrEmail, 'code': code};
}

class VerifyOtpResponse {
  final String message;
  final String? accessToken;
  final String? refreshToken;
  final User? user;

  VerifyOtpResponse({
    required this.message,
    this.accessToken,
    this.refreshToken,
    this.user,
  });

  factory VerifyOtpResponse.fromJson(Map<String, dynamic> json) {
    return VerifyOtpResponse(
      message:
          json['message'] ?? json['Message'] ?? 'OTP verified successfully',
      accessToken: json['accessToken'],
      refreshToken: json['refreshToken'],
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }
}

class User {
  final int userId;

  User({required this.userId});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(userId: json['userId'] ?? 0);
  }

  Map<String, dynamic> toJson() => {'userId': userId};
}
