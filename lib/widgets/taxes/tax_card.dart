import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/tax/tax_model.dart';
import '../../views/taxes/tax_detail_screen.dart';

class TaxCard extends StatelessWidget {
  final String taxId;
  final String taxName;
  final String percentage;
  final String status;
  final String description;
  final String createdOn;
  final String updatedOn;
  final List<MappedTax> mappedTaxes;
  final bool canEditAndDelete;

  const TaxCard({
    super.key,
    required this.taxId,
    required this.taxName,
    required this.percentage,
    required this.status,
    required this.description,
    required this.createdOn,
    required this.updatedOn,
    required this.mappedTaxes,
    required this.canEditAndDelete,
  });

  Color get _statusBg =>
      status == "Active" ? const Color(0xFFF4FFF1) : const Color(0xFFFFF1F1);
  Color get _statusText =>
      status == "Active" ? const Color(0xFF1FA155) : const Color(0xFFEB3B3B);
  Color get _statusBorderColor =>
      status == "Active" ? const Color(0xFFFFF1F1) : const Color(0xFFF2CDCD);

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TaxDetailScreen(
              taxId: taxId,
              taxName: taxName,
              percentage: percentage,
              status: status,
              description: description,
              createdOn: createdOn,
              updatedOn: updatedOn,
              mappedTaxes: mappedTaxes,
              canEditAndDelete: canEditAndDelete,
            ),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: isTablet ? 5.h :10.h),
        padding: EdgeInsets.symmetric(  horizontal: isTablet ? 10.w : 14.w,
          vertical: isTablet ? 8.h : 12.h,),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5.r),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF000000).withOpacity(0.04),
              blurRadius: 25,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    taxName,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF121319),
                    ),
                  ),
                ),
                Row(
                  children: [
                    _buildBadge(
                      text: percentage,
                      bg: const Color(0xFFFEEABA),
                      color: const Color(0xFF666666),
                      borderColor: const Color(0xFFFFDC8A),
                    ),
                    SizedBox(width: isTablet ? 5.w : 8.w),
                    _buildBadge(
                      text: status,
                      bg: _statusBg,
                      color: _statusText,
                      borderColor: _statusBorderColor,
                    ),
                  ],
                ),
              ],
            ),

            SizedBox(height: isTablet ? 2.h : 3.h),
            Text(
              description.isNotEmpty
                  ? description
                  : "Manage and apply tax percentages.",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF666666),
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge({
    required String text,
    required Color bg,
    required Color color,
    required Color borderColor,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 6.w : 8.w,
        vertical: isTablet ? 2.h : 4.h,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5.r),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: isTablet ? 7.sp : 10.sp,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
