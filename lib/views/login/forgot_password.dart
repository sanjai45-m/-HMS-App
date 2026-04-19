import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../providers/login/forgot_password_provider.dart';
import '../../widgets/login/otp_verification_screen.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String? _usernameError;
  String? _pinError;

  final Color primaryTeal = const Color(0xFF75985E);
  final Color accentGreen = const Color(0xFF75985E);

  InputDecoration _buildDecoration({
    required String hint,
    Widget? prefix,
    Widget? suffix,
  }) {
    final OutlineInputBorder baseBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(5.r),
      borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
    );
    final OutlineInputBorder focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(5.r),
      borderSide: BorderSide(color: accentGreen, width: 2),
    );
    return InputDecoration(
      hintText: hint,
      isDense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 9.h),
      prefixIcon: prefix != null
          ? Padding(
              padding: EdgeInsets.only(left: 8.w, right: 8.w),
              child: prefix,
            )
          : null,
      prefixIconConstraints: const BoxConstraints(minWidth: 20, minHeight: 20),
      suffixIcon: suffix,
      border: baseBorder,
      enabledBorder: baseBorder,
      focusedBorder: focusedBorder,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        return GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
            if (_usernameError != null && _emailController.text.isNotEmpty) {
              setState(() {
                _usernameError = null;
              });
            }
            if (_pinError != null && _passwordController.text.length == 4) {
              setState(() {
                _pinError = null;
              });
            }
          },
          child: Scaffold(
            body: Container(
              color: const Color(0xFFF0F5EC),
              child: Stack(
                children: [
                  Positioned(
                    top: 0.h,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Image.asset(
                        'assets/images/bgss.png',
                        width: double.infinity,
                        height: isTablet ? 240.h : 250.h,
                        fit: isTablet ? BoxFit.fitWidth : BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 230.h,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 15.w,
                        vertical: 20.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F5EC),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(isTablet ? 18.r : 24.r),
                          topRight: Radius.circular(isTablet ? 18.r : 24.r),
                        ),
                      ),
                      child: SingleChildScrollView(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Reset Your Password',
                                style: TextStyle(
                                  fontSize: isTablet ? 9.sp : 16.sp,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 1.h),
                              Text(
                                'Enter your phone number to receive reset instructions',
                                style: TextStyle(
                                  fontSize: isTablet ? 6.sp : 12.sp,
                                  color: const Color(0xFF7D7D7D),
                                ),
                              ),
                              SizedBox(height: 13.h),
                              Text(
                                'Phone Number',
                                style: TextStyle(
                                  fontSize: isTablet ? 6.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF454E3F),
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(5.r),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x3DE4E5E7),
                                      offset: Offset(0, 1),
                                      blurRadius: 2,
                                    ),
                                  ],
                                ),
                                child: TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                  ),
                                  decoration:
                                      _buildDecoration(
                                        hint:
                                            'Enter your email or phone number',
                                        prefix: Padding(
                                          padding: EdgeInsets.all(
                                            isTablet ? 4.sp : 12.sp,
                                          ),
                                          child: Image.asset(
                                            'assets/images/user.png',
                                            width: isTablet ? 10.sp : 15.sp,
                                            height: isTablet ? 10.sp : 15.sp,
                                          ),
                                        ),
                                      ).copyWith(
                                        fillColor: Colors.transparent,
                                        filled: true,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        border: InputBorder.none,
                                      ),
                                  onChanged: (value) {
                                    if (_usernameError != null &&
                                        value.isNotEmpty) {
                                      setState(() {
                                        _usernameError = null;
                                      });
                                    }
                                  },
                                ),
                              ),
                              if (_usernameError != null)
                                Padding(
                                  padding: EdgeInsets.only(top: 4.h),
                                  child: Text(
                                    _usernameError!,
                                    style: TextStyle(
                                      fontSize: isTablet ? 5.sp : 10.sp,
                                      color: Colors.red,
                                    ),
                                  ),
                                ),
                              SizedBox(height: 10.h),

                              Consumer<ForgotPasswordProvider>(
                                builder: (context, forgotPasswordProv, child) {
                                  return SizedBox(
                                    width: double.infinity,
                                    height: isTablet ? 28.h : 32.h,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: accentGreen,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            isTablet ? 5.r : 10.r,
                                          ),
                                        ),
                                      ),
                                      onPressed: forgotPasswordProv.isLoading
                                          ? null
                                          : () async {
                                              if (_emailController
                                                  .text
                                                  .isEmpty) {
                                                setState(() {
                                                  _usernameError =
                                                      'Please enter your email or phone number';
                                                });
                                                return;
                                              }

                                              final isSuccess =
                                                  await forgotPasswordProv
                                                      .sendOtp(
                                                        phoneOrEmail:
                                                            _emailController
                                                                .text
                                                                .trim(),
                                                      );

                                              if (isSuccess) {
                                                _showOtpVerificationBottomSheet(
                                                  context,
                                                  _emailController.text.trim(),
                                                );
                                              } else {
                                                if (forgotPasswordProv.errorMessage != null) {
                                                  ToastService.showError(context, forgotPasswordProv.errorMessage!);
                                                }
                                              }
                                            },
                                      child: forgotPasswordProv.isLoading
                                          ? SizedBox(
                                              width: 20.w,
                                              height: 20.w,
                                              child:
                                                  const CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    valueColor:
                                                        AlwaysStoppedAnimation<
                                                          Color
                                                        >(Colors.white),
                                                  ),
                                            )
                                          : Text(
                                              'Send OTP',
                                              style: TextStyle(
                                                fontSize: isTablet
                                                    ? 8.sp
                                                    : 13.sp,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                    ),
                                  );
                                },
                              ),
                              SizedBox(height: 24.h),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

void _showOtpVerificationBottomSheet(
  BuildContext context,
  String phoneOrEmail,
) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: OtpVerificationBottomSheet(phoneOrEmail: phoneOrEmail),
    ),
  );
}
