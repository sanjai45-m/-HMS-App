import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/services/toaster_message/toast_service.dart';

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

  Future<void> _downloadImage() async {
    setState(() => _isDownloading = true);

    try {
      final response = await http.get(Uri.parse(widget.imageUrl));

      if (response.statusCode != 200) {
        throw Exception("Failed to fetch image: ${response.statusCode}");
      }

      final Uint8List bytes = response.bodyBytes;

      String fileName = _getCleanImageFileName(widget.imageUrl);

      debugPrint('Downloading image with filename: $fileName');

      const docsChannel = MethodChannel('app.channel.documents');

      if (Platform.isAndroid) {
        final sdkInt = await _getSdkInt() ?? 0;

        if (sdkInt < 29) {
          final status = await Permission.storage.request();
          if (!status.isGranted) {
            if (!mounted) return;
            ToastService.showError(context, 'Storage permission denied');
            return;
          }
        }

        final result = await docsChannel.invokeMethod('saveImageToDownloads', {
          'fileName': fileName,
          'bytes': bytes,
        });

        if (!mounted) return;
        if (result is String && result.isNotEmpty) {
          ToastService.showSuccess(context, 'Image saved to Downloads');
        } else {
          ToastService.showError(context, 'Failed to save image');
        }
      } else if (Platform.isIOS) {
        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/$fileName');
        await file.writeAsBytes(bytes);

        if (!mounted) return;
        ToastService.showSuccess(context, "Image saved to app documents");
      }
    } catch (e) {
      debugPrint('Download error: $e');
      if (!mounted) return;
      ToastService.showError(context, "Download failed: ${e.toString()}");
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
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
      appBar: AppBar(
        backgroundColor: const Color(0xFF75985E),
        elevation: 0,
        leadingWidth: 40.w,
        leading: Padding(
          padding: EdgeInsets.only(left: 12.w),
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Image.asset(
              'assets/images/white_back_button.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: Text(
          widget.title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: _isDownloading
                ? SizedBox(
                    width: 20.w,
                    height: 20.w,
                    child: const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : IconButton(
                    onPressed: _downloadImage,
                    icon: Icon(
                      Icons.download,
                      color: Colors.white,
                      size: widget.isTablet ? 16.sp : 22.sp,
                    ),
                  ),
          ),
        ],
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
