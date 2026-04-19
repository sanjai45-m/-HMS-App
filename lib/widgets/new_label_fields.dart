import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../core/utils/helpers.dart';

typedef OnDateSelected = void Function(DateTime newDateTime);

Widget buildHypenLabeledField(
  String label,
  String hint, {
  required TextEditingController controller,
  String? hintImagePath,
  Widget? suffixIcon,
  Color? labelColor,
  Color? hintColor,
  bool readOnly = false,
  FocusNode? focusNode,
  EdgeInsets? imagePadding,
  List<TextInputFormatter>? inputFormatters,
  TextInputType keyboardType = TextInputType.text,
  FontWeight labelFontWeight = FontWeight.w500,
  FontWeight valueFontWeight = FontWeight.w400,
  void Function(String)? onChanged,
  List<String>? radioOptions,
  double? horizontalPadding,
  String? selectedRadioValue,
  Function(String?)? onRadioChanged,
  bool isRequired = false,
  int? length,
}) {
  final bool isTablet = ScreenUtil().screenWidth > 600;
  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      if (hintImagePath != null)
        Padding(
          padding: imagePadding ?? EdgeInsets.only(right: 8.w),
          child: Image.asset(
            hintImagePath,
            height: isTablet ? 15.h : 17.h,
            width: isTablet ? 15.w : 17.w,
          ),
        ),

      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    color: labelColor ?? const Color(0xff3A3C43),
                    fontWeight: labelFontWeight,
                  ),
                ),

                if (radioOptions != null && radioOptions.isNotEmpty)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: radioOptions.map((option) {
                      final isSelected = selectedRadioValue == option;
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onRadioChanged?.call(option),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 2.w),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Transform.scale(
                                scale: 0.9,
                                child: Radio<String>(
                                  value: option,
                                  groupValue: selectedRadioValue,
                                  activeColor: const Color(0xFF75985E),
                                  visualDensity: VisualDensity.compact,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  onChanged: onRadioChanged,
                                ),
                              ),
                              Text(
                                option,
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xff3A3C43),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  )
                else
                  Expanded(
                    child: buildHyphenNewLabelField(
                      label: "",
                      hint: hint,
                      controller: controller,
                      suffixIcon: suffixIcon,
                      readOnly: readOnly,
                      hintImagePath: hintImagePath,
                      labelColor: labelColor,
                      hintColor: hintColor,
                      focusNode: focusNode,
                      inputFormatters: inputFormatters,
                      keyboardType: keyboardType,
                      labelFontWeight: labelFontWeight,
                      valueFontWeight: valueFontWeight,
                      onChanged: onChanged,
                      isRequired: isRequired,
                      length: length,
                      horizontalPadding: horizontalPadding,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}

Widget buildDatePickerField({
  required BuildContext context,
  required String label,
  DateTime? value,
  required OnDateSelected onChanged,
  bool isTablet = false,
  TextStyle? labelStyle,
  TextStyle? valueStyle,
  TextEditingController? controller,
  String Function(DateTime?)? displayTextBuilder,
  bool allowFutureDates = false,
  bool isRequired = false,
  bool allowPastDates = true,
}) {
  String _getDisplayText(DateTime? date) {
    if (displayTextBuilder != null) {
      return displayTextBuilder(date) ?? '';
    }
    if (date == null) return 'Select Date';

    String _pad(int n) => n < 10 ? '0$n' : '$n';

    final formattedDate = '${_pad(date.day)}-${_pad(date.month)}-${date.year}';
    final rawHour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final hour = _pad(rawHour);
    final minute = _pad(date.minute);
    final amPm = date.hour < 12 ? 'AM' : 'PM';

    return '$formattedDate | $hour:$minute $amPm';
  }

  Future<void> _showDatePickerAndTime() async {
    final now = DateTime.now();
    final firstDate = DateTime(1900);
    final lastDate = allowFutureDates ? DateTime(now.year + 100) : now;

    final initialDate = value ?? now;

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: allowPastDates ? DateTime(1900) : DateTime.now(),
      lastDate: allowFutureDates ? DateTime(2100) : DateTime.now(),

      initialEntryMode: DatePickerEntryMode.calendarOnly,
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
                    primary: Color(0xFFE85829),
                    onPrimary: Colors.white,
                    onSurface: Colors.black,
                  ),
                  textButtonTheme: TextButtonThemeData(
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF000000),
                    ),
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

    final initialTime = value != null
        ? TimeOfDay.fromDateTime(value)
        : TimeOfDay.now();

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            dialogBackgroundColor: Colors.white,
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF567A3F),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    final TimeOfDay finalTime =
        pickedTime ?? initialTime; // fallback to initial time if canceled

    final finalDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      finalTime.hour,
      finalTime.minute,
    );

    controller?.text =
        "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";

    onChanged(finalDateTime);
  }

  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Row(
        children: [
          Text(
            label,
            style: labelStyle ?? TextStyle(fontSize: isTablet ? 8.sp : 13.sp),
          ),
          if (isRequired) ...[
            Text(
              ' *',
              style: TextStyle(
                color: const Color(0xffEF4444),
                fontSize: isTablet ? 8.sp : 13.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
      Expanded(
        child: GestureDetector(
          onTap: _showDatePickerAndTime,
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: isTablet ? 8.h : 12.h,
              horizontal: isTablet ? 8.w : 1.w,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    _getDisplayText(value),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style:
                        valueStyle ??
                        TextStyle(
                          fontSize: isTablet ? 8.sp : 11.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF727A84),
                        ),
                  ),
                ),
                SizedBox(width: 8.w),
                Image.asset(
                  'assets/images/calendar.png',
                  width: isTablet ? 9.w : 16.w,
                  height: isTablet ? 9.h : 16.h,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

Widget buildrequiredlabel(String label, bool isRequired) {
  final isTablet = ScreenUtil().screenWidth > 600;

  return ConstrainedBox(
    constraints: BoxConstraints(maxWidth: ScreenUtil().screenWidth * 0.42),
    child: RichText(
      softWrap: true,
      text: TextSpan(
        text: label,
        style: AppTextStyles.baseTextStyle().copyWith(
          fontSize: isTablet ? 8.sp : 13.sp,
          color: const Color(0xff121319),
          fontWeight: FontWeight.w500,
        ),
        children: isRequired
            ? [
                TextSpan(
                  text: ' *',
                  style: AppTextStyles.baseTextStyle().copyWith(
                    color: const Color(0xffEF4444),
                    fontSize: isTablet ? 8.sp : 13.sp,
                  ),
                ),
              ]
            : [],
      ),
    ),
  );
}

Widget buildRowField({
  required BuildContext context,
  required String iconPath,
  required String label,
  required TextEditingController controller,
  required String hint,
  TextInputType? keyboardType,
  VoidCallback? onTap,
  bool? isRequired = false,
  bool isTablet = false,
  bool readOnly = false,
  bool suffixicon = false,
  int? length,
  List<TextInputFormatter>? inputformatter,
  String? suffixtext,
}) {
  return Padding(
    padding: EdgeInsets.symmetric(vertical: 4.h),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          iconPath,
          width: isTablet ? 12.w : 18.w,
          height: isTablet ? 12.h : 18.h,
          errorBuilder: (_, __, ___) =>
              const Icon(Icons.no_photography, color: Color(0xFF75985E)),
        ),
        SizedBox(width: 10.w),
        ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: isTablet ? 90.w : 130.w,
            maxWidth: 160.w,
          ),
          child: Row(
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  color: const Color(0xFF333333),
                ),
              ),
              SizedBox(width: 5.w),
              if (isRequired == true) ...[
                Text(
                  '*',
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.baseTextStyle().copyWith(
                    color: const Color(0xffEF4444),
                    fontSize: isTablet ? 8.sp : 13.sp,
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: TextField(
            controller: controller,
            textAlign: TextAlign.right,
            keyboardType: keyboardType,
            readOnly: readOnly || onTap != null,
            onTap: onTap,

            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: isTablet ? 8.sp : 13.sp,
              color: const Color(0xFF2E2E2E),
            ),
            maxLength: length,
            inputFormatters: inputformatter,
            decoration: InputDecoration(
              suffixText: suffixtext,
              isDense: true,
              counterText: '',
              hintText: hint,
              hintStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFF9E9E9E),
                fontSize: isTablet ? 8.sp : 13.sp,
              ),
              suffixIcon: suffixicon == true
                  ? Icon(Icons.keyboard_arrow_down)
                  : null,
              suffixIconConstraints: suffixicon == true
                  ? BoxConstraints(
                      minWidth: isTablet ? 15.w : 1.w,
                      minHeight: isTablet ? 15.h : 20.h,
                    )
                  : null,

              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget buildHyphenDatePickerField({
  required BuildContext context,
  required String label,
  DateTime? value,
  required OnDateSelected onChanged,
  bool isTablet = false,
  TextStyle? labelStyle,
  TextStyle? valueStyle,
  TextEditingController? controller,
  String Function(DateTime?)? displayTextBuilder,
}) {
  String _getDisplayText(DateTime? date) {
    if (displayTextBuilder != null) {
      return displayTextBuilder(date) ?? '';
    }
    if (date == null) return '--Select Date--';

    String _pad(int n) => n < 10 ? '0$n' : '$n';

    final formattedDate = '${_pad(date.day)}-${_pad(date.month)}-${date.year}';
    final rawHour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final hour = _pad(rawHour);
    final minute = _pad(date.minute);
    final amPm = date.hour < 12 ? 'AM' : 'PM';

    return '$formattedDate | $hour:$minute $amPm';
  }

  Future<void> _showDatePicker() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: value ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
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
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF000000),
                    ),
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

    controller?.text =
        "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
    onChanged(finalDateTime);
  }

  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style:
            labelStyle ??
            TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              color: Color(0xff3A3C43),
            ),
      ),
      Expanded(
        child: GestureDetector(
          onTap: _showDatePicker,
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: isTablet ? 8.h : 12.h,
              horizontal: isTablet ? 1.w : 1.w,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  _getDisplayText(value),
                  style:
                      valueStyle ??
                      TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6F7176),
                      ),
                ),
                if (value != null)
                  Padding(
                    padding: EdgeInsets.only(left: 8.w),
                    child: Image.asset(
                      'assets/images/calendar.png',
                      width: isTablet ? 9.w : 16.w,
                      height: isTablet ? 9.h : 16.h,
                      fit: BoxFit.contain,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

Widget buildHyphenDatePickerFieldFutureDates({
  required BuildContext context,
  required String label,
  DateTime? value,
  required OnDateSelected onChanged,
  bool isTablet = false,
  TextStyle? labelStyle,
  TextStyle? valueStyle,
  TextEditingController? controller,
  String Function(DateTime?)? displayTextBuilder,
  DateTime? firstDate, // Add this parameter
  DateTime? lastDate, // Add this parameter
}) {
  final isTablet = ScreenUtil().screenWidth > 600;
  String _getDisplayText(DateTime? date) {
    if (displayTextBuilder != null) {
      return displayTextBuilder(date) ?? '';
    }
    if (date == null) return '--Select Date--';

    String _pad(int n) => n < 10 ? '0$n' : '$n';

    final formattedDate = '${_pad(date.day)}-${_pad(date.month)}-${date.year}';
    final rawHour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final hour = _pad(rawHour);
    final minute = _pad(date.minute);
    final amPm = date.hour < 12 ? 'AM' : 'PM';

    return '$formattedDate | $hour:$minute $amPm';
  }

  Future<void> _showDatePicker() async {
    final initialDate = value ?? DateTime.now();
    final firstDateValue = firstDate ?? DateTime.now();
    final lastDateValue = lastDate ?? DateTime(2100);

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDateValue,
      lastDate: lastDateValue,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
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
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF000000),
                    ),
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

    controller?.text =
        "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";

    onChanged(finalDateTime);
  }

  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style:
            labelStyle ??
            TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              color: Color(0xff3A3C43),
            ),
      ),
      Expanded(
        child: GestureDetector(
          onTap: _showDatePicker,
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: isTablet ? 8.h : 12.h,
              horizontal: isTablet ? 1.w : 1.w,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  _getDisplayText(value),
                  style:
                      valueStyle ??
                      TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6F7176),
                      ),
                ),
                if (value != null)
                  Padding(
                    padding: EdgeInsets.only(left: 8.w),
                    child: Image.asset(
                      'assets/images/calendar.png',
                      width: isTablet ? 9.w : 16.w,
                      height: isTablet ? 9.h : 16.h,
                      fit: BoxFit.contain,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

Widget buildHyphenDatePickerFieldFutureDatesRange({
  required BuildContext context,
  required String label,
  required TextEditingController controller,
  required VoidCallback onTap,
  bool isTablet = false,
  TextStyle? labelStyle,
  TextStyle? valueStyle,
}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style:
            labelStyle ??
            TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              color: const Color(0xff3A3C43),
              fontWeight: FontWeight.w500,
            ),
      ),
      Expanded(
        child: GestureDetector(
          onTap: onTap, // only triggers your date range picker
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: isTablet ? 8.h : 12.h,
              horizontal: isTablet ? 1.w : 1.w,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    controller.text.isEmpty
                        ? "--Select Date Range--"
                        : controller.text,
                    textAlign: TextAlign.end,
                    style:
                        valueStyle ??
                        TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6F7176),
                        ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(left: 8.w),
                  child: Image.asset(
                    'assets/images/calendar.png',
                    width: isTablet ? 9.w : 16.w,
                    height: isTablet ? 9.h : 16.h,
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

Widget buildLabelFieldWithIcon({
  required String label,
  required String hint,
  required TextEditingController controller,
  required String iconPath,
  int maxLines = 1,
  bool obscure = false,
  Widget? suffixIcon,
  bool readOnly = false,
  TextInputType keyboardType = TextInputType.text,
  List<TextInputFormatter>? inputFormatters,
  int? length,
  bool isRequired = true,
  void Function(String)? onChanged,
  bool showField = false,
  VoidCallback? onTapToggle,
  bool enabled = true,
  FocusNode? focusNode,
  String? Function(String?)? validator,
  VoidCallback? onTap,
}) {
  final isTablet = ScreenUtil().screenWidth > 600;
  final double fontSize = isTablet ? 8.sp : 13.sp;
  final double verticalPadding = isTablet ? 6.h : 8.h;
  final double estimatedLineHeight = fontSize * 1.15;

  final double minFieldHeight =
      (estimatedLineHeight * maxLines) + (verticalPadding * 2);

  final fieldWidth = showField
      ? (controller.text.length * (isTablet ? 5.sp : 8.sp) + 20.w).clamp(
          100.w,
          ScreenUtil().screenWidth * 0.5,
        )
      : 140.w;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            children: [
              Image.asset(
                iconPath,
                height: isTablet ? 16.h : 20.h,
                width: isTablet ? 16.w : 20.w,
                fit: BoxFit.contain,
              ),
              SizedBox(width: 6.w),
              buildrequiredlabel(label, isRequired),
            ],
          ),
          Expanded(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: minFieldHeight,
                maxWidth: fieldWidth,
              ),
              child: TextFormField(
                onTap: onTap,
                controller: controller,
                focusNode: focusNode,
                maxLines: maxLines,
                minLines: maxLines == 1 ? 1 : 1,
                obscureText: obscure,
                maxLength: length,
                maxLengthEnforcement: MaxLengthEnforcement.enforced,
                keyboardType: keyboardType,
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp(r'\n')),
                  ...(inputFormatters ?? []),
                ],
                onChanged: onChanged,
                textInputAction: TextInputAction.done,
                enabled: enabled,
                textAlign: TextAlign.end,
                textAlignVertical: TextAlignVertical.center,
                readOnly: readOnly,
                autofocus: false,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: validator,
                style: AppTextStyles.baseTextStyle().copyWith(
                  fontSize: fontSize,
                  height: 1.0,
                  color: Colors.black,
                ),
                decoration: InputDecoration(
                  counterText: "",
                  hintText: hint,
                  isDense: true,
                  hintStyle: AppTextStyles.baseTextStyle().copyWith(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    height: 1.0,
                    color: const Color(0xff727A84),
                    fontWeight: FontWeight.w400,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 2.w : 4.w,
                    vertical: verticalPadding,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  suffixIcon: suffixIcon,
                ),
                onFieldSubmitted: (_) {
                  onTapToggle?.call();
                },
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

Widget buildNewLabelField({
  required String label,
  required String hint,
  required TextEditingController controller,
  int maxLines = 1,
  bool obscure = false,
  Widget? suffixIcon,
  bool readOnly = false,
  TextInputType keyboardType = TextInputType.text,
  List<TextInputFormatter>? inputFormatters,
  int? length,
  bool isRequired = true,
  void Function(String)? onChanged,
  bool showField = false,
  VoidCallback? onTapToggle,
  bool enabled = true,
  FocusNode? focusNode,
  String? hintImagePath,
  String? Function(String?)? validator,
}) {
  final isTablet = ScreenUtil().screenWidth > 600;
  final double fontSize = isTablet ? 8.sp : 13.sp;

  final double verticalPadding = isTablet ? 6.h : 8.h;
  final double estimatedLineHeight = fontSize * 1.15;
  final double minFieldHeight =
      (estimatedLineHeight * maxLines) + (verticalPadding * 2);

  final fieldWidth = showField
      ? (controller.text.length * (isTablet ? 5.sp : 8.sp) + 20.w).clamp(
          100.w,
          ScreenUtil().screenWidth * 0.5,
        )
      : 140.w;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          buildrequiredlabel(label, isRequired),

          Expanded(
            child: TextFormField(
              controller: controller,
              focusNode: focusNode,
              maxLines: maxLines,
              minLines: maxLines == 1 ? 1 : 1,
              obscureText: obscure,
              maxLength: length,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
              keyboardType: keyboardType,
              inputFormatters: [
                FilteringTextInputFormatter.deny(RegExp(r'\n')),
                ...(inputFormatters ?? []),
              ],
              onChanged: onChanged,
              textInputAction: TextInputAction.done,
              enabled: enabled,
              textAlign: TextAlign.end,
              textAlignVertical: TextAlignVertical.center,
              readOnly: readOnly,
              autofocus: false,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: validator,
              style: AppTextStyles.baseTextStyle().copyWith(
                fontSize: fontSize,
                height: 1.0,
              ),
              decoration: InputDecoration(
                counterText: "",
                hintText: hint,
                isDense: true,
                hintStyle: AppTextStyles.baseTextStyle().copyWith(
                  fontSize: isTablet ? 7.sp : 12.sp,
                  height: 1.0,
                  color: const Color(0xff727A84),
                  fontWeight: FontWeight.w400,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 2.w : 4.w,
                  vertical: verticalPadding,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                suffixIcon: suffixIcon,
              ),
              onFieldSubmitted: (_) {
                onTapToggle?.call();
              },
            ),
          ),
        ],
      ),
    ],
  );
}

