import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

Future<void> showNewDatePicker({
  DateTime? value,
  DateTime? firstDate,
  DateTime? lastDate,
  required Function(DateTime) onChanged,
  TextEditingController? controller,
  required BuildContext context,
}) async {
  final initialDate = value ?? DateTime.now();
  final firstDateValue = firstDate ?? DateTime.now();
  final lastDateValue = lastDate ?? DateTime(2100);

  final pickedDate = await showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: firstDateValue,
    lastDate: lastDateValue,
    useRootNavigator: false,

    builder: (context, child) {
      return Center(
        child: SizedBox(
          height: 420.h,
          child: Transform.scale(
            scale: 0.85,
            child: Theme(
              data: Theme.of(context).copyWith(
                dialogBackgroundColor: Colors.white,
                colorScheme: const ColorScheme.light(
                  primary: Color(0xFF75985E),
                  onPrimary: Colors.white,
                  onSurface: Colors.black,
                ),
                textButtonTheme: TextButtonThemeData(
                  style: TextButton.styleFrom(foregroundColor: Colors.black),
                ),
              ),
              child: child!,
            ),
          ),
        ),
      );
    },
  );

  if (pickedDate == null) return;

  final currentTime = TimeOfDay.now();
  final finalDateTime = DateTime(
    pickedDate.year,
    pickedDate.month,
    pickedDate.day,
    currentTime.hour,
    currentTime.minute,
  );

  controller?.text = DateFormat('dd-MM-yyyy').format(pickedDate);
  onChanged(finalDateTime);
}

Widget buildDateColumn({required String label, required DateTime? date}) {

  final isTablet = ScreenUtil().screenWidth > 600;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              color: const Color(0xFF9299A4),
            ),
          ),
          const Spacer(),
          Image.asset(
            'assets/images/dircal.png',
            width: isTablet ? 12.w : 16.w,
            height: isTablet ? 12.h : 16.h,
            fit: BoxFit.contain,
          ),
        ],
      ),
      SizedBox(height: isTablet ? 4.h : 2.h),
      Text(
        date != null ? DateFormat('dd-MM-yyyy').format(date) : "Select Date",
        style: TextStyle(
          fontSize: isTablet ? 7.sp : 12.sp,
          fontWeight: FontWeight.w600,
          color: date != null ? Colors.black : Colors.grey.shade400,
        ),
      ),
      if (date != null) ...[
        SizedBox(height: isTablet ? 2.h : 1.h),
        Text(
          DateFormat('hh:mm a').format(date),
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 11.sp,
            color: const Color(0xFF6E7B8E),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ],
  );
}

Widget buildDirectWalkInDropdown({
  required String label,
  String? value,
  required List<String> items,
  required Function(String?) onChanged,
  String? iconPath,
  double? labelFontSize,
  double? arrowIconSize,
  bool isRequired = false,
  FontWeight labelFontWeight = FontWeight.w500,
  FontWeight valueFontWeight = FontWeight.w600,
  Color labelColor = const Color(0xFF3A3C43),
  Color valueColor = const Color(0xFF6F7176),
  bool enabled = true,
}) {
  final ValueNotifier<bool> isOpen = ValueNotifier(false);
  final isTablet = ScreenUtil().screenWidth > 600;
  return ValueListenableBuilder<bool>(
    valueListenable: isOpen,
    builder: (context, opened, _) {
      final uniqueItems = items.toSet().toList();

      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              if (iconPath != null) ...[
                Image.asset(
                  iconPath,
                  width: isTablet ? 14.w : 18.w,
                  height: isTablet ? 14.h : 18.h,
                  fit: BoxFit.contain,
                ),
                SizedBox(width: 6.w),
              ],
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      color: labelColor,
                      fontWeight: labelFontWeight,
                    ),
                  ),
                  if (isRequired)
                    Padding(
                      padding: EdgeInsets.only(left: 3.w),
                      child: Text(
                        "*",
                        style: TextStyle(color: Colors.red, fontSize: 13.sp),
                      ),
                    ),
                ],
              ),
            ],
          ),
          Expanded(
            child: AbsorbPointer(
              absorbing: !enabled,
              child: Opacity(
                opacity: enabled ? 1 : 0.4,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton2<String>(
                    value: value,
                    isExpanded: true,
                    dropdownStyleData: DropdownStyleData(
                      maxHeight: 180.h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    buttonStyleData: ButtonStyleData(
                      height: 28.h,
                      padding: EdgeInsets.symmetric(horizontal: 3.w),
                      decoration: const BoxDecoration(
                        color: Colors.transparent,
                      ),
                    ),
                    iconStyleData: IconStyleData(
                      icon: Icon(
                        opened
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: Colors.black,
                        size: arrowIconSize ?? (isTablet ? 8.sp : 20.sp),
                      ),
                    ),
                    hint: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'Select',
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: valueFontWeight,
                          color: valueColor,
                        ),
                      ),
                    ),
                    items: uniqueItems
                        .map(
                          (item) => DropdownMenuItem<String>(
                            value: item,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 6.h,
                                horizontal: 4.w,
                              ),
                              child: Text(
                                item,
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  color: const Color(0xff383A41),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    selectedItemBuilder: (context) {
                      return uniqueItems.map((item) {
                        return Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            item,
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              fontWeight: valueFontWeight,
                              color: valueColor,
                            ),
                          ),
                        );
                      }).toList();
                    },
                    onChanged: enabled
                        ? (newValue) {
                            onChanged(newValue);
                            isOpen.value = false;
                          }
                        : null,
                    onMenuStateChange: (open) {
                      if (enabled) isOpen.value = open;
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

Widget buildGuestField({
  required String icon,
  required String label,
  required String hint,
  TextEditingController? controller,
  bool isNumber = false,
  Function(String)? onChanged,
  FocusNode? focusNode,
}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Image.asset(icon, width: 18.w, height: 18.h, fit: BoxFit.contain),
      SizedBox(width: 10.w),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12.sp, color: const Color(0xFF9299A4)),
            ),
            SizedBox(height: 3.h),
            TextField(
              focusNode: focusNode,
              controller: controller,
              onChanged: onChanged,
              keyboardType: isNumber
                  ? TextInputType.number
                  : TextInputType.text,
              inputFormatters: isNumber
                  ? [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}'),
                      ),
                    ]
                  : [],
              style: TextStyle(
                fontSize: 13.sp,
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: 12.sp,
                  color: const Color(0xFF4B5563),
                ),
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
