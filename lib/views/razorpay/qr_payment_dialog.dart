import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class RazorpayQrView extends StatelessWidget {
  final String imageUrl;
  const RazorpayQrView({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        color: Colors.white,
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 33.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE8E8E8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text(
                      "Cancel",
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Color(0xff3D3838),
                      ),
                    ),
                  ),
                ),
              ),
              // SizedBox(width: 20.w),
              // Expanded(
              //   child: SizedBox(
              //     height: 33.h,
              //     child: ElevatedButton(
              //       style: ElevatedButton.styleFrom(
              //         backgroundColor: const Color(0xFF75985E),
              //         shape: RoundedRectangleBorder(
              //           borderRadius: BorderRadius.circular(8.r),
              //         ),
              //         elevation: 0,
              //       ),
              //       onPressed: () {},
              //       child: Text(
              //         "Other Options",
              //         style: TextStyle(
              //           fontSize: 14.sp,
              //           color: Colors.white,
              //         ),
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ),

      body: Stack(
        children: [
          Positioned.fill(
            top: -40,
            child: _NetworkImageWithShimmer(imageUrl: imageUrl),
          ),
        ],
      ),
    );
  }
}

class _NetworkImageWithShimmer extends StatelessWidget {
  final String imageUrl;
  const _NetworkImageWithShimmer({required this.imageUrl});

  Future<void> _preload(String url, BuildContext context) async {
    final completer = Completer();
    final image = NetworkImage(url);

    image.resolve(const ImageConfiguration()).addListener(
      ImageStreamListener(
            (info, _) {
          completer.complete();
        },
        onError: (error, stack) {
          completer.completeError(error);
        },
      ),
    );

    return completer.future;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _preload(imageUrl, context),
      builder: (context, snapshot) {

        if (snapshot.connectionState != ConnectionState.done) {
          return Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.grey.shade300,
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.qr_code, size: 150.sp, color: Colors.grey),
                SizedBox(height: 20.h),
                Text(
                  "Failed to load QR code image",
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Colors.grey.shade700,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  "Please try again",
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          );
        }

        return Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.qr_code, size: 150.sp, color: Colors.grey),
                  SizedBox(height: 20.h),
                  Text(
                    "Unable to display QR code",
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}









