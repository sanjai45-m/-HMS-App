import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/package_category/update_package_category.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class PackageCategoryDetailsScreen extends StatelessWidget {
  final String title;
  final String code;
  final String description;
  final bool isActive;
  final String createdOn;
  final String lastUpdatedOn;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool canEditAndDelete;

  const PackageCategoryDetailsScreen({
    Key? key,
    required this.title,
    required this.code,
    required this.description,
    this.isActive = true,
    required this.createdOn,
    required this.lastUpdatedOn,
    this.onEdit,
    this.onDelete,
    required this.canEditAndDelete,
  }) : super(key: key);

  // void _showDeleteAmenityBottomSheet(BuildContext context) {
  //   final width = MediaQuery.of(context).size.width;
  //   final height = MediaQuery.of(context).size.height;
  //
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     builder: (context) {
  //       return Stack(
  //         clipBehavior: Clip.none,
  //         children: [
  //           Container(
  //             decoration: BoxDecoration(
  //               color: Colors.white,
  //               borderRadius: BorderRadius.only(
  //                 topLeft: Radius.circular(8.sp),
  //                 topRight: Radius.circular(8.sp),
  //               ),
  //             ),
  //             padding: EdgeInsets.symmetric(
  //               horizontal: width * 0.05,
  //               vertical: height * 0.01,
  //             ).copyWith(top: height * 0.01 + (width * 0.12 / 3)),
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               mainAxisSize: MainAxisSize.min,
  //               children: [
  //                 Text(
  //                   "Delete Package Category",
  //                   style: TextStyle(
  //                     fontSize: 18,
  //                     fontWeight: FontWeight.w700,
  //                     color: Colors.black,
  //                   ),
  //                 ),
  //                 SizedBox(height: height * 0.02),
  //                 Text(
  //                   "Are you sure you want to delete this Package Category?This action cannot be undone.",
  //                   textAlign: TextAlign.start,
  //                   style: TextStyle(
  //                     fontSize: 14,
  //                     height: 1.4,
  //                     color: Colors.grey[700],
  //                   ),
  //                 ),
  //                 SizedBox(height: height * 0.04),
  //
  //                 // Buttons
  //                 Row(
  //                   children: [
  //                     Expanded(
  //                       child: ElevatedButton(
  //                         onPressed: () => Navigator.pop(context),
  //                         style: ElevatedButton.styleFrom(
  //                           backgroundColor: const Color(0xFFE6E6E6),
  //                           elevation: 0,
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(8),
  //                           ),
  //                           padding: EdgeInsets.symmetric(
  //                             vertical: height * 0.012,
  //                           ),
  //                         ),
  //                         child: const Text(
  //                           "No, Keep",
  //                           style: TextStyle(
  //                             color: Colors.black87,
  //                             fontSize: 15,
  //                             fontWeight: FontWeight.w500,
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                     SizedBox(width: width * 0.04),
  //                     Expanded(
  //                       child: ElevatedButton(
  //                         onPressed: () {
  //                           // Implement delete logic here
  //                           Navigator.pop(context);
  //                         },
  //                         style: ElevatedButton.styleFrom(
  //                           backgroundColor: const Color(0xFFD11A2A),
  //                           elevation: 0,
  //                           shape: RoundedRectangleBorder(
  //                             borderRadius: BorderRadius.circular(8),
  //                           ),
  //                           padding: EdgeInsets.symmetric(
  //                             vertical: height * 0.012,
  //                           ),
  //                         ),
  //                         child: const Text(
  //                           "Yes, Delete",
  //                           style: TextStyle(
  //                             color: Colors.white,
  //                             fontSize: 15,
  //                             fontWeight: FontWeight.w600,
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //                 SizedBox(height: height * 0.02),
  //               ],
  //             ),
  //           ),
  //           // Close button
  //           Positioned(
  //             top: -(width * 0.32 / 2),
  //             left: 0,
  //             right: 0,
  //             child: Center(
  //               child: Container(
  //                 width: width * 0.12,
  //                 height: width * 0.12,
  //                 decoration: const BoxDecoration(
  //                   shape: BoxShape.circle,
  //                   color: Color(0xFF4A4A4A),
  //                 ),
  //                 child: IconButton(
  //                   icon: const Icon(Icons.close_rounded, color: Colors.white),
  //                   onPressed: () => Navigator.pop(context),
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  Widget _labelText(String text , bool isTablet) {
    return Text(
      text,
      style: TextStyle(fontSize: isTablet ? 8.sp : 13.sp, color: const Color(0xFF38393D)),
    );
  }

  Widget _valueText(String text,bool isTablet) {
    return Text(
      text,
      style: TextStyle(
        fontSize: isTablet ? 8.sp : 13.sp,
        color: Colors.black87,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _statusChip(bool active, bool isTablet) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFF4FFF1) : const Color(0xFFF8EAEA),
        border: active ? Border.all(color: const Color(0xFFD7F2CD)) : null,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        active ? "Active" : "Inactive",
        style: TextStyle(
          color: active ? const Color(0xFF1FA155) : const Color(0xFFD11A2A),
          fontSize: isTablet ? 8.sp : 12.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _infoBlock(String label, String value, bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _labelText(label, isTablet),
        SizedBox(height: 6.h),
        _valueText(value , isTablet),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F4),
      appBar: GradientAppBar(
        title: "Package Category Details",
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(color: Colors.white),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.all(isTablet ? 12.w : width * 0.04),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black87,
                                ),
                              ),
                              SizedBox(height: 6.h),
                              // Text(
                              //   "Code: $code",
                              //   style: TextStyle(
                              //       fontSize: isTablet ? 8.sp : 12.sp,
                              //     color: const Color(0xFF38393D),
                              //   ),
                              // ),
                            ],
                          ),
                        ),

                        if (canEditAndDelete)
                        GestureDetector(
                          onTap: () async {
                            final initial = PackageCategoryModel(
                              id: code,
                              name: title,
                              category: null,
                              description: description,
                              status: isActive,
                            );

                            final result = await Navigator.of(context)
                                .push<PackageCategoryModel>(
                                  MaterialPageRoute(
                                    builder: (_) => UpdatePackageCategory(
                                      initialData: initial,
                                    ),
                                  ),
                                );
                            if (result != null) {
                              if (onEdit != null) onEdit!();
                            }
                          },
                          child: Container(
                            padding: isTablet
                                ? EdgeInsets.symmetric(
                                    horizontal: 8.w,
                                    vertical: 4.h,
                                  )
                                : EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 6.h,
                                  ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECF0FF),
                              borderRadius: BorderRadius.circular(5.r),
                            ),
                            child: Row(
                              children: [
                                Image.asset(
                                  'assets/images/edit_purple.png',
                                  width: isTablet ? 10.w : 16.w,
                                  height: isTablet ? 10.h : 16.h,
                                ),
                                SizedBox(width: isTablet ? 4.w : 6.w),
                                Text(
                                  "Edit",
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 12.sp,
                                    color: const Color(0xFF475CB2),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(width: 10.w),
                        // GestureDetector(
                        //   onTap: () => _showDeleteAmenityBottomSheet(context),
                        //   child: Container(
                        //     padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                        //     decoration: BoxDecoration(
                        //       color: const Color(0xFFFEF3F4),
                        //       borderRadius: BorderRadius.circular(5.r),
                        //     ),
                        //     child: Image.asset('assets/images/delete_icon.png', width: 16.w, height: 16.h),
                        //   ),
                        // ),
                      ],
                    ),
                  ),

                  SizedBox(height: 2.h),
                  const Divider(color: Color(0xFFE0E0E0), height: 1),
                  SizedBox(height: 8.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: isTablet ? 12.w : width * 0.04),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _infoBlock("Description", description , isTablet),
                        SizedBox(height: 14.h),
                        _labelText("Status" , isTablet),
                        SizedBox(height: 8.h),
                        _statusChip(isActive , isTablet),
                        SizedBox(height: 18.h),
                        Row(
                          children: [
                            Expanded(
                              child: _highlightedDateBlock(
                                "Created On",
                                createdOn,
                                isTablet,
                              ),
                            ),
                            SizedBox(width: width * 0.06),
                            Expanded(
                              child: _highlightedDateBlock(
                                "Last Updated On",
                                lastUpdatedOn,
                                isTablet,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: height * 0.02),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  Widget _highlightedDateBlock(String label, String value, bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle( fontSize: isTablet ? 8.sp : 13.sp, color: Colors.black54),
        ),
        SizedBox(height: 6.h),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: Colors.black87,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