OutlineInputBorder outlineBorder({
  Color color = const Color(0xFFE2E8F0),
  double width = 1.0,
  required BuildContext context,
  required SizingInformation sizingInfo,
}) {
  final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(isTablet ? 4.r : 10.r),
    borderSide: BorderSide(color: color, width: width),
  );
}

Widget buildCommonDescriptionField({
  required TextEditingController controller,
  String? label,
  String hint = "Add Note/Description",
  bool isRequired = true,
  void Function(String)? onChanged,
  int? maxlines,
  int? maxlength,
}) {
  final isTablet = ScreenUtil().screenWidth > 600;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (label != null) buildRequiredlabel(label, isRequired),
      if (label != null) SizedBox(height: 6.h),
      SizedBox(height: 6.h),
      TextFormField(
        controller: controller,
        maxLines: maxlines ?? 3,
        onChanged: onChanged,
        maxLength: maxlength,

        style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
        decoration: InputDecoration(
          hintText: hint,
          counterText: '',
          hintStyle: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: const Color(0xff727A84),
            fontWeight: FontWeight.w400,
          ),
          filled: true,
          fillColor: const Color(0xFFF5F5F5),
          enabledBorder: outlinesBorder(color: Colors.transparent),
          focusedBorder: outlinesBorder(
            color: const Color(0xFF1B7243),
            width: 1.3.w,
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 12.w,
            vertical: 10.h,
          ),
        ),
      ),
    ],
  );
}

