import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AlwaysOnTopTextField extends StatelessWidget {
  final String label;
  final String? suffixImagePath;
  final VoidCallback? onSuffixTap;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final Function(String)? onChanged;
  final TextInputType keyboardType;
  final int maxLines;
  final int? maxLength;
  final List<TextInputFormatter>? textInputFormatter;
  final bool isRequired;

  const AlwaysOnTopTextField({
    super.key,
    required this.label,
    this.suffixImagePath,
    this.onSuffixTap,
    this.controller,
    this.validator,
    this.onChanged,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.maxLength,
    this.textInputFormatter,
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return TextFormField(
      controller: controller,
      validator: validator,
      onChanged: onChanged,
      style: TextStyle(color: Colors.black, fontSize: isTablet ? 8.sp : 12.sp),
      keyboardType: maxLines > 1 ? TextInputType.multiline : keyboardType,
      maxLines: maxLines,
      maxLength: maxLength,
      textInputAction: maxLines > 1 ? TextInputAction.newline : null,

      inputFormatters: keyboardType == TextInputType.number
          ? [FilteringTextInputFormatter.digitsOnly]
          : textInputFormatter != null
          ? textInputFormatter
          : [], // default = allow everything

      decoration: InputDecoration(
        counterText: '',
        label: RichText(
          text: TextSpan(
            text: label,
            style: TextStyle(
              color: Colors.grey,
              fontSize: isTablet ? 8.sp : 12.sp,
            ),
            children: isRequired
                ? [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: isTablet ? 8.sp : 12.sp,
                      ),
                    ),
                  ]
                : [],
          ),
        ),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        isDense: true,
        labelStyle: TextStyle(
          color: Colors.grey,
          fontSize: isTablet ? 8.sp : 12.sp,
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5.r),
          borderSide: const BorderSide(color: Color(0xffE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5.r),
          borderSide: BorderSide(color: Colors.green, width: 1.2),
        ),
        suffixIconConstraints: BoxConstraints(minHeight: 20.h, minWidth: 20.w),
        suffixIcon: (suffixImagePath != null && suffixImagePath!.isNotEmpty)
            ? GestureDetector(
                onTap: onSuffixTap,
                child: Padding(
                  padding: EdgeInsets.all(isTablet ? 4.0.w : 8.0.w),
                  child: Image.asset(
                    suffixImagePath!,
                    width: isTablet ? 10.w : 20.w,
                    height: isTablet ? 10.h : 20.h,
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

class AlwaysOnTopDropdownField<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<T> items;
  final String Function(T)? itemLabel;
  final Function(T?)? onChanged;
  final String? suffixImagePath;
  final String? Function(T?)? validator;

  const AlwaysOnTopDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.itemLabel,
    this.suffixImagePath,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return DropdownButtonFormField<T>(
      value: value,
      validator: validator,
      onChanged: onChanged,
      style: TextStyle(color: Colors.black, fontSize: isTablet ? 8.sp : 10.sp),
      decoration: InputDecoration(
        labelText: label,
        hintText: 'Select ID Proof',
        hintStyle: TextStyle(
          color: Color(0xFF263238),
          fontSize: isTablet ? 8.sp : 11.sp,
        ),
        floatingLabelBehavior: FloatingLabelBehavior.always,

        labelStyle: TextStyle(
          color: Colors.grey,
          fontSize: isTablet ? 8.sp : 12.sp,
        ),

        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5.r),
          borderSide: const BorderSide(color: Color(0xffE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5.r),
          borderSide: BorderSide(color: Colors.green),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5.r),
          borderSide: BorderSide(color: Colors.red, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5.r),
          borderSide: BorderSide(color: Colors.red),
        ),
      ),
      icon: const Icon(Icons.keyboard_arrow_down),
      items: items.map((item) {
        return DropdownMenuItem<T>(
          value: item,
          child: Text(
            itemLabel != null ? itemLabel!(item) : item.toString(),
            style: TextStyle(fontSize: isTablet ? 8.sp : 10.sp),
          ),
        );
      }).toList(),
    );
  }
}

class AlwaysOnTopDatePickerField extends StatefulWidget {
  final String label;
  final DateTime? value;
  final Function(DateTime) onChanged;
  final TextEditingController? controller; // For backend format
  final String? Function(String?)? validator;
  final bool allowFutureDates;
  final bool dateOnly;
  final String? suffixImagePath;

  const AlwaysOnTopDatePickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.controller,
    this.validator,
    this.allowFutureDates = false,
    this.dateOnly = false,
    this.suffixImagePath,
  });

  @override
  State<AlwaysOnTopDatePickerField> createState() =>
      _AlwaysOnTopDatePickerFieldState();
}

class _AlwaysOnTopDatePickerFieldState
    extends State<AlwaysOnTopDatePickerField> {
  late TextEditingController _displayController;

  @override
  void initState() {
    super.initState();
    _displayController = TextEditingController();
    _updateDisplayValue();
  }

  @override
  void didUpdateWidget(AlwaysOnTopDatePickerField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _updateDisplayValue();
    }
  }

  @override
  void dispose() {
    _displayController.dispose();
    super.dispose();
  }

  void _updateDisplayValue() {
    // Display in DD-MM-YYYY format
    if (widget.value != null) {
      final date = widget.value!;
      _displayController.text =
          "${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}";
    } else {
      _displayController.text = "--Select Date--";
    }
  }

  String _formatDateForBackend(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: widget.value ?? now.subtract(const Duration(days: 1)),
      firstDate: DateTime(1900),
      lastDate: widget.allowFutureDates
          ? DateTime(2100)
          : now.subtract(const Duration(days: 1)),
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

    DateTime finalDate = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
    );

    // Update backend controller with YYYY-MM-DD format
    if (widget.controller != null) {
      widget.controller!.text = _formatDateForBackend(finalDate);
    }

    // Update display controller with DD-MM-YYYY format
    _displayController.text =
        "${finalDate.day.toString().padLeft(2, '0')}-${finalDate.month.toString().padLeft(2, '0')}-${finalDate.year}";

    widget.onChanged(finalDate);
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return GestureDetector(
      onTap: () => _pickDate(context),
      child: AbsorbPointer(
        child: TextFormField(
          controller: _displayController, // Use display controller
          validator: widget.validator,
          decoration: InputDecoration(
            labelText: widget.label,
            floatingLabelBehavior: FloatingLabelBehavior.always,
            isDense: true,
            labelStyle: TextStyle(
              color: Colors.grey,
              fontSize: isTablet ? 8.sp : 12.sp,
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 12.w,
              vertical: 8.h,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5.r),
              borderSide: const BorderSide(color: Color(0xffE0E0E0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5.r),
              borderSide: BorderSide(
                color: Colors.green.shade600,
                width: 1.2.w,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5.r),
              borderSide: BorderSide(color: Colors.red, width: 1.w),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5.r),
              borderSide: BorderSide(color: Colors.red, width: 1.2.w),
            ),
            suffixIconConstraints: BoxConstraints(
              minHeight: 20.h,
              minWidth: 20.w,
            ),
            suffixIcon: widget.suffixImagePath != null
                ? Padding(
                    padding: EdgeInsets.all(8.w),
                    child: Image.asset(
                      widget.suffixImagePath!,
                      width: isTablet ? 10.w : 20.w,
                      height: isTablet ? 10.h : 20.h,
                    ),
                  )
                : null,
          ),
          style: TextStyle(
            color: Colors.black,
            fontSize: isTablet ? 8.sp : 12.sp,
          ),
          readOnly: true,
        ),
      ),
    );
  }
}
