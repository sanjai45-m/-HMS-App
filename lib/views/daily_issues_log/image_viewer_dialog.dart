import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path/path.dart' as path;

class ImageViewerDialog {
  static void show({
    required BuildContext context,
    required File imageFile,
  }) {
    final String extension = path.extension(imageFile.path).toLowerCase();
    final bool isPdf = extension == '.pdf';
    final bool isTablet = ScreenUtil().screenWidth > 600;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(10.w),
          child: Stack(
            children: [
              Container(
                width: isTablet ? 500.w : double.infinity,
                height: MediaQuery.of(context).size.height * (isTablet ? 0.5 : 0.7),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.all(isTablet ? 12.w : 16.w),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: isPdf
                      ? PDFView(
                    filePath: imageFile.path,
                    enableSwipe: true,
                    swipeHorizontal: false,
                    autoSpacing: false,
                    pageFling: false,
                    onError: (error) {
                      print(error.toString());
                    },
                  )
                      : Image.file(
                    imageFile,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(child: Text('Unable to load file'));
                    },
                  ),
                ),
              ),
              Positioned(
                top: 8.w,
                right: 8.w,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: EdgeInsets.all(isTablet ? 3.w : 4.w),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, color: Colors.white, size: isTablet ? 12.w : 20.w),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}