Widget buildLabelField({
  String? label,
  required String hint,
  required TextEditingController controller,
  int maxLines = 1,
  bool obscure = false,
  Widget? suffixIcon,
  Widget? prefixIcon,
  String? prefixImage,
  double? prefixImageWidth,
  double? prefixImageHeight,
  bool readOnly = false,
  TextInputType keyboardType = TextInputType.text,
  List<TextInputFormatter>? inputFormatters,
  int? length,
  bool isRequired = true,
  void Function(String)? onChanged,
  bool enabled = true,
  String? errorText,
}) {
  final isTablet = ScreenUtil().screenWidth > 600;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (label != null) buildRequiredlabel(label, isRequired),
      if (label != null) SizedBox(height: 6.h),
      TextFormField(
        controller: controller,
        maxLines: obscure ? 1 : maxLines,
        maxLengthEnforcement: MaxLengthEnforcement.enforced,

        obscureText: obscure,
        maxLength: length,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        onChanged: onChanged,
        enabled: enabled,
        readOnly: readOnly,
        style: AppTextStyles.baseTextStyle().copyWith(
          fontSize: isTablet ? 8.sp : 13.sp,
        ),
        decoration: InputDecoration(
          counterText: "",
          errorText: errorText,
          errorStyle: TextStyle(
            fontSize: isTablet ? 7.sp : 10.sp,
            color: const Color(0xffB71C1C),
          ),
          filled: true,
          fillColor: const Color(0xFFF5F5F5),
          hintText: hint,

          prefixIcon:
              prefixIcon ??
              (prefixImage != null
                  ? Padding(
                      padding: EdgeInsets.only(left: 10.w, right: 6.w),
                      child: Image.asset(
                        prefixImage,
                        width: prefixImageWidth ?? 16.w,
                        height: prefixImageHeight ?? 16.h,
                        fit: BoxFit.contain,
                      ),
                    )
                  : null),

          prefixIconConstraints: BoxConstraints(
            minWidth: isTablet ? 25.w : 20.w,
            minHeight: 20.h,
          ),
          suffixIcon: suffixIcon,
          suffixIconConstraints: BoxConstraints(
            minHeight: 20.h,
            minWidth: 20.w,
          ),
          hintStyle: AppTextStyles.baseTextStyle().copyWith(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: const Color(0xff727A84),
            fontWeight: FontWeight.w400,
          ),
          isDense: true,
          contentPadding: EdgeInsets.symmetric(
            horizontal: isTablet ? 8.w : 9.w,
            vertical: isTablet ? 5.h : 8.5.h,
          ),
          enabledBorder: outlinesBorder(color: Colors.transparent),
          focusedBorder: outlinesBorder(
            color: const Color(0xFF1B7243),
            width: 1.3.w,
          ),
          errorBorder: outlinesBorder(
            color: const Color(0xffB71C1C),
            width: 1.0.w,
          ),
          focusedErrorBorder: outlinesBorder(
            color: const Color(0xffB71C1C),
            width: 1.3.w,
          ),
        ),
      ),
    ],
  );
}

Widget buildRequiredlabel(String label, bool isRequired) {
  final isTablet = ScreenUtil().screenWidth > 600;
  return RichText(
    text: TextSpan(
      text: label,
      style: AppTextStyles.baseTextStyle().copyWith(
        fontSize: isTablet ? 8.sp : 13.sp,
        color: const Color(0xff121319),
        fontWeight: FontWeight.w500,
      ),
      children: isRequired
          ? [
              TextSpan(
                text: ' *',
                style: AppTextStyles.baseTextStyle().copyWith(
                  color: Color(0xffEF4444),
                  fontSize: isTablet ? 8.sp : 13.sp,
                ),
              ),
            ]
          : [],
    ),
  );
}

Widget buildDescriptionField({
  String? label,
  required String hint,
  required TextEditingController controller,
  int maxLines = 1,
  String? Function(String?)? validator,
  bool obscure = false,
  Widget? suffixIcon,
  bool readOnly = false,
  TextInputType keyboardType = TextInputType.text,
  List<TextInputFormatter>? inputFormatters,
  int? length,
  bool isRequired = true,
  void Function(String)? onChanged,
  bool showField = true,
  VoidCallback? onTapToggle,
  bool enabled = true,
  FocusNode? focusNode,
}) {
  final isTablet = ScreenUtil().screenWidth > 600;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (label != null && label.isNotEmpty)
        if (onTapToggle != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              buildRequiredlabel(label, isRequired),
              GestureDetector(
                onTap: onTapToggle,
                child: Text(
                  showField ? "Hide" : "Tap to Enter",
                  style: AppTextStyles.baseTextStyle().copyWith(
                    color: Color(0xFF64748B),
                    fontSize: isTablet ? 8.sp : 13.sp,
                  ),
                ),
              ),
            ],
          )
        else
          buildRequiredlabel(label, isRequired),

      SizedBox(height: 6.h),

      if (showField)
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          maxLines: maxLines,
          obscureText: obscure,
          maxLength: length,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          onChanged: onChanged,
          enabled: enabled,
          readOnly: readOnly,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          style: AppTextStyles.baseTextStyle().copyWith(
            fontSize: isTablet ? 8.sp : 14.sp,
          ),
          decoration: InputDecoration(
            counterText: "",
            hintText: hint,
            prefixIconConstraints: BoxConstraints(
              minWidth: isTablet ? 25.w : 40.w,
            ),
            suffixIcon: suffixIcon,
            hintStyle: AppTextStyles.baseTextStyle().copyWith(
              fontSize: isTablet ? 8.sp : 13.sp,
              color: const Color(0xff727A84),
              fontWeight: FontWeight.w400,
            ),
            isDense: true,
            contentPadding: EdgeInsets.symmetric(
              horizontal: isTablet ? 8.w : 9.w,
              vertical: isTablet ? 5.h : 8.h,
            ),
            border: outlinesBorder(),
            enabledBorder: outlinesBorder(color: const Color(0xFFE2E8F0)),
            focusedBorder: outlinesBorder(
              color: const Color(0xFF1B7243),
              width: 1.3.w,
            ),
            errorBorder: outlinesBorder(
              color: const Color(0xffB71C1C),
              width: 1.0.w,
            ),
            focusedErrorBorder: outlinesBorder(
              color: const Color(0xffB71C1C),
              width: 1.3.w,
            ),
          ),
        ),
    ],
  );
}

