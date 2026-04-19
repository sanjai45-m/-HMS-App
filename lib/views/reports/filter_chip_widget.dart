import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../models/reports_model/ota_model.dart';

class FilterDropdownWidget extends StatelessWidget {
  final String label;
  final List<OtaModel>? otas;
  final OtaModel? selectedOta;
  final Function(OtaModel?)? onOtaSelected;
  final VoidCallback? onTap;
  final bool isLoading;

  const FilterDropdownWidget({
    super.key,
    required this.label,
    this.otas,
    this.selectedOta,
    this.onOtaSelected,
    this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              selectedOta != null ? selectedOta!.otaName : label,
              style: TextStyle(
                fontSize: 12.sp,
                color: selectedOta != null ? Colors.black : Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(width: 8.w),
            Icon(Icons.arrow_drop_down, size: 18.sp, color: Colors.grey[600]),
          ],
        ),
      ),
    );
  }
}
