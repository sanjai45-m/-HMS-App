import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pdfx/pdfx.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/helpers.dart';
import '../../models/stay_view/stay_view_model.dart';
import 'edit_guest_details.dart';

class GuestInformationCard extends StatelessWidget {
  final RoomDetail room;
  const GuestInformationCard({super.key, required this.room});

  bool isPdf(String? url) {
    if (url == null || url.isEmpty) return false;
    return url.toLowerCase().endsWith('.pdf');
  }

  @override
  Widget build(BuildContext context) {
    final reservation = room.reservation;
    final guest = reservation?.customerDetailDto;
    final bool isTablet = ScreenUtil().screenWidth > 600;

    if (reservation == null ||
        guest == null ||
        room.roomStatus.contains("Clean")) {
      return const SizedBox.shrink();
    }

    void showIdProofDialog(
      BuildContext context,
      List<StayViewDocumentDetails> documents,
    ) {
      showDialog(
        context: context,
        barrierDismissible: true,
        barrierColor: Colors.transparent,
        builder: (_) {
          return Dialog(
            backgroundColor: Colors.black,
            insetPadding: EdgeInsets.all(16.w),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Stack(
              children: [
                SizedBox(
                  height: 420.h,
                  child: PageView.builder(
                    itemCount: documents.length,
                    itemBuilder: (context, index) {
                      final doc = documents[index];
                      final url = '${BaseUrl.imageUrl}${doc.documentUrl}';

                      if (isPdf(doc.documentUrl)) {
                        return PdfView(
                          controller: PdfController(
                            document: PdfDocument.openData(
                              NetworkAssetBundle(
                                Uri.parse(url),
                              ).load(url).then((v) => v.buffer.asUint8List()),
                            ),
                          ),
                        );
                      }

                      return PhotoView(
                        imageProvider: NetworkImage(url),
                        backgroundDecoration: const BoxDecoration(
                          color: Colors.black,
                        ),
                        errorBuilder: (_, __, ___) => Center(
                          child: Text(
                            'No document available',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                Positioned(
                  top: 6.h,
                  right: 6.w,
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: EdgeInsets.all(6.w),
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: 18.sp,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    final hasValidDoc =
        guest.documents.isNotEmpty &&
        guest.documents.any(
          (d) => d.documentUrl != null && d.documentUrl!.trim().isNotEmpty,
        );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: isTablet ? 30.w : 40.w,
                width: isTablet ? 30.w : 40.w,
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F3F5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person,
                  size: isTablet ? 10.sp : 20.sp,
                  color: const Color(0xFF8895A1),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      guest.customerName,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6.h),

                    if (guest.mobile > 0)
                      Row(
                        children: [
                          Icon(
                            Icons.phone,
                            size: isTablet ? 10.sp : 16.sp,
                            color: const Color(0xFF8895A1),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            '+91 ${guest.mobile}',
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              color: const Color(0xFF8895A1),
                            ),
                          ),
                        ],
                      ),
                    SizedBox(height: 6.h),

                    /// Email
                    if (guest.email.isNotEmpty)
                      Row(
                        children: [
                          Icon(
                            Icons.mail,
                            size: isTablet ? 12.sp : 16.sp,
                            color: const Color(0xFF8895A1),
                          ),
                          SizedBox(width: 8.w),
                          SizedBox(
                            width: 200.w,
                            child: Text(
                              guest.email,
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                overflow: TextOverflow.ellipsis,
                                color: const Color(0xFF8895A1),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),

              InkWell(
                onTap: () {
                  if (room.reservation == null) {
                    ToastService.showError(context, "Guest details can only be edited for active stays");
                    Navigator.pop(context);
                    return;
                  }
                  pushFast(context, EditGuestDetailScreen(room: room), ms: 100);
                },
                child: Icon(
                  Icons.edit,
                  size: isTablet ? 10.sp : 20.sp,
                  color: const Color(0xFF2263ED),
                ),
              ),
            ],
          ),

          if (hasValidDoc) ...[
            SizedBox(height: 7.h),
            GestureDetector(
              onTap: () {
                showIdProofDialog(context, guest.documents);
              },
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: isTablet ? 4.h : 8.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF6FD),
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/schedule_housekeeping.png',
                      height: isTablet ? 10.sp : 18.sp,
                    ),
                    SizedBox(width: 10.w),
                    Text(
                      "View ID Proof",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: const Color(0xFF2263ED),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