Widget buildNewDropdown<T>({
  required String label,
  required String hint,
  required T? value,
  required List<T> items,
  bool isRequired = true,
  required ValueChanged<T?> onChanged,
  required String Function(T) getItemLabel,
  String? Function(T?)? validator,
  TextEditingController? searchController,
  VoidCallback? onValueChanged,
  bool showField = true,
  VoidCallback? onTapToggle,
}) {
  final isTablet = ScreenUtil().screenWidth > 600;
  final controller = searchController ?? TextEditingController();
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          buildRequiredlabel(label, isRequired),
          GestureDetector(
            onTap: onTapToggle,
            child: Padding(
              padding: EdgeInsets.only(left: 0.w, right: 0.w),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    showField
                        ? (value != null ? getItemLabel(value) : "Hide")
                        : (value != null
                              ? getItemLabel(value)
                              : "Tap to Select"),
                    style: AppTextStyles.baseTextStyle().copyWith(
                      color: (value != null && !showField)
                          ? Colors.black
                          : const Color(0xFF64748B),
                      fontSize: isTablet ? 7.2.sp : 13.sp,
                      fontWeight: (value != null && !showField)
                          ? FontWeight.w500
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      SizedBox(height: 6.h),
      if (showField)
        DropdownButtonHideUnderline(
          child: DropdownButtonFormField2<T>(
            isExpanded: true,
            value: value,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: isTablet ? -8.w : -8.w,
                vertical: isTablet ? -15.h : 0.h,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5.r),
                borderSide: const BorderSide(color: Color(0xffE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5.r),
                borderSide: const BorderSide(color: Color(0xffE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5.r),
                borderSide: const BorderSide(
                  color: Color(0xFF1B7243),
                  width: 1.5,
                ),
              ),
            ),
            hint: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                hint,
                style: AppTextStyles.baseTextStyle().copyWith(
                  fontSize: isTablet ? 7.8.sp : 12.sp,
                  color: const Color(0xff727A84),
                ),
              ),
            ),
            style: AppTextStyles.baseTextStyle().copyWith(
              fontSize: isTablet ? 8.sp : 13.sp,
              color: Colors.black,
            ),
            iconStyleData: const IconStyleData(
              icon: Icon(Icons.keyboard_arrow_down_rounded),
              iconEnabledColor: Color(0xff727A84),
            ),
            items: items.map((item) {
              return DropdownMenuItem<T>(
                value: item,
                child: Text(getItemLabel(item)),
              );
            }).toList(),
            onChanged: (val) {
              onChanged(val);
              if (onValueChanged != null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  onValueChanged();
                });
              }
              if (val != null && onTapToggle != null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  onTapToggle();
                });
              }
            },
            validator: validator,
            buttonStyleData: ButtonStyleData(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              height: isTablet ? 20.h : 37.h,
            ),
            dropdownStyleData: DropdownStyleData(
              maxHeight: 200.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
            menuItemStyleData: MenuItemStyleData(height: 40.h),
            onMenuStateChange: (isOpen) {
              if (!isOpen) controller.clear();
            },
          ),
        ),
    ],
  );
}

Widget buildDropdownWithIcon<T>({
  required String label,
  required String hint,
  required T? value,
  required List<T> items,
  required String iconPath,
  bool isRequired = true,
  required ValueChanged<T?> onChanged,
  required String Function(T) getItemLabel,
  String? Function(T?)? validator,
  TextEditingController? searchController,
  VoidCallback? onValueChanged,
  bool showField = true,
  VoidCallback? onTapToggle,
  double? width,
  bool isSearchable = false,
  String searchHint = "Search...",
}) {
  final isTablet = ScreenUtil().screenWidth > 600;
  final controller = searchController ?? TextEditingController();

  return StatefulBuilder(
    builder: (context, setState) {
      final filteredItems = items.where((item) {
        return getItemLabel(
          item,
        ).toLowerCase().contains(controller.text.toLowerCase());
      }).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Image.asset(
                    iconPath,
                    height: isTablet ? 12.h : 20.h,
                    width: isTablet ? 12.w : 20.w,
                    fit: BoxFit.contain,
                  ),
                  SizedBox(width: 6.w),
                  buildRequiredlabel(label, isRequired),
                ],
              ),
              GestureDetector(
                onTap: onTapToggle,
                child: SizedBox(
                  width: width ?? (isTablet ? 200.w : 160.w),
                  child: Text(
                    showField
                        ? (value != null ? getItemLabel(value) : "Hide")
                        : (value != null
                              ? getItemLabel(value)
                              : "Tap to Select"),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: AppTextStyles.baseTextStyle().copyWith(
                      color: (value != null && !showField)
                          ? Colors.black
                          : const Color(0xFF64748B),
                      fontSize: isTablet ? 7.sp : 13.sp,
                      fontWeight: (value != null && !showField)
                          ? FontWeight.w400
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          if (showField)
            DropdownButtonHideUnderline(
              child: DropdownButtonFormField2<T>(
                isExpanded: true,
                value: value,
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: -8.w,
                    vertical: isTablet ? -15.h : 0.h,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.r),
                    borderSide: const BorderSide(color: Color(0xffE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.r),
                    borderSide: const BorderSide(color: Color(0xffE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.r),
                    borderSide: const BorderSide(
                      color: Color(0xFF1B7243),
                      width: 1.5,
                    ),
                  ),
                ),
                hint: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    isSearchable ? "Search $label" : hint,
                    style: AppTextStyles.baseTextStyle().copyWith(
                      fontSize: isTablet ? 7.8.sp : 12.sp,
                      color: const Color(0xff727A84),
                    ),
                  ),
                ),
                style: AppTextStyles.baseTextStyle().copyWith(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  color: Colors.black,
                ),
                iconStyleData: const IconStyleData(
                  icon: Icon(Icons.keyboard_arrow_down_rounded),
                  iconEnabledColor: Color(0xff727A84),
                ),
                items: filteredItems.isEmpty
                    ? [
                        DropdownMenuItem<T>(
                          enabled: false,
                          value: null,
                          child: Text(
                            "No results found",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              color: const Color(0xff727A84),
                            ),
                          ),
                        ),
                      ]
                    : filteredItems.map((item) {
                        return DropdownMenuItem<T>(
                          value: item,
                          child: Text(getItemLabel(item)),
                        );
                      }).toList(),
                onChanged: (val) {
                  onChanged(val);
                  if (onValueChanged != null) {
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => onValueChanged(),
                    );
                  }
                  if (val != null && onTapToggle != null) {
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => onTapToggle(),
                    );
                  }
                },
                validator: validator,
                buttonStyleData: ButtonStyleData(
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  height: isTablet ? 20.h : 37.h,
                ),
                dropdownStyleData: DropdownStyleData(
                  maxHeight: 200.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 3,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
                dropdownSearchData: isSearchable
                    ? DropdownSearchData(
                        searchController: controller,
                        searchInnerWidgetHeight: isTablet ? 30.h : 38.h,
                        searchInnerWidget: Container(
                          height: isTablet ? 30.h : 38.h,
                          margin: EdgeInsets.only(top: 5.h),
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          child: TextFormField(
                            expands: true,
                            maxLines: null,
                            controller: controller,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 0,
                              ),
                              hintText: searchHint,
                              hintStyle: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                color: const Color(0xff727A84),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.r),
                                borderSide: const BorderSide(
                                  color: Color(0xffE2E8F0),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.r),
                                borderSide: const BorderSide(
                                  color: Color(0xffE2E8F0),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5.r),
                                borderSide: const BorderSide(
                                  color: Color(0xFF1B7243),
                                  width: 1.2,
                                ),
                              ),
                            ),
                          ),
                        ),
                        searchMatchFn: (item, searchValue) {
                          if (item.value == null) return false;
                          return getItemLabel(
                            item.value as T,
                          ).toLowerCase().contains(searchValue.toLowerCase());
                        },
                      )
                    : null,
                menuItemStyleData: MenuItemStyleData(height: 40.h),
                onMenuStateChange: (isOpen) {
                  if (!isOpen) controller.clear();
                },
              ),
            ),
        ],
      );
    },
  );
}

