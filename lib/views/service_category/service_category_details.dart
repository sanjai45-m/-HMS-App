import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/service_category/update_service_category_screen.dart';

import '../../core/utils/helpers.dart';
import '../../models/service_category/service_category_model_response.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class ServiceCategoryDetails extends StatefulWidget {
  final ServiceCategory serviceCategory;
  final bool canEditAndDelete;
  const ServiceCategoryDetails({super.key, required this.serviceCategory,required this.canEditAndDelete,});


  @override
  State<ServiceCategoryDetails> createState() => _ServiceCategoryDetailsState();

}

class _ServiceCategoryDetailsState extends State<ServiceCategoryDetails> {
  String _formatDate(DateTime? date) {
    if (date == null) return "N/A";

    final months = [
      "Jan","Feb","Mar","Apr","May","Jun",
      "Jul","Aug","Sep","Oct","Nov","Dec"
    ];

    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }
  void _showDeleteServiceCategoryBottomSheet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final isTablet = MediaQuery.of(context).size.shortestSide >= 600;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8.sp),
                  topRight: Radius.circular(8.sp),
                ),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: width * 0.05,
                vertical: height * 0.01,
              ).copyWith(top: height * 0.01 + (width * 0.12 / 3)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Delete Service Category",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: height * 0.02),


                  Text(
                    "Are you sure you want to delete this service category?\nThis action cannot be undone.",
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: Colors.grey[700],
                    ),
                  ),
                  SizedBox(height: height * 0.04),


                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE6E6E6),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: EdgeInsets.symmetric(
                              vertical: height * 0.012,
                            ),
                          ),
                          child: Text(
                            "No, Keep",
                            style: TextStyle(
                              color: Colors.black87,
                              fontSize: isTablet ? 8 : 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: width * 0.04),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {

                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD11A2A),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: EdgeInsets.symmetric(
                              vertical: height * 0.012,
                            ),
                          ),
                          child: Text(
                            "Yes, Delete",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isTablet ? 8 : 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: height * 0.02),
                ],
              ),
            ),

            Positioned(
              top: -(width * 0.32 / 2),
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: width * 0.12,
                  height: width * 0.12,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF4A4A4A),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    final isTablet = ScreenUtil().screenWidth > 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F4),
      appBar: GradientAppBar(
        title: widget.serviceCategory.serviceCategoryName ?? '',
      ),
      body: SingleChildScrollView(
        child: Container(
          width: width,
          padding: EdgeInsets.all(width * 0.04),
          color: const Color(0xFFF6F6F6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Container(
                width: width,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.all(width * 0.04),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Column(
                          children: [
                            Row(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget
                                          .serviceCategory
                                          .serviceCategoryName,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                      ),
                                    ),
                                    SizedBox(height: height * 0.005),
                                    // if (widget.serviceCategory.code != null &&
                                    //     widget.serviceCategory.code!.isNotEmpty)
                                    //   Text(
                                    //     widget.serviceCategory.code!,
                                    //     style: TextStyle(
                                    //       fontSize: isTablet ? 7.sp : 12.sp,
                                    //       color: Color(0xFF475CB2),
                                    //     ),
                                    //   ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Spacer(),
                        if (widget.canEditAndDelete)
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {

                                pushFast(
                                  context,
                                  UpdateServiceCategoryScreen(
                                    serviceCategory: widget
                                        .serviceCategory,
                                  ),
                                  ms: 100,
                                );
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: width * 0.025,
                                  vertical: height * 0.006,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECF0FF),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Image.asset(
                                      "assets/images/edit_purple.png",
                                      height: isTablet ? 12.h : 15.h,
                                      width: isTablet ? 12.w : 15.w,
                                    ),
                                    SizedBox(width: width * 0.01),
                                    Text(
                                      "Edit",
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 12.sp,
                                        color: Color(0xFF475CB2),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: height * 0.01),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        const Divider(height: 1, color: Color(0xFFE0E0E0)),
                        SizedBox(height: height * 0.015),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (widget.serviceCategory.description != null &&
                                widget.serviceCategory.description!.isNotEmpty)
                              _infoColumn(
                                context,
                                label: "Description",
                                value: widget.serviceCategory.description!,
                              ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // First Column

                            // Second Column
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Status",
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 13,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  SizedBox(height: height * 0.004),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isTablet
                                          ? width * 0.04
                                          : width * 0.03,
                                      vertical: isTablet
                                          ? height * 0.005
                                          : height * 0.003,
                                    ),
                                    decoration: BoxDecoration(
                                      color: widget.serviceCategory.status
                                          ? const Color(0xFFDFF2D9)
                                          : const Color(0xFFFDE9E9),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      widget.serviceCategory.status
                                          ? "Active"
                                          : "Inactive",
                                      style: TextStyle(
                                        color: widget.serviceCategory.status
                                            ? Colors.green
                                            : const Color(0xFFD92D20),
                                        fontSize: isTablet ? 12 : 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: height * 0.02),


                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _highlightedInfo(
                                label: "Created On",
                                value: _formatDate(widget.serviceCategory.createdDate),
                              ),
                            ),
                            SizedBox(width: width * 0.08),
                            Expanded(
                              child: _highlightedInfo(
                                label: "Last Updated On",
                                value: _formatDate(widget.serviceCategory.updatedDate),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}



Widget _infoColumn(
  BuildContext context, {
  required String label,
  required String value,
}) {
  final isTablet = ScreenUtil().screenWidth > 600;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(
          fontSize: isTablet ? 7.sp : 12.sp,
          color: Colors.black54,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        value,
        style: TextStyle(
          fontSize: isTablet ? 7.sp : 12.sp,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
    ],
  );
}

class _highlightedInfo extends StatelessWidget {
  final String label;
  final String value;
  const _highlightedInfo({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: "$label ",
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 12.sp,
                  color: Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 12.sp,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}

