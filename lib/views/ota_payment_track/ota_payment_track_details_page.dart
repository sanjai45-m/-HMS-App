import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart'; // Add this for SdkInt
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:hms_backoffice/views/expenses/update_expenses_screen.dart';
import 'package:hms_backoffice/views/ota_payment_track/update_ota_payment_track_screen.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../core/utils/constant.dart';
import '../../models/expense/expense_list_model.dart';
import '../../models/ota_payment_track/ota_payment_track_list_model.dart';
import '../../providers/expense/delete_expense_provider.dart';
import '../../providers/expense/expense_list_provider.dart';

class OtaPaymentDetailsScreen extends StatelessWidget {
  final OtaPaymentModel payment;
  final bool canEditAndDelete;

  const OtaPaymentDetailsScreen({
    super.key,
    required this.payment,
    required this.canEditAndDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final bool isTablet =
            sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return Scaffold(
          backgroundColor: const Color(0xFFF4F5F4),
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(120.h),
            child: Container(
              decoration: const BoxDecoration(color: Color(0xFF75985E)),
              padding: EdgeInsets.only(
                top: 45.h,
                left: 12.w,
                right: 12.w,
                bottom: 5.h,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: SizedBox(
                      height: isTablet ? 20.h : 28.h,
                      width: isTablet ? 20.w : 28.w,
                      child: Image.asset(
                        'assets/images/white_back_button.png',
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      "OTA Payment Details",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 8.sp : 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(width: isTablet ? 20.w : 28.w),
                ],
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _card(
                  isTablet,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                payment.bankName,
                                style: TextStyle(
                                  fontSize: isTablet ? 9.sp : 13.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                _formatDate(payment.paymentDate),
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 11.sp,
                                  color: const Color(0xFF8A8A8A),
                                ),
                              ),
                            ],
                          ),
                          if (canEditAndDelete) ...[
                          _assetButton(
                            asset: 'assets/images/edit.png',
                            label: 'Edit',
                            color: const Color(0xFF1976D2),
                            onTap: () async {
                              final updated = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => UpdateOtaPaymentTrackScreen(
                                    payment: payment,
                                  ),
                                ),
                              );
                              if (updated == true) {
                                Navigator.pop(context, true);
                              }
                            },
                            isTablet: isTablet,
                          ),]
                        ],
                      ),
                      SizedBox(height: 12.h),
                      CustomPaint(
                        painter: DottedLinePainter(),
                        child: SizedBox(width: double.infinity, height: 1),
                      ),
                      SizedBox(height: 12.h),

                      Wrap(
                        spacing: 10.w,
                        runSpacing: 12.h,
                        children: [
                          SizedBox(
                            width: isTablet ? 140.w : 110.w,
                            child: _detailItem(
                              title: "Amount",
                              value: "₹ ${payment.amount.toStringAsFixed(2)}",
                              valueColor: Colors.black,
                              isTablet: isTablet,
                            ),
                          ),
                          SizedBox(
                            width: isTablet ? 140.w : 110.w,
                            child: _detailItem(
                              title: "Payment Type",
                              value: payment.paymentType,
                              isTablet: isTablet,
                            ),
                          ),
                          SizedBox(
                            width: isTablet ? 140.w : 110.w,
                            child: _detailItem(
                              title: "Source",
                              value: payment.source,
                              isTablet: isTablet,
                            ),
                          ),
                        ],
                      ),


                      SizedBox(height: 14.h),

                      // Bank Details
                      Text(
                        "Bank Details",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        "Bank Name: ${payment.bankName}",
                        style: TextStyle(fontSize: isTablet ? 7.sp : 11.sp),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        "Account No: ${payment.bankAccountNo}",
                        style: TextStyle(fontSize: isTablet ? 7.sp : 11.sp),
                      ),