Widget buildDropdownWithIconSearch<T>({
  required String label,
  required String hint,
  required T? value,
  required List<T> items,
  required String iconPath,
  bool isRequired = true,
  required ValueChanged<T?> onChanged,
  required String Function(T) getItemLabel,
  String? Function(T?)? validator,
  TextEditingController? searchController,
  VoidCallback? onValueChanged,
  bool showField = true,
  VoidCallback? onTapToggle,
  double? width,
  bool isSearchable = false,
  String searchHint = "Search...",
  FocusNode? externalFocusNode,
}) {
  final isTablet = ScreenUtil().screenWidth > 600;
  final controller = searchController ?? TextEditingController();
  final focusNode = externalFocusNode ?? FocusNode();
  final dropdownFocusNode = FocusNode();

  return StatefulBuilder(
    builder: (context, setState) {
      final filteredItems = items.where((item) {
        return getItemLabel(
          item,
        ).toLowerCase().contains(controller.text.toLowerCase());
      }).toList();

      final showDropdown =
          isSearchable &&
          showField &&
          focusNode.hasFocus &&
          filteredItems.isNotEmpty;

      final displayItems = controller.text.isEmpty ? items : filteredItems;

      if (!showField && focusNode.hasFocus) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          focusNode.unfocus();
        });
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Image.asset(
                    iconPath,
                    height: isTablet ? 12.h : 20.h,
                    width: isTablet ? 12.w : 20.w,
                    fit: BoxFit.contain,
                  ),
                  SizedBox(width: 6.w),
                  buildRequiredlabel(label, isRequired),
                ],
              ),
              GestureDetector(
                onTap: () {
                  if (onTapToggle != null) {
                    onTapToggle!();
                    if (isSearchable && !showField) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        focusNode.requestFocus();
                      });
                    }
                  }
                },
                child: SizedBox(
                  width: width ?? (isTablet ? 200.w : 160.w),
                  child: Text(
                    showField
                        ? (value != null ? getItemLabel(value) : "Hide")
                        : (value != null
                              ? getItemLabel(value)
                              : "Tap to Select"),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: AppTextStyles.baseTextStyle().copyWith(
                      color: (value != null && !showField)
                          ? Colors.black
                          : const Color(0xFF64748B),
                      fontSize: isTablet ? 7.sp : 13.sp,
                      fontWeight: (value != null && !showField)
                          ? FontWeight.w400
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),

          if (showField) ...[
            if (isSearchable)
              Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: TextFormField(
                  controller: controller,
                  focusNode: focusNode,
                  onChanged: (_) => setState(() {}),
                  onTap: () {
                    if (!focusNode.hasFocus) {
                      focusNode.requestFocus();
                    }
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: isTablet ? 12.h : 10.h,
                    ),
                    hintText: searchHint,
                    hintStyle: TextStyle(
                      fontSize: isTablet ? 7.8.sp : 12.sp,
                      color: const Color(0xff727A84),
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      size: isTablet ? 14.sp : 18.sp,
                      color: const Color(0xff727A84),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.r),
                      borderSide: const BorderSide(color: Color(0xffE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.r),
                      borderSide: const BorderSide(color: Color(0xffE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.r),
                      borderSide: const BorderSide(
                        color: Color(0xFF1B7243),
                        width: 1.2,
                      ),
                    ),
                    suffixIcon: controller.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(
                              Icons.clear,
                              size: isTablet ? 12.sp : 16.sp,
                              color: const Color(0xff727A84),
                            ),
                            onPressed: () {
                              controller.clear();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                ),
              ),

            if (!isSearchable)
              DropdownButtonHideUnderline(
                child: DropdownButtonFormField2<T>(
                  isExpanded: true,
                  value: value,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: isTablet ? -15.h : 0.h,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.r),
                      borderSide: const BorderSide(color: Color(0xffE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.r),
                      borderSide: const BorderSide(color: Color(0xffE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.r),
                      borderSide: const BorderSide(
                        color: Color(0xFF1B7243),
                        width: 1.5,
                      ),
                    ),
                  ),
                  hint: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      hint,
                      style: AppTextStyles.baseTextStyle().copyWith(
                        fontSize: isTablet ? 7.8.sp : 12.sp,
                        color: const Color(0xff727A84),
                      ),
                    ),
                  ),
                  style: AppTextStyles.baseTextStyle().copyWith(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    color: Colors.black,
                  ),
                  iconStyleData: IconStyleData(
                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: isTablet ? 14.sp : 18.sp,
                    ),
                    iconEnabledColor: const Color(0xff727A84),
                  ),
                  items: items.map((item) {
                    return DropdownMenuItem<T>(
                      value: item,
                      child: Text(getItemLabel(item)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    onChanged(val);
                    if (onValueChanged != null) {
                      WidgetsBinding.instance.addPostFrameCallback(
                        (_) => onValueChanged(),
                      );
                    }
                    if (val != null && onTapToggle != null) {
                      WidgetsBinding.instance.addPostFrameCallback(
                        (_) => onTapToggle(),
                      );
                    }
                  },
                  validator: validator,
                  buttonStyleData: ButtonStyleData(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    height: isTablet ? 20.h : 37.h,
                  ),
                  dropdownStyleData: DropdownStyleData(
                    maxHeight: 200.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          spreadRadius: 1,
                          blurRadius: 3,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                  menuItemStyleData: MenuItemStyleData(
                    height: 40.h,
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                  ),
                ),
              ),

            if (isSearchable && showField && focusNode.hasFocus)
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5.r),
                  border: Border.all(color: const Color(0xffE2E8F0)),
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                constraints: BoxConstraints(maxHeight: 200.h),
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: displayItems.length,
                  itemBuilder: (context, index) {
                    final item = displayItems[index];
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          onChanged(item);
                          if (onValueChanged != null) {
                            WidgetsBinding.instance.addPostFrameCallback(
                              (_) => onValueChanged(),
                            );
                          }
                          if (onTapToggle != null) {
                            WidgetsBinding.instance.addPostFrameCallback(
                              (_) => onTapToggle(),
                            );
                          }
                          controller.clear();
                          focusNode.unfocus();
                          setState(() {});
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 8.h,
                          ),
                          decoration: BoxDecoration(
                            border: index < displayItems.length - 1
                                ? Border(
                                    bottom: BorderSide(
                                      color: const Color(0xffE2E8F0),
                                      width: 0.5,
                                    ),
                                  )
                                : null,
                          ),
                          child: Text(
                            getItemLabel(item),
                            style: AppTextStyles.baseTextStyle().copyWith(
                              fontSize: isTablet ? 8.sp : 13.sp,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

            if (isSearchable &&
                controller.text.isNotEmpty &&
                filteredItems.isEmpty)
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5.r),
                  border: Border.all(color: const Color(0xffE2E8F0)),
                  color: Colors.white,
                ),
                child: Text(
                  "No results found",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    color: const Color(0xff727A84),
                  ),
                ),
              ),
          ],
        ],
      );
    },
  );
}

Widget buildCommonDropdown<T>({
  String? label,
  required String hint,
  required T? value,
  required List<T> items,
  required ValueChanged<T?> onChanged,
  required String Function(T) getItemLabel,
  String? Function(T?)? validator,
  TextEditingController? searchController,
  required BuildContext context,
  bool isRequired = true,
}) {
  final controller = searchController ?? TextEditingController();
  final isTablet = ScreenUtil().screenWidth > 600;

  final processedItems = _removeDuplicatesWithNullCheck(items);

  if (processedItems.length != items.length) {}

  final validValue = processedItems.contains(value) ? value : null;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (label != null) buildRequiredlabel(label, isRequired),
      if (label != null) SizedBox(height: 6.h),
      DropdownButtonHideUnderline(
        child: DropdownButtonFormField2<T>(
          value: validValue,
          isExpanded: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF5F5F5),
            isDense: true,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 4.w,
              vertical: 1.h,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5.r),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5.r),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5.r),
              borderSide: const BorderSide(
                color: Color(0xFF75985E),
                width: 1.5,
              ),
            ),
          ),
          hint: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              hint,
              textAlign: TextAlign.start,
              style: AppTextStyles.baseTextStyle().copyWith(
                fontSize: isTablet ? 8.sp : 13.sp,
                color: const Color(0xff727A84),
              ),
            ),
          ),
          style: AppTextStyles.baseTextStyle().copyWith(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: Colors.black,
          ),
          iconStyleData: const IconStyleData(
            icon: Icon(Icons.keyboard_arrow_down_rounded),
            iconEnabledColor: Color(0xff727A84),
          ),
          items: processedItems.map((item) {
            return DropdownMenuItem<T>(
              value: item,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(getItemLabel(item)),
              ),
            );
          }).toList(),
          onChanged: onChanged,
          validator: validator,
          buttonStyleData: ButtonStyleData(
            padding: EdgeInsets.zero,
            height: isTablet ? 30.h : 31.h,
          ),
          dropdownStyleData: DropdownStyleData(
            maxHeight: 170.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
          menuItemStyleData: MenuItemStyleData(height: 40.h),
          onMenuStateChange: (isOpen) {
            if (!isOpen) controller.clear();
          },
        ),
      ),
    ],
  );
}

List<T> _removeDuplicatesWithNullCheck<T>(List<T> items) {
  final seen = <T>{};
  final result = <T>[];

  for (final item in items) {
    if (!seen.contains(item)) {
      seen.add(item);
      result.add(item);
    }
  }

  return result;
}

Widget buildDateField(
  BuildContext context, {
  required String label,
  required TextEditingController controller,
  String? Function(String?)? validator,
  bool isRequired = true,
  bool? allowPast,
  bool? allowFuture,
  VoidCallback? onDatePicked,
  Function(DateTime?)? onDateSelected,
}) {
  final isTablet = ScreenUtil().screenWidth > 600;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      buildRequiredlabel(label, isRequired),
      SizedBox(height: 6.h),
      GestureDetector(
        onTap: () async {
          DateTime now = DateTime.now();
          DateTime firstDate = (allowPast == false) ? now : DateTime(1900);
          DateTime lastDate = (allowFuture == true)
              ? DateTime(2100)
              : DateTime(now.year, now.month, now.day);

          DateTime? pickedDate = await showDatePicker(
            context: context,
            initialDate: controller.text.isNotEmpty
                ? DateTime.tryParse(controller.text) ?? now
                : now,
            firstDate: firstDate,
            lastDate: lastDate,
            initialEntryMode: DatePickerEntryMode.calendarOnly,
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
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF000000),
                          ),
                        ),
                      ),
                      child: child!,
                    ),
                  ),
                ),
              );
            },
          );

          if (pickedDate != null) {
            controller.text =
                "${pickedDate.day.toString().padLeft(2, '0')}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.year}";

            if (onDatePicked != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                onDatePicked();
              });
            }
            if (onDateSelected != null) {
              onDateSelected(pickedDate);
            }
          } else {
            if (onDateSelected != null) {
              onDateSelected(null);
            }
          }
        },
        child: AbsorbPointer(
          child: TextFormField(
            controller: controller,
            readOnly: true,
            validator: isRequired
                ? (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "$label is required.";
                    }
                    return validator?.call(value);
                  }
                : validator,
            style: AppTextStyles.baseTextStyle().copyWith(
              fontSize: isTablet
                  ? 8.sp
                  : isTablet
                  ? 8.sp
                  : 14.sp,
            ),
            decoration: InputDecoration(
              hintText: "select date",
              filled: true,
              fillColor: const Color(0xFFF5F5F5),
              hintStyle: AppTextStyles.baseTextStyle().copyWith(
                fontSize: isTablet ? 8.sp : 13.sp,
                color: const Color(0xff727A84),
                fontWeight: FontWeight.w400,
              ),
              suffixIcon: Padding(
                padding: EdgeInsets.all(8.w),
                child: Image.asset(
                  'assets/images/green_date_picker.png',
                  width: isTablet ? 8.w : 18.w,
                  height: isTablet ? 8.h : 18.h,
                  fit: BoxFit.contain,
                  color: Colors.black,
                ),
              ),
              suffixIconConstraints: BoxConstraints(
                minWidth: isTablet ? 20.w : 35.w,
                minHeight: isTablet ? 20.h : 36.h,
              ),
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 8.w,
                vertical: 6.h,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5.r),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5.r),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5.r),
                borderSide: const BorderSide(
                  color: Color(0xFF1B7243),
                  width: 1.5,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5.r),
                borderSide: const BorderSide(
                  color: Color(0xffB71C1C),
                  width: 1.0,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5.r),
                borderSide: const BorderSide(
                  color: Color(0xffB71C1C),
                  width: 1.3,
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

OutlineInputBorder outlinesBorder({
  Color color = const Color(0xFFE2E8F0),
  double width = 1.0,
  double borderRadius = 7.0,
}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(borderRadius),
    borderSide: BorderSide(color: color, width: width),
  );
}

