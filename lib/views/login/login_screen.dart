import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../models/login/login_model.dart';
import '../../providers/login/login_provider.dart';
import '../dashboard/admin_dashboard/admin_dashboard_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../dashboard/frontoffice_dashboard_screen.dart';
import '../dashboard/role_dashboard/housekeeping_dashboard.dart';
import '../dashboard/role_dashboard/restaurant_dashboard_screen.dart';
import '../driver_log_in/driver_log_in_management.dart';
import 'forgot_password.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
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

  Future<void> _navigateAfterLoginByRole() async {
    final storage = const FlutterSecureStorage();
    final roleRaw = await storage.read(key: 'role') ?? '';
    final role = roleRaw.replaceAll(" ", "").toLowerCase();

    Widget destination;

    if (role == 'housekeeping') {
      destination = HousekeepingDashboardScreen();
    } else if (role == 'frontoffice') {
      destination = const FrontOfficeDashboardScreen();              ///DashboardScreen()
    } else if (role == 'restaurant') {
      destination = const RestaurantDashboardScreen();
    } else if (role == 'superadmin') {
      destination = const DashboardScreen();
    } else if (role == 'admin') {
      destination = const AdminDashboardScreen();
    } else if (role == 'driver') {
      destination = const DriverLoginScreen();
    } else {
      destination = const DashboardScreen();
    }

    pushReplacementFast(context, destination, ms: 100);
  }

  bool _validateUsername() {
    if (_emailController.text.trim().isEmpty) {
      setState(() {
        _usernameError = 'Please enter your username';
      });
      return false;
    }
    setState(() {
      _usernameError = null;
    });
    return true;
  }

  bool _validatePin() {
    if (_passwordController.text.isEmpty) {
      setState(() {
        _pinError = 'Please enter your PIN';
      });
      return false;
    }
    if (_passwordController.text.length < 4) {
      setState(() {
        _pinError = 'PIN must be 4 digits';
      });
      return false;
    }
    setState(() {
      _pinError = null;
    });
    return true;
  }

  Future<void> _onLoginPressed([String? pin]) async {
    if (pin != null) _passwordController.text = pin;

    setState(() {
      _usernameError = null;
      _pinError = null;
    });

    bool isUsernameValid = _validateUsername();
    bool isPinValid = _validatePin();

    if (!isUsernameValid || !isPinValid) {
      return;
    }

    final loginProv = Provider.of<LoginProvider>(context, listen: false);
    if (loginProv.isLoading) return;

    final loginModel = LoginModel(
      userName: _emailController.text.trim(),
      password: _passwordController.text,
    );

    final success = await loginProv.login(
      loginModel.userName,
      loginModel.password,
    );

    if (!mounted) return;

    if (success) {
      final message = loginProv.successMessage ?? 'Login successful';

      ToastService.showSuccess(context, message);

      FocusScope.of(context).unfocus();
      await _navigateAfterLoginByRole();
    } else {
      final error = loginProv.errorMessage ?? 'Login failed';
      ToastService.showError(context, error);
    }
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
                              Row(
                                children: [
                                  Text(
                                    'Sign in to your Account',
                                    style: TextStyle(
                                      fontSize: isTablet ? 9.sp : 16.sp,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.black,
                                    ),
                                  ),
                                  // SizedBox(width: 5.w),
                                  // Container(
                                  //   padding: EdgeInsets.all(5.sp),
                                  //   decoration: BoxDecoration(
                                  //     color: Colors.grey,
                                  //     borderRadius: BorderRadius.circular(
                                  //       isTablet ? 5.r : 5.r,
                                  //     ),
                                  //   ),
                                  //   child: Text(
                                  //     "Demo",
                                  //     style: TextStyle(color: Colors.white),
                                  //   ),
                                  // ),
                                ],
                              ),
                              SizedBox(height: 1.h),
                              Text(
                                'Enter your username and pin to log in',
                                style: TextStyle(
                                  fontSize: isTablet ? 6.sp : 12.sp,
                                  color: const Color(0xFF7D7D7D),
                                ),
                              ),
                              SizedBox(height: 13.h),
                              Text(
                                'Username',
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
                                        hint: 'Enter your username',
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
                              Text(
                                'PIN',
                                style: TextStyle(
                                  fontSize: isTablet ? 6.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF454E3F),
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Pinput(
                                          length: 4,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          controller: _passwordController,
                                          obscureText: false,
                                          obscuringCharacter: '●',
                                          validator: null,
                                          defaultPinTheme: PinTheme(
                                            width: isTablet ? 29.w : 44.w,
                                            height: isTablet ? 30.h : 35.h,
                                            textStyle: TextStyle(
                                              fontSize: 8.sp,
                                              color: Color.fromRGBO(
                                                30,
                                                60,
                                                87,
                                                1,
                                              ),
                                              fontWeight: FontWeight.w600,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              border: Border.all(
                                                color: Colors.transparent,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8),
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
                                            width: isTablet ? 29.w : 44.w,
                                            height: isTablet ? 30.h : 35.h,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              border: Border.all(
                                                color: _pinError == null
                                                    ? accentGreen
                                                    : Colors.red,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8),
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
                                            width: isTablet ? 29.w : 44.w,
                                            height: isTablet ? 30.h : 35.h,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              border: Border.all(
                                                color: _pinError == null
                                                    ? accentGreen
                                                    : Colors.red,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Color(0x3DE4E5E7),
                                                  offset: Offset(0, 1),
                                                  blurRadius: 2,
                                                ),
                                              ],
                                            ),
                                          ),
                                          onCompleted: (pin) async {
                                            FocusScope.of(context).unfocus();
                                            _passwordController.text = pin;
                                            await _onLoginPressed(pin);
                                          },
                                          onChanged: (pin) {
                                            if (_pinError != null) {
                                              setState(() {
                                                _pinError = null;
                                              });
                                            }
                                            if (pin != null &&
                                                pin.length == 4) {
                                              _validatePin();
                                            }
                                          },
                                        ),
                                        if (_pinError != null)
                                          Padding(
                                            padding: EdgeInsets.only(top: 4.h),
                                            child: Text(
                                              _pinError!,
                                              style: TextStyle(
                                                fontSize: isTablet
                                                    ? 5.sp
                                                    : 10.sp,
                                                color: Colors.red,
                                              ),
                                            ),
                                          ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            GestureDetector(
                                              onTap: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        ForgotPassword(),
                                                  ),
                                                );
                                              },
                                              child: Text(
                                                'Forgot PIN?',
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 6.sp
                                                      : 12.sp,
                                                  color: const Color(
                                                    0xFF454E3F,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 6.h),
                              SizedBox(height: 16.h),
                              Consumer<LoginProvider>(
                                builder: (context, loginProv, child) {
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
                                      onPressed: loginProv.isLoading
                                          ? null
                                          : _onLoginPressed,
                                      child: loginProv.isLoading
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
                                              'Login',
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
