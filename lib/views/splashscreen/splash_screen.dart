import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../login/login_screen.dart';
import '../startup_screen/startup_scrrens.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;

  static const _animDuration = Duration(milliseconds: 1100);
  static const _holdDuration = Duration(milliseconds: 600);
  static const _totalDelay = Duration(milliseconds: 1800);

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: _animDuration);

    _opacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _scale = Tween<double>(
      begin: 0.92,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    Future.delayed(const Duration(milliseconds: 500));
    _controller.forward();
    Future.delayed(_holdDuration);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenTypeLayout.builder(
      mobile: (_) => _buildSplash(context, isTablet: false),
      tablet: (_) => _buildSplash(context, isTablet: true),
    );
  }

  Widget _buildSplash(BuildContext context, {required bool isTablet}) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/splash_bg.png"),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          left: true,
          right: true,
          top: true,
          bottom: true,
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _opacity.value,
                      child: Transform.scale(scale: _scale.value, child: child),
                    );
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 40.h),
                      Image.asset(
                        'assets/images/int.png',
                        width: isTablet ? 185.w : 195.w,
                        height: isTablet ? 145.h : 155.h,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 20.h,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FractionallySizedBox(
                        widthFactor: 0.99,
                        child: SizedBox(
                          height: isTablet ? 30.h : 32.h,
                          child: ElevatedButton(
                            onPressed: () async {
                              try {
                                await pushReplacementFast(context,
                                  const StartupScreen(),
                                  ms: 100,
                                );
                                debugPrint(
                                  'Splash -> Startup navigation: ',
                                );
                              } catch (e, st) {
                                debugPrint(
                                  'Splash -> Startup navigation failed: $e\n$st',
                                );
                                await pushReplacementFast(
                                  context,
                                  const LoginScreen(),
                                  ms: 100,
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF75985E),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5.r),
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            child: Text(
                              'Get Started',
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        '© 2025 Intellistay Solutions',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: MediaQuery.of(context).padding.bottom),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
