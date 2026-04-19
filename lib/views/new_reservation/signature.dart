import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:signature/signature.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class SignatureCaptureScreen extends StatefulWidget {
  final void Function(Uint8List) onSignatureDone;

  const SignatureCaptureScreen({
    super.key,
    required this.onSignatureDone,
  });

  @override
  State<SignatureCaptureScreen> createState() => _SignatureCaptureScreenState();
}

class _SignatureCaptureScreenState extends State<SignatureCaptureScreen> {
  late SignatureController _controller;

  @override
  void initState() {
    super.initState();
    _controller = SignatureController(penStrokeWidth: 2.3);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDonePressed() async {
    if (_controller.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign before saving')),
      );
      return;
    }

    final bytes = await _controller.toPngBytes();
    if (bytes == null) return;
    widget.onSignatureDone(bytes);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    return Scaffold(
      backgroundColor: const Color(0xffF2F4F7),
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 12.w : 16.w,
          vertical: isTablet ? 8.h : 12.h,
        ),
        color: Colors.white,
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: isTablet ? 25.h : 33.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE8E8E8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () => _controller.clear(),
                    child: Text(
                      "Clear",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 14.sp,
                        color: Color(0xff3D3838),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: isTablet ? 14.w : 20.w),
              Expanded(
                child: SizedBox(
                  height: isTablet ? 25.h : 33.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF75985E),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      elevation: 0,
                    ),
                    onPressed: _onDonePressed,
                    child: Text(
                      "Save",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 14.sp,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      appBar: GradientAppBar(
        title: "Digital Signature",
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 10.w : 14.w,
          vertical: isTablet ? 8.h : 12.h,
        ),
        child: Column(
          children: [

            Container(
              padding: EdgeInsets.symmetric(vertical: isTablet ? 8.h : 12.h),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: const Color(0xffE2E5EA)),
              ),
              child: Column(
                children: [
                  Text(
                    "Sign inside the box",
                    style: TextStyle(
                      fontSize:isTablet ? 7.sp :  12.sp,
                      color: const Color(0xff6B7280),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: isTablet ? 10.h : 14.h),

            Expanded(
              child: Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: const Color(0xffD1D5DB)),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                      spreadRadius: 0,
                      color: const Color(0xFF000000).withOpacity(0.05),
                    )
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: Signature(
                    controller: _controller,
                    backgroundColor: const Color(0xffFCFEFF),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

