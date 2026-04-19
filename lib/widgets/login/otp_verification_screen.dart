import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:hms_backoffice/views/login/change_password_screen.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';

import '../../providers/login/forgot_password_provider.dart';

class OtpVerificationBottomSheet extends StatefulWidget {
  final String phoneOrEmail;

  const OtpVerificationBottomSheet({Key? key, required this.phoneOrEmail})
    : super(key: key);

  @override
  State<OtpVerificationBottomSheet> createState() =>
      _OtpVerificationBottomSheetState();
}

class _OtpVerificationBottomSheetState
    extends State<OtpVerificationBottomSheet> {
  final TextEditingController _otpController = TextEditingController();
  final FocusNode _otpFocusNode = FocusNode();

  int _resendSeconds = 120;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startResendCountdown();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _otpFocusNode.requestFocus();
    });
  }

  void _startResendCountdown() {
    _resendSeconds = 120;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds == 0) {
        timer.cancel();
      }
      setState(() {
        _resendSeconds--;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  Future<void> _resendOtp() async {
    final provider = Provider.of<ForgotPasswordProvider>(
      context,
      listen: false,
    );

    final isSuccess = await provider.sendOtp(phoneOrEmail: widget.phoneOrEmail);

    if (isSuccess) {
      _startResendCountdown();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.successMessage ?? 'OTP sent successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Failed to resend OTP'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _verifyOtp() async {
    final otpCode = _otpController.text;

    if (otpCode.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid 6-digit OTP'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final provider = Provider.of<ForgotPasswordProvider>(
      context,
      listen: false,
    );

    final isSuccess = await provider.verifyOtp(
      phoneOrEmail: widget.phoneOrEmail,
      code: otpCode,
    );

    if (isSuccess) {
      pushFast(context, ChangePasswordScreen());
      ToastService.showSuccess(
        context,
        provider.successMessage ?? 'OTP verified successfully',
      );
    } else {
      ToastService.showError(context, provider.errorMessage ?? 'Invalid OTP');
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    final isTablet = MediaQuery.of(context).size.width > 600;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.06,
        vertical: height * 0.03,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "OTP Verification",
            style: TextStyle(
              fontSize: width * 0.05,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'OTP was sent to ',
                style: TextStyle(
                  fontSize: width * 0.035,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                widget.phoneOrEmail,
                style: TextStyle(
                  fontSize: width * 0.035,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(
                  Icons.edit,
                  color: Color(0xFF75985E),
                  size: 18,
                ),
              ),
            ],
          ),
          SizedBox(height: height * 0.03),

          Pinput(
            length: 6,
            controller: _otpController,
            focusNode: _otpFocusNode,
            textInputAction: TextInputAction.done,
            keyboardType: TextInputType.number,
            obscureText: false,
            obscuringCharacter: '●',
            defaultPinTheme: PinTheme(
              width: width * 0.12,
              height: width * 0.12,
              textStyle: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade100),
              ),
            ),
            focusedPinTheme: PinTheme(
              width: width * 0.12,
              height: width * 0.12,
              textStyle: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFF75985E), width: 1.5),
              ),
            ),
            submittedPinTheme: PinTheme(
              width: width * 0.12,
              height: width * 0.12,
              textStyle: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFF75985E), width: 1.5),
              ),
            ),
            onCompleted: (value) {
              _verifyOtp();
            },
          ),
          SizedBox(height: height * 0.025),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Time Remaining ${_resendSeconds.toString().padLeft(2, '0')}',
                style: TextStyle(
                  fontSize: width * 0.03,
                  color: const Color(0xFF75985E),
                ),
              ),
              Row(
                children: [
                  Text(
                    "Didn't receive OTP?",
                    style: TextStyle(fontSize: width * 0.03),
                  ),
                  TextButton(
                    onPressed: _resendSeconds <= 0 ? _resendOtp : null,
                    child: Text(
                      'Resend',
                      style: TextStyle(
                        fontSize: width * 0.03,
                        color: _resendSeconds <= 0
                            ? const Color(0xFF75985E)
                            : Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: height * 0.02),
          Consumer<ForgotPasswordProvider>(
            builder: (context, provider, child) {
              return SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: provider.isVerifyingOtp ? null : _verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF75985E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: provider.isVerifyingOtp
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text(
                          'Verify OTP',
                          style: TextStyle(
                            fontSize: isTablet ? 6.sp : 12.sp,
                            color: Colors.white,
                          ),
                        ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
