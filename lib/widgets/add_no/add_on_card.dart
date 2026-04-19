import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/addon/addon_model_with_pagination.dart';
import '../../views/add_on/add_on_detail_screen.dart';

class AddOnCard extends StatelessWidget {
  final AddOnModel addOn;
  final bool canEditAndDelete;

  const AddOnCard({
    super.key,
    required this.addOn,
    required this.canEditAndDelete,
  });

  Color get _statusBg =>
      addOn.status ? const Color(0xFFF4FFF1) : const Color(0xFFFFF1F1);
  Color get _statusBorder =>
      addOn.status ? const Color(0xFFD7F2CD) : const Color(0xFFF8C8C8);
  Color get _statusText =>
      addOn.status ? const Color(0xFF1FA155) : const Color(0xFFD32F2F);

  String _getRoomTypesText(List<MappedAddon> mappedAddons) {
    if (mappedAddons.isEmpty) return 'No room types';

    final allNames = mappedAddons.expand((addon) => addon.names).toList();
    if (allNames.isEmpty) return 'No room types';

    if (allNames.length <= 2) {
      return allNames.join(', ');
    }

    return '${allNames.take(2).join(', ')} +${allNames.length - 2} more';
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddOnDetailScreen(addOn: addOn, canEditAndDelete: canEditAndDelete,),
          ),
        );
      },
      child: Container(
        width: 382.w,
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5.r),
          boxShadow: [
            BoxShadow(
              color: const Color(0x0A000000),
              blurRadius: 25,
              offset: const Offset(0, 4),
              spreadRadius: 0,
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        addOn.addOnName,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp :13.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF121319),
                          height: 1.0,
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, 5),
                        child: Text(
                         '₹ ${addOn.totalPrice}',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp :12.sp,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF1FA155),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 23.h,
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _statusBg,
                    borderRadius: BorderRadius.circular(5.r),
                    border: Border.all(
                      color: _statusBorder,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    addOn.status ? "Active" : "Inactive",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp :10.sp,
                      fontWeight: FontWeight.w600,
                      color: _statusText,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Text(
              addOn.description ?? "No description",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize:isTablet ? 8.sp : 11.sp,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF666666),
              ),
            ),
          ],
        ),
      ),
    );
  }
}