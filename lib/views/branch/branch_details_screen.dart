import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/branch/update_branch_screen.dart';

import '../../core/utils/helpers.dart';
import '../../models/branch/branch_list_response_model.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class BranchDetailScreen extends StatelessWidget {
  final BranchItem branchItem;
  final bool canEditAndDelete;

  const BranchDetailScreen({super.key, required this.branchItem,required this.canEditAndDelete,});

  Color _getStatusBackground() => branchItem.branchIsActive
      ? const Color(0xFFF4FFF1)
      : const Color(0xFFFFF1F1);

  Color _getStatusBorder() => branchItem.branchIsActive
      ? const Color(0xFFD7F2CD)
      : const Color(0xFFF2CDCD);

  Color _getStatusText() => branchItem.branchIsActive
      ? const Color(0xFF1FA155)
      : const Color(0xFFEB3B3B);

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF75985E);
    final textTheme = Theme.of(context).textTheme;
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F4),
      appBar: GradientAppBar(title: branchItem.branchName),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Branch Info",
                        style: TextStyle(
                          fontSize:isTablet ? 8.sp : 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Color(0xff000000),
                        ),
                      ),
                      if (canEditAndDelete)
                      GestureDetector(
                        onTap: () async {
                          final result = await pushFast(context, UpdateBranchScreen(branchItem: branchItem,), ms: 100,);
                          if (result == true) {
                            Navigator.pop(context, true);
                          }
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 6.w : 8.w,
                            vertical: isTablet ? 2.h : 4.h,

                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECF0FF),
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                          child: Row(
                            children: [
                              Image.asset(
                                'assets/images/edit_purple.png',
                                width: isTablet ? 12.w : 15.w,
                                height: isTablet ? 14.h : 16.h,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                "Edit",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF475CB2),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child:
                        branchItem.hotelImageUrl != null &&
                            branchItem.hotelImageUrl!.isNotEmpty
                        ? Image.network(
                            branchItem.hotelImageUrl!,
                            width: double.infinity,
                          height: isTablet ? 90.h : 120.h,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Image.asset(
                              'assets/images/branch_hotel.png',
                              width: double.infinity,
                              height: isTablet ? 90.h : 120.h,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Image.asset(
                            'assets/images/branch_hotel.png',
                            width: double.infinity,
                            height: isTablet ? 90.h : 120.h,
                            fit: BoxFit.cover,
                          ),
                  ),

                  SizedBox(height: 12.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        branchItem.branchName,
                        style: textTheme.bodyLarge?.copyWith(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 7.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusBackground(),
                          borderRadius: BorderRadius.circular(4.r),
                          border: Border.all(
                            color: _getStatusBorder(),
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          branchItem.branchIsActive ? "Active" : "Inactive",
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: isTablet ? 8.sp : 10.sp,
                            fontWeight: FontWeight.w600,
                            color: _getStatusText(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    "${branchItem.branchCode}  |  ${branchItem.roomCount} Rooms",
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      color: const Color(0xFF6B6E7B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset(
                        'assets/images/adds.png',
                        width:  isTablet ? 12.w :17.w,
                        height:  isTablet ? 12.h : 17.h,
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          branchItem.address?.cityName.isNotEmpty == true
                              ? "${branchItem.address!.addressLine1}, ${branchItem.address!.cityName}, ${branchItem.address!.stateName}"
                              : "N/A",
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: const Color(0xFF666666),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 7.h),
                  const Divider(color: Color(0xFFE0E0E0), height: 1),
                  SizedBox(height: 6.h),
                  _buildDetailRow(
                    context,
                    "Total Rooms",
                    branchItem.roomCount.toString(),
                    "GST Number",
                    branchItem.gstnumber.isNotEmpty
                        ? branchItem.gstnumber
                        : "N/A",
                  ),
                  _buildDetailRow(
                    context,
                    "Email",
                    branchItem.email.isNotEmpty ? branchItem.email : "N/A",
                    '',
                    '',
                  ),
                  _buildDetailRow(
                    context,
                    "Contact",
                    branchItem.telephoneNumber.isNotEmpty
                        ? "+${branchItem.countryCode} ${branchItem.telephoneNumber}"
                        : "N/A",
                    '',
                    '',
                  ),
                  _buildDetailRow(
                    context,
                    "Created On",
                    _formatDate(branchItem.createdDate),
                    "Updated On",
                    _formatDate(branchItem.updatedDate ?? ""),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return "${date.day} ${months[date.month - 1]} ${date.year}";
    } catch (_) {
      return "N/A";
    }
  }

  Widget _buildDetailRow(
    BuildContext context,
    String label1,
    String value1,
    String label2,
    String value2,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _buildDetailItem(context, label1, value1)),
          if (label2.isNotEmpty)
            Expanded(child: _buildDetailItem(context, label2, value2)),
        ],
      ),
    );
  }

  Widget _buildDetailItem(BuildContext context, String label, String value) {
    final textTheme = Theme.of(context).textTheme;
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            fontSize: isTablet ? 8.sp : 12.5.sp,
            color: Color(0xff4B5563),
            fontWeight: FontWeight.w400,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          value,
          style: textTheme.bodyMedium?.copyWith(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: Color(0xff000000),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
