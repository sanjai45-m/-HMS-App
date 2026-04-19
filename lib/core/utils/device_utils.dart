import 'package:flutter/material.dart';
import 'package:responsive_builder/responsive_builder.dart';

class DeviceUtils {
  static bool isMobile(BuildContext context) =>
      getDeviceType(MediaQuery.of(context).size) == DeviceScreenType.mobile;

  static bool isTablet(BuildContext context) =>
      getDeviceType(MediaQuery.of(context).size) == DeviceScreenType.tablet;

  static double fontSize(BuildContext context,
      {double mobile = 14, double tablet = 12, double desktop = 10}) {
    if (isMobile(context)) return mobile;
    if (isTablet(context)) return tablet;
    return desktop;
  }

  static double spacing(BuildContext context,
      {double mobile = 8, double tablet = 6, double desktop = 4}) {
    if (isMobile(context)) return mobile;
    if (isTablet(context)) return tablet;
    return desktop;
  }
}
