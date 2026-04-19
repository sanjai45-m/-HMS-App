import 'dart:io';
import 'dart:ui' as ui;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../models/room/room_response_model.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import 'update_room_screen.dart';

class RoomManagementDetailScreen extends StatefulWidget {
  final RoomModel roomData;
  final bool canEditAndDelete;
  const RoomManagementDetailScreen({
    super.key,
    required this.roomData,
    required this.canEditAndDelete,
  });

  @override
  State<RoomManagementDetailScreen> createState() =>
      _RoomManagementDetailScreenState();
}

class _RoomManagementDetailScreenState
    extends State<RoomManagementDetailScreen> {
  final GlobalKey _qrKey = GlobalKey();
  bool _isDownloading = false;

  String get _roomQrData =>
      "${BaseUrl.imageUrl}${widget.roomData.qrCodeFrorRoom}";

  Future<Uint8List?> _captureQrImage() async {
    try {
      RenderRepaintBoundary boundary =
          _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 4.0);
      ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint("QR capture error: $e");
      return null;
    }
  }

  Future<bool> _requestPermission() async {
    if (!Platform.isAndroid) return true;
    final androidInfo = await DeviceInfoPlugin().androidInfo;
    if (androidInfo.version.sdkInt >= 33) {
      return (await Permission.photos.request()).isGranted;
    } else {
      return (await Permission.storage.request()).isGranted;
    }
  }

  static const docsChannel = MethodChannel('app.channel.documents');

  Future<void> _saveQrToFile() async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);

    try {
      // Permission Handling (Same as your Image Viewer logic)
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      if (Platform.isAndroid && androidInfo.version.sdkInt < 29) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          if (!mounted) return;
          ToastService.showError(context, "Storage permission denied");
          return;
        }
      }

      // Capture the QR bytes from the widget
      final Uint8List? pngBytes = await _captureQrImage();
      if (pngBytes == null) throw Exception("QR generation failed");

      // Create a filename
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final fileName = 'Room_QR_${widget.roomData.roomNumber}_$timestamp.png';

      if (Platform.isAndroid) {
        // Use the MethodChannel functionality from your FullScreenImageViewer
        final result = await docsChannel.invokeMethod('saveImageToDownloads', {
          'fileName': fileName,
          'bytes': pngBytes,
        });

        if (!mounted) return;
        if (result is String && result.isNotEmpty) {
          ToastService.showSuccess(context, "QR Code saved to Downloads");
        } else {
          throw Exception("Failed to save via system channel");
        }
      } else if (Platform.isIOS) {
        // iOS Logic (Same as Image Viewer)
        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/$fileName');
        await file.writeAsBytes(pngBytes);

        if (!mounted) return;
        ToastService.showSuccess(context, "QR saved to app documents");

      }
    } catch (e) {
      debugPrint("Save error: $e");
      if (mounted) {
        ToastService.showError(context, "Download failed: ${e.toString()}");
      }
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  Future<void> _shareQr() async {
    try {
      final pngBytes = await _captureQrImage();
      if (pngBytes == null) return;
      final tempDir = await getTemporaryDirectory();
      final file = File(
        '${tempDir.path}/Room_${widget.roomData.roomNumber}.png',
      );
      await file.writeAsBytes(pngBytes);
      await Share.shareXFiles([XFile(file.path)], text: _roomQrData);
    } catch (e) {
      debugPrint("Share error: $e");
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception("Could not open URL");
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return const Color(0xFFE9F9E5);
      case 'inactive':
        return const Color(0xFFFFEBEE);
      default:
        return const Color(0xFFF5F5F5);
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return const Color(0xFF2E7D32);
      case 'inactive':
        return const Color(0xFFD32F2F);
      default:
        return const Color(0xFF757575);
    }
  }

  String _formatDate(String dateString) {
    try {
      if (dateString.isEmpty) return "N/A";
      final DateTime date = DateTime.parse(dateString);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const GradientAppBar(title: "Room Details"),
      body: SafeArea(
        top: false,
        bottom: true,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 14.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.roomData.roomName,
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF121319),
                                  height: 1.0,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                widget.roomData.roomNumber,
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(0xFF6B6E7B),
                                  height: 1.0,
                                ),
                              ),
                            ],
                          ),
                          if (widget.canEditAndDelete)
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        UpdateRoomScreen(room: widget.roomData),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEAF0FF),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset(
                                      "assets/images/edit.png",
                                      height: isTablet ? 10.h : 12.h,
                                      color: const Color(0xFF4A66B1),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      "Edit",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF4A66B1),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Container(height: 1, color: const Color(0xFFE0E0E0)),
                    Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 12.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Description:",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            widget.roomData.description,
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w500,
                              height: 1.5,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            "Status",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              color: const Color(0xFF74777F),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(widget.roomData.status),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              widget.roomData.status,
                              style: TextStyle(
                                color: _getStatusTextColor(
                                  widget.roomData.status,
                                ),
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(height: 14.h),
                          Row(
                            children: [
                              Expanded(
                                child: _buildDate(
                                  "Created On",
                                  _formatDate(widget.roomData.createdDate),
                                ),
                              ),
                              SizedBox(width: 40.w),
                              Expanded(
                                child: _buildDate(
                                  "Last Updated On",
                                  widget.roomData.updatedDate != null
                                      ? _formatDate(
                                          widget.roomData.updatedDate!,
                                        )
                                      : "N/A",
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 0),
                child: Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(top: 8.h),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F1FF),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: Text(
                          "Guest Service QR Code",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Center(
                        child: RepaintBoundary(
                          key: _qrKey,
                          child: Container(
                            width: isTablet ? 80.w : 160.w,
                            height: isTablet ? 100.h : 160.w,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(12.w),
                              child: PrettyQrView.data(
                                data: _roomQrData,
                                decoration: const PrettyQrDecoration(
                                  shape: PrettyQrSmoothSymbol(
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 14.h),
                      _buildWhiteButton(
                        _isDownloading ? "Downloading..." : "Download QR Code",
                        Icons.download,
                        _saveQrToFile,
                        loading: _isDownloading,
                      ),
                      SizedBox(height: 4.h),
                      _buildWhiteButton("Print QR Code", Icons.print, _shareQr),
                      SizedBox(height: 14.h),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: Color(0xFFE2DBF6),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "For Guest Services:",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF72428F),
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              "Guests can scan this QR code to access room services, view restaurant menus, and place food & beverage orders that will be automatically added to their room bill.",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF3B3B3B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "Service URL",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF9F9F9F),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _launchUrl(_roomQrData),
                            child: Row(
                              children: [
                                Text(
                                  "Click to Open",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF693BEE),
                                  ),
                                ),
                                SizedBox(width: 4.w),
                                Icon(
                                  Icons.open_in_new,
                                  color: const Color(0xFF693BEE),
                                  size: isTablet ? 12.sp : 16.sp,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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

  Widget _buildDate(String label, String value) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF4B5563),
          ),
        ),
        SizedBox(height: 3.h),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildWhiteButton(
    String text,
    IconData icon,
    VoidCallback onPressed, {
    bool loading = false,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return ElevatedButton.icon(
      onPressed: loading ? null : onPressed,
      icon: loading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                color: Colors.black,
                strokeWidth: 2,
              ),
            )
          : Icon(icon, color: Colors.black, size: isTablet ? 15.sp : 20.sp),
      label: Text(
        text,
        style: TextStyle(
          color: Colors.black,
          fontSize: isTablet ? 8.sp : 12.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 40),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Colors.black12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        elevation: 0,
      ),
    );
  }
}
