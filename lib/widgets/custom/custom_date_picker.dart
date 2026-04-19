import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path/path.dart';
import 'package:provider/provider.dart';
import '../../providers/stay_view/check_availablity_bybranch_provider.dart';

void CustomDateDialog(
  BuildContext context,
  List<DateTime?> initialDates,
  Function(List<DateTime?>) onDatesChanged,
  Function(DateTime, DateTime) onAvailabilityCheck,
  Function showSnackBar,
) async {
  // A local variable to hold dates temporarily within the dialog
  List<DateTime?> dialogSelectedDates = List.from(initialDates);

  final config = CalendarDatePicker2WithActionButtonsConfig(
    calendarType: CalendarDatePicker2Type.range,
    firstDate: DateTime.now(),
    selectedDayHighlightColor: const Color(0xFF75985E),
    dayTextStyle: const TextStyle(color: Colors.black),
    weekdayLabelTextStyle: const TextStyle(
      fontWeight: FontWeight.w600,
      color: Colors.black,
    ),
    controlsTextStyle: const TextStyle(
      fontWeight: FontWeight.w700,
      color: Color(0xFF75985E),
    ),
    okButton: Text(
      'OK',
      style: TextStyle(
        fontWeight: FontWeight.w600,
        color: const Color(0xFF75985E),
        fontSize: 13.sp,
      ),
    ),
    cancelButton: Text(
      'CANCEL',
      style: TextStyle(
        fontWeight: FontWeight.w500,
        color: Colors.grey[700],
        fontSize: 13.sp,
      ),
    ),
  );

  final values = await showDialog<List<DateTime?>>(
    context: context,
    builder: (_) => Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Material(
          elevation: 10,
          color: Colors.white,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 340.w, maxHeight: 440.h),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: CalendarDatePicker2WithActionButtons(
                  config: config,
                  value: dialogSelectedDates,
                  onValueChanged: (dates) {
                    dialogSelectedDates = dates;
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  if (values != null && values.isNotEmpty) {
    // Validate and adjust date range
    List<DateTime?> adjustedDates = List.from(values);

    if (adjustedDates.length > 1 && adjustedDates[0] != null && adjustedDates[1] != null) {
      final difference = adjustedDates[1]!.difference(adjustedDates[0]!).inDays;
      if (difference >= 7) {
        adjustedDates[1] = adjustedDates[0]!.add(const Duration(days: 6));
        showSnackBar(
          'The date range cannot exceed 7 days.',
          isError: true,
        );
      }
    } else if (adjustedDates.length == 1 && adjustedDates[0] != null) {
      adjustedDates.add(adjustedDates[0]!.add(const Duration(days: 6)));
    }
    onDatesChanged(adjustedDates);
    final startDate = adjustedDates.isNotEmpty ? adjustedDates[0] : null;
    final endDate = adjustedDates.length > 1 ? adjustedDates[1] : null;
    if (startDate != null && endDate != null) {
      onAvailabilityCheck(startDate, endDate);
    }
  }
}

Future<void> _checkAvailability(
  BuildContext context,
  DateTime checkIn,
  DateTime checkOut,
  Function stateUpdate,
  Function(String, {bool isError}) showSnackBar,
  bool mounted,
) async {
  final provider = Provider.of<CheckAvailablityBybranchProvider>(context, listen: false);

  stateUpdate();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    provider.resetAvailability();
  });

  final success = await provider.checkAvailabilityByBranch(
    checkIn,
    checkOut,
    context: context,
  );

  if (!mounted) return;

  if (success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(provider.successMessage ?? 'Availability Checked!'), backgroundColor: Colors.green),
    );
  } else {
    showSnackBar(provider.error ?? 'Failed to check availability', isError: true);
  }
}