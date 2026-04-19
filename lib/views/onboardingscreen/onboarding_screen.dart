import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/helpers.dart';
import '../login/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<Map<String, String>> _pages = [
    {
      "image": "assets/images/grp4.png",
      "title": "Welcome to Your New Dashboard",
      "subtitle":
          "Get a complete, real-time overview of your hotel's performance. Track check-ins, manage departures, and monitor revenue with powerful, easy-to-read metrics, all in one place.",
    },
    {
      "image": "assets/images/grp5.png",
      "title": "Manage Every Stay with Precision",
      "subtitle":
          "From a quick room transfer to a multi-room reservation, our system simplifies every guest interaction. Handle check-ins, check-outs, and service requests with a seamless, intuitive workflow.",
    },
    {
      "image": "assets/images/grp6.png",
      "title": "Optimize Your Operations, Effortlessly",
      "subtitle":
          "Streamline your hotel management from top to bottom. Our suite of tools, from housekeeping coordination to dynamic pricing, ensures maximum efficiency and profitability for your entire business.",
    },
  ];

  void _nextPage() {
    if (_currentIndex < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeIn,
      );
    } else {
      _goToLogin();
    }
  }

  void _goToLogin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);
    pushReplacementFast(context, const LoginScreen(), ms: 100);
  }

  Widget _buildIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pages.length, (index) {
        bool isActive = _currentIndex == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: EdgeInsets.symmetric(horizontal: 4.w),
          height: 6.h,
          width: isActive ? 20.w : 8.w,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xff75985E) : const Color(0xFFD8E3D2),
            borderRadius: BorderRadius.circular(6.r),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ResponsiveBuilder(
          builder: (context, sizingInfo) {
            final isTablet =
                sizingInfo.deviceScreenType == DeviceScreenType.tablet;

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _pages.length,
                      onPageChanged: (index) =>
                          setState(() => _currentIndex = index),
                      itemBuilder: (context, index) {
                        final page = _pages[index];
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: isTablet ? 350.h : null,
                              child: Image.asset(page["image"]!, fit: BoxFit.contain),
                            ),
                            SizedBox(height: 24.h),
                            _buildIndicator(),
                            SizedBox(height: 20.h),
                            Text(
                              page["title"]!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: isTablet ? 10.sp : 16.sp,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFF2E2E2E),
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12.w),
                              child: Text(
                                page["subtitle"]!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: isTablet ? 9.sp : 12.sp,
                                  color: const Color(0xFF5F5F5F),
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Column(
                    children: [
                      ElevatedButton(
                        onPressed: _nextPage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff75985E),
                          minimumSize: Size(
                            double.infinity,
                            isTablet ? 29.h : 32.h,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          _currentIndex == _pages.length - 1
                              ? "Login"
                              : "Continue",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: isTablet ? 8.sp : 14.sp,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _goToLogin,
                        child: Text(
                          "Skip",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 14.sp,
                            color: const Color(0xff75985E),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