Widget buildHyphenNewDropdown<T>({
  required String label,
  required String hint,
  required T? value,
  required List<T> items,
  required ValueChanged<T?>? onChanged,
  required String Function(T) getItemLabel,
  bool isRequired = false,
}) {
  final isTablet = ScreenUtil().screenWidth > 600;
  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      ConstrainedBox(
        constraints: BoxConstraints(maxWidth: ScreenUtil().screenWidth * 0.45),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 13.sp,
                color: const Color(0xff3A3C43),
                fontWeight: FontWeight.w500,
              ),
              softWrap: true,
            ),
            if (isRequired)
              Padding(
                padding: EdgeInsets.only(left: 2.w),
                child: Text(
                  "*",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    color: Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        ),
      ),

      SizedBox(width: 7.w),

      Expanded(
        child: DropdownButtonHideUnderline(
          child: DropdownButton2<T>(
            value: value,
            isExpanded: true,
            iconStyleData: const IconStyleData(
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Color(0xff727A84),
              ),
            ),
            buttonStyleData: ButtonStyleData(
              height: isTablet ? 30.h : 31.h,
              padding: EdgeInsets.symmetric(horizontal: 4.w),
            ),
            dropdownStyleData: DropdownStyleData(
              maxHeight: 170.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.15),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
            items: items
                .map(
                  (item) => DropdownMenuItem<T>(
                    value: item,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        getItemLabel(item),
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          color: const Color(0xff383A41),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
            onChanged: onChanged,
            hint: Align(
              alignment: Alignment.centerRight,
              child: Text(
                hint,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: isTablet ? 7.5.sp : 13.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF727A84),
                ),
              ),
            ),
            selectedItemBuilder: (context) {
              return items.map((item) {
                return Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    getItemLabel(item),
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xff383A41),
                    ),
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    ],
  );
}

Widget buildHyphenNewLabelField({
  required String label,
  required String hint,
  required TextEditingController controller,
  int maxLines = 1,
  bool obscure = false,
  Widget? suffixIcon,
  double? suffixIconHeight,
  double? suffixIconWidth,
  double? horizontalPadding,
  bool readOnly = false,
  TextInputType keyboardType = TextInputType.text,
  List<TextInputFormatter>? inputFormatters,
  int? length,
  bool isRequired = false,
  void Function(String)? onChanged,
  bool showField = false,
  VoidCallback? onTapToggle,
  bool enabled = true,
  FocusNode? focusNode,
  String? hintImagePath,
  Color? labelColor,
  Color? hintColor,
  FontWeight labelFontWeight = FontWeight.w500,
  FontWeight valueFontWeight = FontWeight.w400,
}) {
  final isTablet = ScreenUtil().screenWidth > 600;
  final double fontSize = isTablet ? 8.sp : 13.sp;
  final double verticalPadding = isTablet ? 6.h : 8.h;
  final double estimatedLineHeight = fontSize * 1.15;
  final double minFieldHeight =
      (estimatedLineHeight * maxLines) + (verticalPadding * 2);

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  color: labelColor ?? const Color(0xff3A3C43),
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
          Expanded(
            child: TextFormField(
              controller: controller,
              focusNode: focusNode,
              maxLines: maxLines,
              obscureText: obscure,
              maxLength: length,
              keyboardType: keyboardType,
              inputFormatters: [
                FilteringTextInputFormatter.deny(RegExp(r'\n')),
                ...(inputFormatters ?? []),
              ],
              onChanged: onChanged,
              textInputAction: TextInputAction.done,
              enabled: enabled,
              textAlign: TextAlign.end,
              textAlignVertical: TextAlignVertical.center,
              readOnly: readOnly,
              style: TextStyle(
                fontSize: fontSize,
                color: const Color(0xff383A41),
                fontWeight: valueFontWeight,
              ),
              decoration: InputDecoration(
                counterText: "",
                hintText: hint,
                isDense: true,
                hintStyle: TextStyle(
                  fontSize: isTablet ? 7.sp : 12.sp,
                  color: hintColor ?? const Color(0xff727A84),
                  fontWeight: FontWeight.w400,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding ?? 4.w,
                  vertical: verticalPadding,
                ),
                border: InputBorder.none,
                suffixIcon: suffixIcon,
                suffixIconConstraints:
                    (suffixIconHeight != null && suffixIconWidth != null)
                    ? BoxConstraints(
                        minHeight: suffixIconHeight,
                        minWidth: suffixIconWidth,
                        maxHeight: suffixIconHeight,
                        maxWidth: suffixIconWidth,
                      )
                    : BoxConstraints(minHeight: 12.h, minWidth: 12.w),
              ),
              onFieldSubmitted: (_) => onTapToggle?.call(),
            ),
          ),
        ],
      ),
    ],
  );
}

Widget buildFilterChip({
  required String label,
  required bool isSelected,
  required VoidCallback onTap,
  required bool isTablet,
  String? customLabelText,
  VoidCallback? onClear,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      constraints: BoxConstraints(minWidth: isTablet ? 40.w : 80.w),
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 6.w : 10.w,
        vertical: isTablet ? 4.h : 6.h,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: isSelected ? const Color(0xFF75985E) : Color(0xFFF4F4F6),
          width: 1.5,
        ),
        color: isSelected
            ? const Color(0xFF75985E).withOpacity(0.12)
            : Color(0xFFF5F5F5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            customLabelText ?? label,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? const Color(0xFF75985E) : Colors.black,
            ),
          ),
          SizedBox(width: 4.w),

          if (isSelected && onClear != null)
            GestureDetector(
              onTap: onClear,
              child: Icon(
                Icons.close,
                size: isTablet ? 10.sp : 14.sp,
                color: const Color(0xFF75985E),
              ),
            )
          else
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: isTablet ? 10.sp : 18.sp,
              color: isSelected ? const Color(0xFF75985E) : Colors.black,
            ),
        ],
      ),
    ),
  );
}

Widget buildFilterChipsExpand({
  required String label,
  required bool isSelected,
  required VoidCallback onTap,
  required bool isTablet,
  String? customLabelText,
  VoidCallback? onClear,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 6.w : 10.w,
        vertical: isTablet ? 4.h : 10.h,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: isSelected
              ? const Color(0xFF75985E)
              : Colors.grey.withOpacity(0.3),
          width: 1.5,
        ),
        color: isSelected
            ? const Color(0xFF75985E).withOpacity(0.12)
            : Colors.white,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            customLabelText ?? label,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? const Color(0xFF75985E) : Colors.grey,
            ),
          ),
          SizedBox(width: 4.w),
        ],
      ),
    ),
  );
}

