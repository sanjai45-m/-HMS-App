import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../main.dart';
import '../../views/dashboard/dashboard_screen.dart';
import '../../views/dashboard/frontoffice_dashboard_screen.dart';
import '../../views/menu/menu_screen.dart';
import 'constant.dart';

class AppTextStyles {
  static TextStyle baseTextStyle() {
    return GoogleFonts.inter(fontSize: 14.sp, color: Colors.black);
  }

  static TextStyle headingStyle() {
    return baseTextStyle().copyWith(
      fontSize: 15.sp,
      fontWeight: FontWeight.w600,
      color: Color(0xff303030),
    );
  }

  static TextStyle subtitleStyle() {
    return baseTextStyle().copyWith(fontSize: 16.sp, color: Colors.grey[700]);
  }

  static TextStyle buttonTextStyle() {
    return baseTextStyle().copyWith(
      fontWeight: FontWeight.bold,
      color: Colors.white,
      fontSize: 14.sp,
    );
  }
}

// Font Utils
class FontUtils {
  static TextStyle boldText = GoogleFonts.inter(
    fontSize: 16.sp,
    fontWeight: FontWeight.bold,
    color: Colors.black,
  );

  static TextStyle regularText = GoogleFonts.inter(
    fontSize: 14.sp,
    color: Colors.black,
  );

  static TextStyle hintText = GoogleFonts.inter(
    fontSize: 14.sp,
    color: Colors.grey,
  );
}

BuildContext? _ctxOrKey(BuildContext? ctx) =>
    ctx ?? navigatorKey.currentContext;

Future<T?> pushFast<T>(
    BuildContext? ctx,
    Widget page, {
      int ms = 100,
      bool useRootNavigator = false,
    }) {
  final context = _ctxOrKey(ctx);
  if (context == null) return Future.value(null);

  final navigator = useRootNavigator
      ? Navigator.of(context, rootNavigator: true)
      : Navigator.of(context);

  return navigator.push<T>(
    PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: Duration(milliseconds: ms),
      reverseTransitionDuration: Duration(milliseconds: ms),
      transitionsBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}


Future<T?> pushReplacementFast<T>(
  BuildContext? ctx,
  Widget page, {
  int ms = 100,
}) {
  final context = _ctxOrKey(ctx);
  if (context == null) return Future.value(null);
  return Navigator.of(context).pushReplacement<T, T>(
    PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: Duration(milliseconds: ms),
      reverseTransitionDuration: Duration(milliseconds: ms),
      transitionsBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

Future<T?> pushAndRemoveUntilFast<T>(
  BuildContext? ctx,
  Widget page,
  RoutePredicate predicate, {
  int ms = 100,
}) {
  final context = _ctxOrKey(ctx);
  if (context == null) return Future.value(null);
  return Navigator.of(context).pushAndRemoveUntil<T>(
    PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: Duration(milliseconds: ms),
      reverseTransitionDuration: Duration(milliseconds: ms),
      transitionsBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
    predicate,
  );
}

class DashedRRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;
  final BorderRadius borderRadius;

  DashedRRectPainter({
    this.color = const Color(0xffEBEBEB),
    this.strokeWidth = 1,
    this.dashLength = 7.0,
    this.gapLength = 4.0,
    BorderRadius? borderRadius,
  }) : borderRadius = borderRadius ?? BorderRadius.zero;

  @override
  void paint(Canvas canvas, Size size) {
    // Adjust rect so stroke stays fully inside bounds
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    final rrect = RRect.fromRectAndCorners(
      rect,
      topLeft: borderRadius.topLeft,
      topRight: borderRadius.topRight,
      bottomLeft: borderRadius.bottomLeft,
      bottomRight: borderRadius.bottomRight,
    );

    final path = Path()..addRRect(rrect);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = color
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // Uniform dash rendering on all sides
    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final double next = math.min(distance + dashLength, metric.length);
        final dashPath = metric.extractPath(distance, next);
        canvas.drawPath(dashPath, paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedRRectPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dashLength != dashLength ||
        oldDelegate.gapLength != gapLength ||
        oldDelegate.borderRadius != borderRadius;
  }
}

class DashedDivider extends StatelessWidget {
  final double height;
  final Color color;
  final double dashWidth;
  final double dashSpace;

  const DashedDivider({
    Key? key,
    this.height = 1,
    this.color = Colors.grey,
    this.dashWidth = 4,
    this.dashSpace = 4,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.maxWidth;
        final dashCount = (boxWidth / (dashWidth + dashSpace)).floor();

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: height,
              child: DecoratedBox(decoration: BoxDecoration(color: color)),
            );
          }),
        );
      },
    );
  }
}

enum BackAction { pop, goToMenu, goToDashboard,goToFrontDeskDashboard }

Future<void> handleBackAction(BuildContext context, BackAction action) async {
  try {
    switch (action) {
      case BackAction.pop:
        if (Navigator.of(context).canPop()) Navigator.of(context).pop();
        break;

      case BackAction.goToMenu:
        Navigator.of(context).popUntil((route) => route.isFirst);
        pushFast(context, MenuScreen(), ms: 100);
        break;

      case BackAction.goToDashboard:
        Navigator.of(context).popUntil((route) => route.isFirst);
        pushFast(context, DashboardScreen(), ms: 100);
        break;

      case BackAction.goToFrontDeskDashboard:
        Navigator.of(context).popUntil((route) => route.isFirst);
        pushFast(context, FrontOfficeDashboardScreen(), ms: 100);
        break;
    }
  } catch (e) {
    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
  }
}

String formatDateTime(String? dateTimeString) {
  if (dateTimeString == null || dateTimeString.isEmpty) return '--';

  try {
    final parsed = DateTime.parse(dateTimeString);
    final datePart = DateFormat('dd MMM yyyy').format(parsed);
    return '$datePart';
  } catch (e) {
    print("Invalid datetime format: $dateTimeString");
    return '--';
  }
}

String formatShortMonthDate(String? rawDate) {
  if (rawDate == null || rawDate.isEmpty) return '';
  try {
    final parsed = DateTime.parse(rawDate);
    return DateFormat('dd MMM yyyy').format(parsed); // e.g. 26 Oct 2025
  } catch (e) {
    print("Invalid date format: $rawDate -> $e");
    return rawDate;
  }
}

String constructImageUrl(String imagePath) {
  String baseUrl = BaseUrl.imageUrl.trim();
  imagePath = imagePath.trim();

  if (baseUrl.endsWith('/')) baseUrl = baseUrl.substring(0, baseUrl.length - 1);
  if (imagePath.startsWith('/')) imagePath = imagePath.substring(1);

  return '$baseUrl/$imagePath';
}



String formatCurrency(double? v) {
  if (v == null) return '₹0';
  if (v == v.roundToDouble()) return '₹${v.toInt()}';
  final f = NumberFormat.currency(symbol: '₹', decimalDigits: 2, locale: 'en_IN');
  return f.format(v);
}

String formatNumber(double? v, {int decimals = 2}) {
  if (v == null) return '0';
  if (v == v.roundToDouble()) return v.toInt().toString();
  final s = v.toStringAsFixed(decimals);
  return s.replaceFirst(RegExp(r'\.?0+$'), '');
}

double normalizePercent(double? p) {
  if (p == null) return 0.0;
  if (p > 0 && p <= 1) return p * 100.0;
  return p;
}
