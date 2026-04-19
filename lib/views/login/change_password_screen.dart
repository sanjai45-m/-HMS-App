import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/services/toaster_message/toast_service.dart'; // Add your toast service import
import '../../providers/login/change_password_provider.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _newPinController = TextEditingController();
  final TextEditingController _confirmPinController = TextEditingController();

  String? _newPinError;
  String? _confirmPinError;

  final Color primaryTeal = const Color(0xFF75985E);
  final Color accentGreen = const Color(0xFF75985E);

  @override
  void initState() {
    super.initState();
    _checkTokenAvailability();
  }

  Future<void> _checkTokenAvailability() async {
    final provider = Provider.of<ChangePasswordProvider>(
      context,
      listen: false,
    );
    final hasToken = await provider.hasPasswordResetToken();

    if (!hasToken) {
      // Show error and navigate back
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ToastService.showError(
          context,
          'Session expired. Please restart password reset process.',
        );
        Navigator.pop(context);
      });
    }
  }

  bool _validateNewPin() {
    if (_newPinController.text.isEmpty) {
      setState(() {
        _newPinError = 'Please enter new PIN';
      });
      return false;
    }
    if (_newPinController.text.length < 4) {
      setState(() {
        _newPinError = 'PIN must be 4 digits';
      });
      return false;
    }
    setState(() {
      _newPinError = null;
    });
    return true;
  }

  bool _validateConfirmPin() {
    if (_confirmPinController.text.isEmpty) {
      setState(() {
        _confirmPinError = 'Please confirm your new PIN';
      });
      return false;
    }
    if (_confirmPinController.text.length < 4) {
      setState(() {
        _confirmPinError = 'PIN must be 4 digits';
      });
      return false;
    }
    if (_confirmPinController.text != _newPinController.text) {
      setState(() {
        _confirmPinError = 'PINs do not match';
      });
      return false;
    }
    setState(() {
      _confirmPinError = null;
    });
    return true;
  }

  Future<void> _onChangePasswordPressed() async {
    setState(() {
      _newPinError = null;
      _confirmPinError = null;
    });

    bool isNewPinValid = _validateNewPin();
    bool isConfirmPinValid = _validateConfirmPin();

    if (!isNewPinValid || !isConfirmPinValid) {
      return;
    }

    final provider = Provider.of<ChangePasswordProvider>(
      context,
      listen: false,
    );

    if (provider.isLoading) return;

    final isSuccess = await provider.changePassword(
      newPassword: _newPinController.text,
      confirmPassword: _confirmPinController.text,
    );

    if (isSuccess) {
      ToastService.showSuccess(
        context,
        provider.successMessage ?? 'Password changed successfully',
      );

      Future.delayed(Duration(seconds: 1), () {
        Navigator.popUntil(context, (route) => route.isFirst);
      });
    } else {
      if (provider.errorMessage != null) {
        ToastService.showError(context, provider.errorMessage!);
      }
    }
  }

  Widget _buildPinField({
    required String label,
    required TextEditingController controller,
    required String? error,
    required VoidCallback onChanged,
    bool isConfirm = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF454E3F),
          ),
        ),
        SizedBox(height: 8.h),
        Pinput(
          length: 4,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          controller: controller,
          obscureText: true,
          obscuringCharacter: '●',
          validator: null,
          defaultPinTheme: PinTheme(
            width: 44.w,
            height: 35.h,
            textStyle: TextStyle(
              fontSize: 8.sp,
              color: Color.fromRGBO(30, 60, 87, 1),
              fontWeight: FontWeight.w600,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.transparent),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Color(0x3DE4E5E7),
                  offset: Offset(0, 1),
                  blurRadius: 2,
                ),
              ],
            ),
          ),
          focusedPinTheme: PinTheme(
            width: 44.w,
            height: 35.h,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(
                color: error == null ? accentGreen : Colors.red,
              ),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Color(0x3DE4E5E7),
                  offset: Offset(0, 1),
                  blurRadius: 2,
                ),
              ],
            ),
          ),
          submittedPinTheme: PinTheme(
            width: 44.w,
            height: 35.h,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(
                color: error == null ? accentGreen : Colors.red,
              ),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Color(0x3DE4E5E7),
                  offset: Offset(0, 1),
                  blurRadius: 2,
                ),
              ],
            ),
          ),
          onChanged: (pin) {
            if (error != null && pin.isNotEmpty) {
              onChanged();
            }
          },
          onCompleted: (pin) {
            FocusScope.of(context).unfocus();
            if (isConfirm) {
              _validateConfirmPin();
            }
          },
        ),
        if (error != null)
          Padding(
            padding: EdgeInsets.only(top: 4.h),
            child: Text(
              error!,
              style: TextStyle(fontSize: 10.sp, color: Colors.red),
            ),
          ),
        SizedBox(height: 16.h),
      ],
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
            if (_newPinError != null && _newPinController.text.length == 4) {
              setState(() {
                _newPinError = null;
              });
            }
            if (_confirmPinError != null &&
                _confirmPinController.text.length == 4) {
              setState(() {
                _confirmPinError = null;
              });
            }
          },
          child: Scaffold(
            appBar: GradientAppBar(title: "Change Password"),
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
                        height: isTablet ? 160.h : 180.h,
                        fit: isTablet ? BoxFit.fitWidth : BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: isTablet ? 150.h : 170.h,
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
                                'Change Your Password',
                                style: TextStyle(
                                  fontSize: isTablet ? 9.sp : 18.sp,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'Enter and confirm your new PIN',
                                style: TextStyle(
                                  fontSize: isTablet ? 6.sp : 12.sp,
                                  color: const Color(0xFF7D7D7D),
                                ),
                              ),
                              SizedBox(height: 24.h),

                              _buildPinField(
                                label: 'New PIN',
                                controller: _newPinController,
                                error: _newPinError,
                                onChanged: () => setState(() {
                                  _newPinError = null;
                                }),
                              ),

                              _buildPinField(
                                label: 'Confirm New PIN',
                                controller: _confirmPinController,
                                error: _confirmPinError,
                                onChanged: () => setState(() {
                                  _confirmPinError = null;
                                }),
                                isConfirm: true,
                              ),

                              SizedBox(height: 32.h),

                              // Change Password Button
                              Consumer<ChangePasswordProvider>(
                                builder: (context, provider, child) {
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
                                      onPressed: provider.isLoading
                                          ? null
                                          : _onChangePasswordPressed,
                                      child: provider.isLoading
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
                                              'Change Password',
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