Future<DateTimeRange?> showCustomDatePicker(
  BuildContext context,
  DateTimeRange? selectedDateRange, {
  bool allowFutureDates = true,
}) async {
  DateTime? rangeStart = selectedDateRange?.start != null
      ? DateTime(
          selectedDateRange!.start.year,
          selectedDateRange!.start.month,
          selectedDateRange!.start.day,
        )
      : null;
  DateTime? rangeEnd = selectedDateRange?.end != null
      ? DateTime(
          selectedDateRange!.end.year,
          selectedDateRange!.end.month,
          selectedDateRange!.end.day,
        )
      : null;

  DateTime displayedMonth = DateTime(
    selectedDateRange?.start?.year ?? DateTime.now().year,
    selectedDateRange?.start?.month ?? DateTime.now().month,
    1,
  );

  final isTablet = ScreenUtil().screenWidth > 600;
  final headerColor = const Color(0xff75985E);
  final rangeFillColor = const Color(0x1AE85829);

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
  bool _isPastDate(DateTime date) =>
      _dateOnly(date).isBefore(_dateOnly(DateTime.now()));
  bool _isFutureDate(DateTime date) =>
      _dateOnly(date).isAfter(_dateOnly(DateTime.now()));

  return await showDialog<DateTimeRange>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: StatefulBuilder(
          builder: (context, setState) {
            final year = displayedMonth.year;
            final month = displayedMonth.month;
            final firstOfMonth = DateTime(year, month, 1);
            final firstWeekdayIndex = firstOfMonth.weekday % 7;
            final daysInMonth = DateTime(
              year,
              month + 1,
              1,
            ).subtract(const Duration(days: 1)).day;

            final totalCells = (() {
              final raw = firstWeekdayIndex + daysInMonth;
              final rows = (raw / 7).ceil();
              return rows * 7;
            })();
            final rows = (totalCells / 7).ceil();
            final calendarHeight = isTablet ? 190.h : 210.h;
            final weekdayRowHeight = isTablet ? 40.h : 28.h;
            final dayGridHeight = calendarHeight - weekdayRowHeight;
            final cellHeight = dayGridHeight / rows;

            void _onDayTap(DateTime tapped) {
              final t = _dateOnly(tapped);

              if (!allowFutureDates && _isFutureDate(t)) {
                return;
              }

              setState(() {
                if (rangeStart == null) {
                  rangeStart = t;
                  rangeEnd = null;
                } else if (rangeStart != null && rangeEnd == null) {
                  if (t.isBefore(rangeStart!)) {
                    rangeEnd = rangeStart;
                    rangeStart = t;
                  } else {
                    // Check if end date is allowed
                    if (!allowFutureDates && _isFutureDate(t)) {
                      rangeEnd = null;
                    } else {
                      rangeEnd = t;
                    }
                  }
                } else {
                  rangeStart = t;
                  rangeEnd = null;
                }
              });
            }

            bool _isPreviousMonthAllowed() {
              final previousMonth = DateTime(
                displayedMonth.year,
                displayedMonth.month - 1,
                1,
              );
              if (!allowFutureDates) {
                final currentDate = _dateOnly(DateTime.now());
                final currentMonth = _dateOnly(
                  DateTime(currentDate.year, currentDate.month, 1),
                );
                return previousMonth.isBefore(currentMonth) ||
                    _isSameDay(previousMonth, currentMonth);
              }
              return true;
            }

            bool _isNextMonthAllowed() {
              final nextMonth = DateTime(
                displayedMonth.year,
                displayedMonth.month + 1,
                1,
              );
              if (!allowFutureDates) {
                final currentDate = _dateOnly(DateTime.now());
                final currentMonth = _dateOnly(
                  DateTime(currentDate.year, currentDate.month, 1),
                );
                return !nextMonth.isAfter(currentMonth);
              }
              return true;
            }

            return Container(
              width: isTablet ? 300.w : 250.w,
              padding: EdgeInsets.all(isTablet ? 12.w : 16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.chevron_left,
                          size: isTablet ? 18.sp : 22,
                          color: _isPreviousMonthAllowed() ? null : Colors.grey,
                        ),
                        onPressed: _isPreviousMonthAllowed()
                            ? () {
                                setState(() {
                                  displayedMonth = DateTime(
                                    displayedMonth.year,
                                    displayedMonth.month - 1,
                                    1,
                                  );
                                });
                              }
                            : null,
                      ),
                      Text(
                        DateFormat.yMMMM().format(displayedMonth),
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.chevron_right,
                          size: isTablet ? 18.sp : 22,
                          color: _isNextMonthAllowed() ? null : Colors.grey,
                        ),
                        onPressed: _isNextMonthAllowed()
                            ? () {
                                setState(() {
                                  displayedMonth = DateTime(
                                    displayedMonth.year,
                                    displayedMonth.month + 1,
                                    1,
                                  );
                                });
                              }
                            : null,
                      ),
                    ],
                  ),

                  SizedBox(height: isTablet ? 4.h : 6.h),
                  Container(
                    height: weekdayRowHeight,
                    child: Row(
                      children: List.generate(7, (i) {
                        const weekdayNames = [
                          'Sun',
                          'Mon',
                          'Tue',
                          'Wed',
                          'Thu',
                          'Fri',
                          'Sat',
                        ];
                        return Expanded(
                          child: Center(
                            child: Text(
                              weekdayNames[i],
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  SizedBox(
                    height: calendarHeight - weekdayRowHeight,
                    child: Column(
                      children: List.generate(rows, (row) {
                        return SizedBox(
                          height: cellHeight,
                          child: Row(
                            children: List.generate(7, (col) {
                              final cellIndex = row * 7 + col;
                              final dayNumber =
                                  cellIndex - firstWeekdayIndex + 1;
                              if (cellIndex < firstWeekdayIndex ||
                                  dayNumber > daysInMonth) {
                                return Expanded(child: SizedBox());
                              }
                              final dayDate = DateTime(year, month, dayNumber);
                              final today = _dateOnly(DateTime.now());
                              final isToday = _isSameDay(dayDate, today);
                              final start = rangeStart;
                              final end = rangeEnd;
                              final inRange =
                                  start != null &&
                                  end != null &&
                                  (dayDate.isAfter(start) &&
                                      dayDate.isBefore(end));
                              final isStart =
                                  start != null && _isSameDay(dayDate, start);
                              final isEnd =
                                  end != null && _isSameDay(dayDate, end);
                              final isDisabled =
                                  !allowFutureDates && _isFutureDate(dayDate);

                              Widget cellChild;
                              if (isStart || isEnd) {
                                cellChild = Container(
                                  width: isTablet ? 44.w : 40.w,
                                  height: isTablet ? 30.w : 36.w,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isDisabled
                                        ? Colors.grey
                                        : headerColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '$dayNumber',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                    ),
                                  ),
                                );
                              } else if (inRange) {
                                cellChild = Container(
                                  width: isTablet ? 44.w : 40.w,
                                  height: isTablet ? 30.w : 36.w,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isDisabled
                                        ? Colors.grey.shade200
                                        : rangeFillColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '$dayNumber',
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                      color: isDisabled ? Colors.grey : null,
                                    ),
                                  ),
                                );
                              } else if (isToday) {
                                cellChild = Container(
                                  width: isTablet ? 44.w : 40.w,
                                  height: isTablet ? 30.w : 36.w,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isDisabled
                                          ? Colors.grey
                                          : headerColor,
                                      width: 1.4,
                                    ),
                                  ),
                                  child: Text(
                                    '$dayNumber',
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                      fontWeight: FontWeight.w600,
                                      color: isDisabled ? Colors.grey : null,
                                    ),
                                  ),
                                );
                              } else {
                                cellChild = Text(
                                  '$dayNumber',
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    color: isDisabled ? Colors.grey : null,
                                  ),
                                );
                              }
                              return Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(18.r),
                                  onTap: isDisabled
                                      ? null
                                      : () => _onDayTap(dayDate),
                                  child: Center(
                                    child: Opacity(
                                      opacity: isDisabled ? 0.5 : 1.0,
                                      child: cellChild,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        );
                      }),
                    ),
                  ),

                  SizedBox(height: isTablet ? 14.h : 16.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: headerColor,
                            fontWeight: FontWeight.w500,
                            fontSize: isTablet ? 8.sp : 13.sp,
                          ),
                        ),
                      ),
                      SizedBox(width: isTablet ? 18.w : 12.w),
                      TextButton(
                        onPressed: () {
                          if (rangeStart == null) {
                            Navigator.of(dialogContext).pop(null);
                          } else {
                            final result = DateTimeRange(
                              start: _dateOnly(rangeStart!),
                              end: _dateOnly(rangeEnd ?? rangeStart!),
                            );
                            Navigator.of(dialogContext).pop(result);
                          }
                        },
                        child: Text(
                          'OK',
                          style: TextStyle(
                            color: headerColor,
                            fontWeight: FontWeight.w600,
                            fontSize: isTablet ? 8.sp : 13.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}

Widget buildHyphenDatePickerFields({
  required BuildContext context,
  required String label,
  DateTime? value,
  required OnDateSelected onChanged,
  bool isTablet = false,
  TextStyle? labelStyle,
  TextStyle? valueStyle,
  TextEditingController? controller,
  String Function(DateTime?)? displayTextBuilder,
  bool allowFutureDates = false,
  String? hintText,
  bool dateOnly = false,
  bool isRequired = false,
  bool showCalendarIcon = true,
  String? prefixImagePath,
  FontWeight labelFontWeight = FontWeight.w500,
  FontWeight valueFontWeight = FontWeight.w400,
  Color? labelColor,
  Color? valueColor,
}) {
  String _getDisplayText(DateTime? date) {
    if (displayTextBuilder != null) {
      return displayTextBuilder(date) ?? '';
    }
    if (date == null) return hintText ?? '--Select Date--';

    String _pad(int n) => n < 10 ? '0$n' : '$n';
    final formattedDate = '${_pad(date.day)}-${_pad(date.month)}-${date.year}';

    if (dateOnly) {
      return formattedDate;
    }

    final rawHour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final hour = _pad(rawHour);
    final minute = _pad(date.minute);
    final amPm = date.hour < 12 ? 'AM' : 'PM';
    return '$formattedDate | $hour:$minute $amPm';
  }

  Widget buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isTablet,
    VoidCallback? onClear,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minWidth: isTablet ? 40.w : 60.w),
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 6.w : 10.w,
          vertical: isTablet ? 4.h : 6.h,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6.r),
          border: Border.all(
            color: isSelected ? const Color(0xFF75985E) : Color(0xFFF4F4F6),
            width: 1.5,
          ),
          color: isSelected
              ? const Color(0xFF75985E).withOpacity(0.12)
              : Colors.white,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? const Color(0xFF75985E) : Colors.black,
              ),
            ),
            SizedBox(width: 4.w),

            if (isSelected && onClear != null)
              GestureDetector(
                onTap: onClear,
                child: Icon(
                  Icons.close,
                  size: isTablet ? 10.sp : 14.sp,
                  color: const Color(0xFF75985E),
                ),
              )
            else
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: isTablet ? 10.sp : 18.sp,
                color: isSelected ? const Color(0xFF75985E) : Colors.black,
              ),
          ],
        ),
      ),
    );
  }

  Future<DateTimeRange?> showCustomDatePicker(
    BuildContext context,
    DateTimeRange? selectedDateRange,
  ) async {
    DateTime? rangeStart = selectedDateRange?.start != null
        ? DateTime(
            selectedDateRange!.start.year,
            selectedDateRange!.start.month,
            selectedDateRange!.start.day,
          )
        : null;
    DateTime? rangeEnd = selectedDateRange?.end != null
        ? DateTime(
            selectedDateRange!.end.year,
            selectedDateRange!.end.month,
            selectedDateRange!.end.day,
          )
        : null;

    DateTime displayedMonth = DateTime(
      selectedDateRange?.start?.year ?? DateTime.now().year,
      selectedDateRange?.start?.month ?? DateTime.now().month,
      1,
    );

    final isTablet = ScreenUtil().screenWidth > 600;
    final headerColor = const Color(0xff75985E);
    final rangeFillColor = const Color(0x1AE85829);

    DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
    bool _isSameDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;

    return await showDialog<DateTimeRange>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: StatefulBuilder(
            builder: (context, setState) {
              final year = displayedMonth.year;
              final month = displayedMonth.month;
              final firstOfMonth = DateTime(year, month, 1);
              final firstWeekdayIndex = firstOfMonth.weekday % 7;
              final daysInMonth = DateTime(
                year,
                month + 1,
                1,
              ).subtract(const Duration(days: 1)).day;

              final totalCells = (() {
                final raw = firstWeekdayIndex + daysInMonth;
                final rows = (raw / 7).ceil();
                return rows * 7;
              })();
              final rows = (totalCells / 7).ceil();
              final calendarHeight = isTablet ? 240.h : 210.h;
              final weekdayRowHeight = isTablet ? 40.h : 28.h;
              final dayGridHeight = calendarHeight - weekdayRowHeight;
              final cellHeight = dayGridHeight / rows;

              void _onDayTap(DateTime tapped) {
                final t = _dateOnly(tapped);
                setState(() {
                  if (rangeStart == null) {
                    rangeStart = t;
                    rangeEnd = null;
                  } else if (rangeStart != null && rangeEnd == null) {
                    if (t.isBefore(rangeStart!)) {
                      rangeEnd = rangeStart;
                      rangeStart = t;
                    } else {
                      rangeEnd = t;
                    }
                  } else {
                    rangeStart = t;
                    rangeEnd = null;
                  }
                });
              }

              return Container(
                width: isTablet ? 220.w : 85.w,
                padding: EdgeInsets.all(isTablet ? 12.w : 16.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.chevron_left,
                            size: isTablet ? 18.sp : 22,
                          ),
                          onPressed: () {
                            setState(() {
                              displayedMonth = DateTime(
                                displayedMonth.year,
                                displayedMonth.month - 1,
                                1,
                              );
                            });
                          },
                        ),
                        Text(
                          DateFormat.yMMMM().format(displayedMonth),
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 15.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.chevron_right,
                            size: isTablet ? 18.sp : 22,
                          ),
                          onPressed: () {
                            setState(() {
                              displayedMonth = DateTime(
                                displayedMonth.year,
                                displayedMonth.month + 1,
                                1,
                              );
                            });
                          },
                        ),
                      ],
                    ),

                    SizedBox(height: isTablet ? 4.h : 6.h),
                    Container(
                      height: weekdayRowHeight,
                      child: Row(
                        children: List.generate(7, (i) {
                          const weekdayNames = [
                            'Sun',
                            'Mon',
                            'Tue',
                            'Wed',
                            'Thu',
                            'Fri',
                            'Sat',
                          ];
                          return Expanded(
                            child: Center(
                              child: Text(
                                weekdayNames[i],
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    SizedBox(
                      height: calendarHeight - weekdayRowHeight,
                      child: Column(
                        children: List.generate(rows, (row) {
                          return SizedBox(
                            height: cellHeight,
                            child: Row(
                              children: List.generate(7, (col) {
                                final cellIndex = row * 7 + col;
                                final dayNumber =
                                    cellIndex - firstWeekdayIndex + 1;
                                if (cellIndex < firstWeekdayIndex ||
                                    dayNumber > daysInMonth) {
                                  return Expanded(child: SizedBox());
                                }
                                final dayDate = DateTime(
                                  year,
                                  month,
                                  dayNumber,
                                );
                                final today = _dateOnly(DateTime.now());
                                final isToday = _isSameDay(dayDate, today);
                                final start = rangeStart;
                                final end = rangeEnd;
                                final inRange =
                                    start != null &&
                                    end != null &&
                                    (dayDate.isAfter(start) &&
                                        dayDate.isBefore(end));
                                final isStart =
                                    start != null && _isSameDay(dayDate, start);
                                final isEnd =
                                    end != null && _isSameDay(dayDate, end);

                                Widget cellChild;
                                if (isStart || isEnd) {
                                  cellChild = Container(
                                    width: isTablet ? 30.w : 36.w,
                                    height: isTablet ? 30.w : 36.w,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: headerColor,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '$dayNumber',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                      ),
                                    ),
                                  );
                                } else if (inRange) {
                                  cellChild = Container(
                                    width: isTablet ? 30.w : 36.w,
                                    height: isTablet ? 30.w : 36.w,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: rangeFillColor,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '$dayNumber',
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                      ),
                                    ),
                                  );
                                } else if (isToday) {
                                  cellChild = Container(
                                    width: isTablet ? 30.w : 36.w,
                                    height: isTablet ? 30.w : 36.w,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: headerColor,
                                        width: 1.4,
                                      ),
                                    ),
                                    child: Text(
                                      '$dayNumber',
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  );
                                } else {
                                  cellChild = Text(
                                    '$dayNumber',
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                    ),
                                  );
                                }
                                return Expanded(
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(18.r),
                                    onTap: () => _onDayTap(dayDate),
                                    child: Center(child: cellChild),
                                  ),
                                );
                              }),
                            ),
                          );
                        }),
                      ),
                    ),

                    SizedBox(height: isTablet ? 14.h : 16.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              color: headerColor,
                              fontWeight: FontWeight.w500,
                              fontSize: isTablet ? 8.sp : 13.sp,
                            ),
                          ),
                        ),
                        SizedBox(width: isTablet ? 18.w : 12.w),
                        TextButton(
                          onPressed: () {
                            if (rangeStart == null) {
                              Navigator.of(dialogContext).pop(null);
                            } else {
                              final result = DateTimeRange(
                                start: _dateOnly(rangeStart!),
                                end: _dateOnly(rangeEnd ?? rangeStart!),
                              );
                              Navigator.of(dialogContext).pop(result);
                            }
                          },
                          child: Text(
                            'OK',
                            style: TextStyle(
                              color: headerColor,
                              fontWeight: FontWeight.w600,
                              fontSize: isTablet ? 8.sp : 13.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _showDatePicker() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: value ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: allowFutureDates ? DateTime(2100) : DateTime.now(),
      initialEntryMode: DatePickerEntryMode.calendarOnly,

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
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF000000),
                    ),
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

    final bool onlyDate =
        dateOnly ||
        label.toLowerCase().contains("dob") ||
        label.toLowerCase().contains("date of birth");

    DateTime finalDateTime;
    if (onlyDate) {
      finalDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
      );
      controller?.text =
          "${finalDateTime.year}-${finalDateTime.month.toString().padLeft(2, '0')}-${finalDateTime.day.toString().padLeft(2, '0')}";
    } else {
      final currentTime = TimeOfDay.now();
      finalDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        currentTime.hour,
        currentTime.minute,
      );
      controller?.text =
          "${finalDateTime.year}-${finalDateTime.month.toString().padLeft(2, '0')}-${finalDateTime.day.toString().padLeft(2, '0')} "
          "${finalDateTime.hour.toString().padLeft(2, '0')}:${finalDateTime.minute.toString().padLeft(2, '0')}";
    }

    onChanged(finalDateTime);
  }

  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      if (prefixImagePath != null)
        Padding(
          padding: EdgeInsets.only(right: 8.w),
          child: Image.asset(
            prefixImagePath,
            width: isTablet ? 12.w : 18.w,
            height: isTablet ? 12.h : 18.h,
            fit: BoxFit.contain,
          ),
        ),
      Text(
        label,
        style:
            labelStyle ??
            TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              color: labelColor ?? const Color(0xff3A3C43),
              fontWeight: labelFontWeight,
            ),
      ),
      if (isRequired)
        Text(
          " *",
          style: TextStyle(color: Colors.red, fontSize: 14.sp),
        ),
      Expanded(
        child: GestureDetector(
          onTap: _showDatePicker,
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: isTablet ? 8.h : 12.h,
              horizontal: isTablet ? 1.w : 1.w,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  _getDisplayText(value),
                  style:
                      valueStyle ??
                      TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: valueFontWeight,
                        color: valueColor ?? const Color(0xFF6F7176),
                      ),
                ),
                if (showCalendarIcon)
                  Padding(
                    padding: EdgeInsets.only(left: 8.w),
                    child: Image.asset(
                      'assets/images/calendar.png',
                      width: isTablet ? 9.w : 16.w,
                      height: isTablet ? 9.h : 16.h,
                      fit: BoxFit.contain,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