                      if (payment.remarks.isNotEmpty) ...[
                        SizedBox(height: 12.h),
                        Text(
                          "Remarks",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          payment.remarks,
                          style: TextStyle(fontSize: isTablet ? 7.sp : 11.sp),
                        ),
                      ],
                    ],
                  ),
                ),

                if (payment.documents.isNotEmpty) ...[
                  SizedBox(height: 12.h),
                  Text(
                    "Documents",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  ...payment.documents.map(
                        (doc) => Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: _documentTile(
                        context: context,
                        fileUrl: BaseUrl.imageUrl + doc.documentPath,
                        isTablet: isTablet,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

        );
      },
    );
  }
  Widget _detailItem({
    required String title,
    required String value,
    Color? valueColor,
    required bool isTablet,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 11.sp,
            color: const Color(0xFF63687D),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w600,
            color: valueColor ?? Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _card(bool isTablet, {required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: child,
    );
  }

  Widget _infoCard(String title, String value, bool isTablet) {
    return _card(
      isTablet,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              color: const Color(0xFF63687D),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            value,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _assetButton({
    required String asset,
    required String label,
    required Color color,
    required VoidCallback onTap,
    required bool isTablet,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 8.w,
          vertical: isTablet ? 3.h : 6.h,
        ),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(5.r),
        ),
        child: Row(
          children: [
            Image.asset(asset, width: 12.w, height: 12.h, color: color),
            SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 10.sp,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _documentTile({
    required BuildContext context,
    required String fileUrl,
    required bool isTablet,
  }) {
    final fileName = fileUrl.split('/').last;
    return GestureDetector(
      onTap: () {
        final isPdf = fileUrl.toLowerCase().endsWith('.pdf');
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => isPdf
                ? PdfViewerScreen(
              pdfUrl: fileUrl,
              title: fileName,
              isTablet: isTablet,
            )
                : FullScreenImageViewer(
              imageUrl: fileUrl,
              title: fileName,
              isTablet: isTablet,
            ),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(isTablet ? 10.w : 12.w),
              decoration: BoxDecoration(
                color: const Color(0xffF9F9F9),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: const Color(0xffE9E9E9)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        'assets/images/file.png',
                        width: isTablet ? 20.w : 24.w,
                        height: isTablet ? 20.h : 24.h,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          fileName,
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 13.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Padding(
                    padding: EdgeInsets.only(left: 36.w),
                    child: Text(
                      "Click to view",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: const Color(0xffE85829),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }



  String _formatDate(DateTime? date) {
    if (date == null) return "-";
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }
}

class DottedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD9D9D9)
      ..strokeWidth = 1;
    const dashWidth = 4;
    const dashSpace = 4;
    double startX = 0;
    while (startX < size.width) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class PdfViewerScreen extends StatefulWidget {
  final String pdfUrl;
  final String title;
  final bool isTablet;

  const PdfViewerScreen({
    super.key,
    required this.pdfUrl,
    required this.title,
    required this.isTablet,
  });

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  String? localPath;
  bool _isLoading = true;
  bool _isDownloading = false;

  @override
  void initState() {
    super.initState();
  }


  Future<int?> _getSdkInt() async {
    if (Platform.isAndroid) {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      return androidInfo.version.sdkInt;
    }
    return null;
  }


  String _getCleanPdfFileName(String url) {
    String fileName = url.split('/').last.split('?').first;

    fileName = fileName.replaceAll(RegExp(r'[^\w\s.-]'), '_');

    if (!fileName.toLowerCase().endsWith('.pdf')) {
      if (fileName.contains('.')) {
        fileName = fileName.substring(0, fileName.lastIndexOf('.'));
      }
      fileName = '$fileName.pdf';
    }

    return fileName;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(widget.isTablet ? 50.h : kToolbarHeight),
        child: AppBar(
          backgroundColor: const Color(0xFF75985E),
          elevation: 0,
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          flexibleSpace: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                top: widget.isTablet ? 8.h : 0,
              ),
              child: Row(
                children: [
                  // Back Button
                  SizedBox(
                    width: widget.isTablet ? 30.w : 40.w,
                    child: Padding(
                      padding: EdgeInsets.only(left: widget.isTablet ? 8.w : 12.w),
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Image.asset(
                          'assets/images/white_back_button.png',
                          fit: BoxFit.contain,
                          height: widget.isTablet ? 18.h : 24.h,
                        ),
                      ),
                    ),
                  ),
                  // Title
                  Expanded(
                    child: Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: widget.isTablet ? 8.sp : 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF75985E)))
          : PDFView(
        filePath: localPath,
        enableSwipe: true,
        swipeHorizontal: false,
        autoSpacing: false,
        pageFling: false,
        backgroundColor: Colors.grey,
      ),
    );
  }
}

class FullScreenImageViewer extends StatefulWidget {
  final String imageUrl;
  final String title;
  final bool isTablet;

  const FullScreenImageViewer({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.isTablet,
  });

  @override
  State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
  bool _isDownloading = false;

  Future<int?> _getSdkInt() async {
    if (Platform.isAndroid) {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      return androidInfo.version.sdkInt;
    }
    return null;
  }


  String _getCleanImageFileName(String url) {
    String fileName = url.split('/').last.split('?').first;

    if (fileName.toLowerCase().endsWith('.pdf')) {
      fileName = fileName.substring(0, fileName.length - 4);
    }

    final lowerName = fileName.toLowerCase();
    if (!lowerName.endsWith('.jpg') &&
        !lowerName.endsWith('.jpeg') &&
        !lowerName.endsWith('.png') &&
        !lowerName.endsWith('.webp')) {
      if (fileName.contains('.')) {
        fileName = fileName.substring(0, fileName.lastIndexOf('.'));
      }
      fileName = '$fileName.jpg';
    }

    return fileName;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(widget.isTablet ? 50.h : kToolbarHeight),
        child: AppBar(
          backgroundColor: const Color(0xFF75985E),
          elevation: 0,
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          flexibleSpace: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                top: widget.isTablet ? 8.h : 0,
              ),
              child: Row(
                children: [
                  // Back Button
                  SizedBox(
                    width: widget.isTablet ? 30.w : 40.w,
                    child: Padding(
                      padding: EdgeInsets.only(left: widget.isTablet ? 8.w : 12.w),
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Image.asset(
                          'assets/images/white_back_button.png',
                          fit: BoxFit.contain,
                          height: widget.isTablet ? 18.h : 24.h,
                        ),
                      ),
                    ),
                  ),
                  // Title
                  Expanded(
                    child: Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: widget.isTablet ? 8.sp : 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Center(
        child: InteractiveViewer(
          clipBehavior: Clip.none,
          minScale: 0.5,
          maxScale: 5.0,
          child: Image.network(
            widget.imageUrl,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            },
            errorBuilder: (context, error, stackTrace) => const Center(
              child: Text(
                'Unable to load image',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Color _getStatusColor(String? status) {
  if (status == null) return Colors.grey;

  final trimmedStatus = status.trim().toLowerCase();

  if (trimmedStatus == 'active') {
    return Colors.green;
  } else if (trimmedStatus == 'inactive') {
    return Colors.red;
  } else {
    return Colors.grey;
  }
}