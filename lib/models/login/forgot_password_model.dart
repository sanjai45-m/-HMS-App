class ForgotPasswordRequest {
  final String phoneOrEmail;

  ForgotPasswordRequest({required this.phoneOrEmail});

  Map<String, dynamic> toJson() => {'PhoneOrEmail': phoneOrEmail};
}

class ForgotPasswordResponse {
  final String message;

  ForgotPasswordResponse({required this.message});

  factory ForgotPasswordResponse.fromJson(Map<String, dynamic> json) {
    return ForgotPasswordResponse(
      message: json['message'] ?? json['Message'] ?? 'OTP sent successfully',
    );
  }
}
