import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/branch/getall_branch_details_model.dart';
import '../../providers/room_availability/room_availability_provider.dart';

class CheckInOutCard extends StatefulWidget {
  final String? selectedSource;
  final ValueChanged<String> onSourceChanged;
  final DateTime? checkInDate; // ← added
  final DateTime? checkOutDate; // ← added
  final ValueChanged<DateTime?> onCheckInChanged; // ← added
  final ValueChanged<DateTime?> onCheckOutChanged; // ← added
  final int lengthOfStay;
  final BranchModel? selectedBranch; // Add this

  const CheckInOutCard({
    super.key,
    this.selectedSource,
    required this.onSourceChanged,
    this.checkInDate,
    this.checkOutDate,
    required this.onCheckInChanged,
    required this.onCheckOutChanged,
    required this.lengthOfStay,
    this.selectedBranch, // Add this
  });

  @override
  State<CheckInOutCard> createState() => _CheckInOutCardState();
}

class _CheckInOutCardState extends State<CheckInOutCard> {
  String? selectedSource;
  TimeOfDay? checkInTime;
  TimeOfDay? checkOutTime;
  int lengthOfStay = 0;
  Future<void> _checkRoomAvailability() async {
    if (widget.checkInDate == null ||
        widget.checkOutDate == null ||
        widget.selectedBranch == null) {
      print('⚠️ Missing required information for availability check');
      return;
    }

    // Get the RoomAvailabilityProvider from context
    final roomAvailabilityProvider = Provider.of<RoomAvailabilityProvider>(
      context,
      listen: false,
    );

    final branchId = widget.selectedBranch!.branchId;

    print('🔍 Checking room availability...');
    print('📍 Branch ID: $branchId');
    print('📅 Check-in: ${widget.checkInDate}');
    print('📅 Check-out: ${widget.checkOutDate}');

    final success = await roomAvailabilityProvider.checkRoomAvailability(
      branchId: branchId,
      checkInDate: widget.checkInDate!,
      checkOutDate: widget.checkOutDate!,
    );

    if (success) {
      print('✅ Room availability check SUCCESS');
      print(
        '📊 Available rooms: ${roomAvailabilityProvider.roomAvailabilityData?.availableCountInNumber}',
      );
      print(
        '💬 Message: ${roomAvailabilityProvider.roomAvailabilityData?.message}',
      );
      print(
        '🔄 Is Available: ${roomAvailabilityProvider.roomAvailabilityData?.isAvailable}',
      );

      // Print available room types with details
      roomAvailabilityProvider.roomAvailabilityData?.availableCount.forEach((
        roomType,
      ) {
        print(
          '''
🏨 Room Type: ${roomType.roomTypeName} 
   Available Rooms: ${roomType.totalAvalableRooms}
   Clean Rooms: ${roomType.cleanRooms.length}
   Base Price: ₹${roomType.basePrice}
   Total Amount: ₹${roomType.totalAmount}
   Room Numbers: ${roomType.roomDetails.map((r) => '${r.roomNo} (${r.roomStatus})').join(', ')}''',
        );
      });
    } else {
      print('❌ Room availability check FAILED');
      print('🚨 Error: ${roomAvailabilityProvider.errorMessage}');
    }
  }

  void _selectDateAndTime(bool isCheckIn) async {
    final DateTime initialDate = isCheckIn
        ? (widget.checkInDate ?? DateTime.now())
        : (widget.checkOutDate ??
              (widget.checkInDate ?? DateTime.now()).add(
                const Duration(days: 1),
              ));

    // FIX: Use the actual time from the existing DateTime or current time
    final TimeOfDay initialTime;
    if (isCheckIn) {
      if (widget.checkInDate != null) {
        initialTime = TimeOfDay.fromDateTime(widget.checkInDate!);
      } else {
        initialTime = TimeOfDay.fromDateTime(DateTime.now());
      }
    } else {
      if (widget.checkOutDate != null) {
        initialTime = TimeOfDay.fromDateTime(widget.checkOutDate!);
      } else {
        // Default checkout time to 11:00 AM if not set
        initialTime = const TimeOfDay(hour: 11, minute: 0);
      }
    }

    final result = await _showDateTimeBottomSheet(
      context: context,
      initialDate: initialDate,
      firstDate: isCheckIn
          ? DateTime.now().add(const Duration(seconds: -1))
          : (widget.checkInDate ?? DateTime.now()).add(const Duration(days: 1)),
      initialTime: initialTime,
      title: isCheckIn ? 'Select Check-In' : 'Select Check-Out',
    );

    if (result != null) {
      final DateTime dateTime = DateTime(
        result.date.year,
        result.date.month,
        result.date.day,
        result.time.hour,
        result.time.minute,
      );

      if (isCheckIn) {
        if (widget.checkOutDate != null &&
            (dateTime.isAfter(widget.checkOutDate!) ||
                dateTime.isAtSameMomentAs(widget.checkOutDate!))) {
          widget.onCheckOutChanged(null);
        }
        widget.onCheckInChanged(dateTime);
        setState(() => checkInTime = result.time);
      } else {
        if (widget.checkInDate != null &&
            (dateTime.isBefore(widget.checkInDate!) ||
                dateTime.isAtSameMomentAs(widget.checkInDate!))) {
          return;
        }
        widget.onCheckOutChanged(dateTime);
        setState(() => checkOutTime = result.time);

        // 🔥 Trigger room availability check when checkout is selected
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _checkRoomAvailability();
        });
      }
    }
  }

  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return "Select Date & Time";
    return DateFormat('MMM dd, yyyy - hh:mm a').format(dateTime);
  }

  @override
  void initState() {
    super.initState();
    selectedSource = widget.selectedSource ?? "OTA";
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onSourceChanged(selectedSource!);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        return Container(
          decoration: const BoxDecoration(color: Colors.white),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 4.h),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: 6.h,
                      horizontal: 6.w,
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final source in [
                            "OTA",
                            "Website",
                            "Travel Agent",
                            "Mobile App",
                            "Corporate",
                          ])
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedSource = source;
                                });
                                widget.onSourceChanged(source);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: EdgeInsets.symmetric(
                                  vertical: 6.h,
                                  horizontal: 12.w,
                                ),
                                margin: EdgeInsets.symmetric(horizontal: 4.w),
                                decoration: BoxDecoration(
                                  color: selectedSource == source
                                      ? const Color(0xFF75985E)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  source,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: selectedSource == source
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10.h),
              SizedBox(
                height: 100.h,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      top: 35.h,
                      bottom: 10.h,
                      child: Container(color: const Color(0xFFEEEEEE)),
                    ),

                    // White card
                    Positioned(
                      top: 0,
                      left: 16.w,
                      right: 16.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: isTablet ? 7.h : 8.h,
                          horizontal: 2.w,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(color: Colors.grey[300]!),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 6.r,
                              offset: Offset(0, 3.h),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _selectDateAndTime(true),
                                child: _buildDateTile(
                                  iconWidget: Image.asset(
                                    "assets/images/green_date_picker.png",
                                    width: isTablet ? 8.sp : 14.sp,
                                    height: isTablet ? 8.sp : 14.sp,
                                  ),
                                  label: "CHECK IN",
                                  value: _formatDateTime(widget.checkInDate),
                                ),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 40.h,
                              color: Colors.grey[300],
                            ),
                            // Check Out
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _selectDateAndTime(false),
                                child: _buildDateTile(
                                  iconWidget: Image.asset(
                                    "assets/images/green_date_picker.png",
                                    width: isTablet ? 8.sp : 14.sp,
                                    height: isTablet ? 8.sp : 14.sp,
                                  ),
                                  label: "CHECK OUT",
                                  value: _formatDateTime(widget.checkOutDate),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Length of stay label
                    Positioned(
                      bottom: 20.h, // reduced from 38
                      child: Container(
                        width: 180.w,
                        alignment: Alignment.center,
                        padding: EdgeInsets.symmetric(
                          vertical: 5.5.h,
                          horizontal: 2.w,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF475CB2),
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(5.r),
                            bottomRight: Radius.circular(5.r),
                          ),
                        ),
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              color: Colors.white,
                            ),
                            children: [
                              const TextSpan(text: "Length of stay: "),
                              TextSpan(
                                text: "${widget.lengthOfStay} Nights",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

Widget _buildDateTile({
  required Widget iconWidget,
  required String label,
  required String value,
}) {
  final isTablet = ScreenUtil().screenWidth > 600;
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 8.w),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0.h, 0.w, 0.h),
              child: Row(
                children: [
                  iconWidget,
                  SizedBox(width: 4.w),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: isTablet ? 7.4.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1FA155),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Padding(
          padding: EdgeInsets.fromLTRB(7.w, 0.h, 0.w, 0.h),
          child: Text(
            value,
            style: TextStyle(
              fontSize: isTablet ? 7.5.sp : 10.sp,
              fontWeight: FontWeight.w400,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    ),
  );
}

class _DateTimeResult {
  final DateTime date;
  final TimeOfDay time;
  _DateTimeResult(this.date, this.time);
}

Future<String?> showBookingSourceBottomSheet(
  BuildContext context,
  List<String> options, {
  String? currentlySelected, // Add this parameter
}) {
  if (options.isEmpty) return Future.value(null);

  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (ctx) {
      final isTablet = ScreenUtil().screenWidth > 600;
      return StatefulBuilder(
        builder: (context, setState) {
          return Container(
            margin: EdgeInsets.only(top: MediaQuery.of(context).viewInsets.top),
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Grab bar
                  Center(
                    child: Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 4.h),

                  // Header: icon, title, close button
                  Row(
                    children: [
                      Image.asset(
                        'assets/images/room.png',
                        height: isTablet ? 10.w : 20.w,
                        width: isTablet ? 10.w : 20.w,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          'Booking Source',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: Icon(Icons.close, size: isTablet ? 15.w : 22.w),
                        onPressed: () => Navigator.of(context).pop(null),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),

                  // Options list
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const ClampingScrollPhysics(),
                    itemCount: options.length,
                    separatorBuilder: (_, __) => SizedBox(height: 5.h),
                    itemBuilder: (context, idx) {
                      final isSelected = options[idx] == currentlySelected;
                      return GestureDetector(
                        onTap: () {
                          Navigator.of(context).pop(options[idx]);
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            vertical: 8.h,
                            horizontal: 12.w,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4.r),
                            boxShadow: [
                              const BoxShadow(
                                color: Color(0x0D000000),
                                blurRadius: 32.0,
                                offset: Offset(0, 0),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  options[idx],
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected
                                        ? const Color(0xFF1FA155)
                                        : Colors.black,
                                  ),
                                ),
                              ),
                              if (isSelected) ...[
                                SizedBox(width: 8.w),
                                Image.asset(
                                  'assets/images/check.png',
                                  width: isTablet ? 10.w : 18.w,
                                  height: isTablet ? 10.w : 18.w,
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

/// Shows a bottom sheet that contains a calendar + simple time pickers (hour, minute, AM/PM).
Future<_DateTimeResult?> _showDateTimeBottomSheet({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required TimeOfDay initialTime,
  String? title,
}) {
  return showModalBottomSheet<_DateTimeResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
    ),
    builder: (ctx) {
      DateTime tempPickedDate = DateTime(
        initialDate.year,
        initialDate.month,
        initialDate.day,
      );

      // FIX: Use the actual initialTime values instead of defaulting to 12:00
      int hour = initialTime.hourOfPeriod == 0 ? 12 : initialTime.hourOfPeriod;
      int minute = initialTime.minute;
      DayPeriod period = initialTime.period;

      final List<TimeOfDay> timeOptions = List.generate(48, (index) {
        final h = (index / 2).floor();
        final m = (index % 2) * 30;
        return TimeOfDay(hour: h, minute: m);
      });

      return StatefulBuilder(
        builder: (context, setState) {
          final isTablet = ScreenUtil().screenWidth > 600;

          TimeOfDay currentTimeOfDay() {
            int finalHour = (period == DayPeriod.pm)
                ? (hour % 12) + 12
                : (hour % 12);
            if (finalHour == 24) finalHour = 0; // Handle midnight
            if (finalHour == 12 && period == DayPeriod.am)
              finalHour = 0; // Handle 12 AM
            return TimeOfDay(hour: finalHour, minute: minute);
          }

          return Container(
            height: isTablet ? 540.h : 420.h,
            padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 20.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title ?? 'Select date & time',
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: Icon(Icons.close, size: 22.w),
                          onPressed: () => Navigator.of(context).pop(null),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CalendarDatePicker2(
                            config: CalendarDatePicker2Config(
                              calendarType: CalendarDatePicker2Type.single,
                              selectedDayHighlightColor: const Color(
                                0xFF75985E,
                              ),
                              centerAlignModePicker: true,
                              customModePickerIcon: const SizedBox(),
                              firstDate: firstDate,
                              lastDate: DateTime(DateTime.now().year + 5),
                              currentDate: tempPickedDate,
                              controlsHeight: 28.h,
                              controlsTextStyle: TextStyle(
                                fontSize: isTablet ? 9.sp : 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                              dayTextStyle: TextStyle(
                                fontSize: isTablet ? 8.sp : 14.sp,
                              ),
                              selectedDayTextStyle: TextStyle(
                                fontSize: isTablet ? 8.sp : 14.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                              dayBorderRadius: BorderRadius.circular(50.r),
                            ),
                            value: [tempPickedDate],
                            onValueChanged: (dates) {
                              if (dates.isNotEmpty && dates.first != null) {
                                setState(() {
                                  tempPickedDate = dates.first!;
                                });
                              }
                            },
                          ),
                          SizedBox(height: 1.h),
                        ],
                      ),
                    ),

                    SizedBox(height: 1.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Selected',
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  color: Colors.grey,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                DateFormat(
                                  'MMM dd, yyyy',
                                ).format(tempPickedDate),
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 14.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 8.w),

                        // FIX: Use separate hour, minute, and AM/PM dropdowns
                        Row(
                          children: [
                            // Hour dropdown (1-12)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 6.w,
                                vertical: 5.h,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                color: Colors.white,
                                border: Border.all(color: Colors.grey[300]!),
                              ),
                              child: SizedBox(
                                height: 18.h,
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<int>(
                                    value: hour,
                                    icon: Icon(
                                      Icons.keyboard_arrow_down,
                                      color: Colors.grey[700],
                                      size: 16.w,
                                    ),
                                    isDense: true,
                                    dropdownColor: Colors.white,
                                    items:
                                        List.generate(
                                          12,
                                          (index) => index + 1,
                                        ).map((h) {
                                          return DropdownMenuItem<int>(
                                            value: h,
                                            child: Text(
                                              h.toString(),
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                    onChanged: (newHour) {
                                      if (newHour != null) {
                                        setState(() {
                                          hour = newHour;
                                        });
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 4.w),

                            // Minute dropdown (00-59)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 6.w,
                                vertical: 5.h,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                color: Colors.white,
                                border: Border.all(color: Colors.grey[300]!),
                              ),
                              child: SizedBox(
                                height: 18.h,
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<int>(
                                    value: minute,
                                    icon: Icon(
                                      Icons.keyboard_arrow_down,
                                      color: Colors.grey[700],
                                      size: 16.w,
                                    ),
                                    isDense: true,
                                    dropdownColor: Colors.white,
                                    items: List.generate(60, (index) => index)
                                        .map((m) {
                                          return DropdownMenuItem<int>(
                                            value: m,
                                            child: Text(
                                              m.toString().padLeft(2, '0'),
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          );
                                        })
                                        .toList(),
                                    onChanged: (newMinute) {
                                      if (newMinute != null) {
                                        setState(() {
                                          minute = newMinute;
                                        });
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 4.w),

                            // AM/PM dropdown
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 6.w,
                                vertical: 5.h,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                color: Colors.white,
                                border: Border.all(color: Colors.grey[300]!),
                              ),
                              child: SizedBox(
                                height: 18.h,
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<DayPeriod>(
                                    value: period,
                                    icon: Icon(
                                      Icons.keyboard_arrow_down,
                                      color: Colors.grey[700],
                                      size: 16.w,
                                    ),
                                    isDense: true,
                                    dropdownColor: Colors.white,
                                    items: [
                                      DropdownMenuItem(
                                        value: DayPeriod.am,
                                        child: Text(
                                          'AM',
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      DropdownMenuItem(
                                        value: DayPeriod.pm,
                                        child: Text(
                                          'PM',
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                    onChanged: (newPeriod) {
                                      if (newPeriod != null) {
                                        setState(() {
                                          period = newPeriod;
                                        });
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF75985E),
                          minimumSize: Size(90.w, 34.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                        onPressed: () {
                          // Convert to final 24-hour format
                          int finalHour = hour % 12;
                          if (period == DayPeriod.pm) finalHour += 12;
                          if (finalHour == 24) finalHour = 0; // Handle midnight
                          if (finalHour == 12 && period == DayPeriod.am)
                            finalHour = 0; // Handle 12 AM

                          final TimeOfDay finalTime = TimeOfDay(
                            hour: finalHour,
                            minute: minute,
                          );
                          Navigator.of(
                            context,
                          ).pop(_DateTimeResult(tempPickedDate, finalTime));
                        },
                        child: Text(
                          'Done',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 13.sp,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

Widget _buildSingleTimeDropdown({
  required TimeOfDay value,
  required List<TimeOfDay> options,
  required ValueChanged<TimeOfDay?> onChanged,
  required BuildContext context,
}) {
  String formatTimeOfDay(TimeOfDay tod) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, tod.hour, tod.minute);
    final format = DateFormat.jm();
    return format.format(dt);
  }

  // FIX: Find the closest matching time instead of exact match
  TimeOfDay? findClosestTime(TimeOfDay target, List<TimeOfDay> options) {
    if (options.isEmpty) return null;

    // First try to find exact match
    try {
      return options.firstWhere(
        (opt) => opt.hour == target.hour && opt.minute == target.minute,
      );
    } catch (e) {
      // If no exact match, find the closest time option
      TimeOfDay? closest;
      int minDifference = 24 * 60; // Max difference in minutes

      for (final option in options) {
        final optionMinutes = option.hour * 60 + option.minute;
        final targetMinutes = target.hour * 60 + target.minute;
        final difference = (optionMinutes - targetMinutes).abs();

        if (difference < minDifference) {
          minDifference = difference;
          closest = option;
        }
      }

      return closest;
    }
  }

  TimeOfDay? currentValue = findClosestTime(value, options);

  return Container(
    padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 5.h),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8.r),
      color: Colors.white,
      border: Border.all(color: Colors.grey[300]!),
    ),
    child: SizedBox(
      height: 18.h,
      child: DropdownButtonHideUnderline(
        child: DropdownButton<TimeOfDay>(
          value: currentValue,
          underline: const SizedBox(),
          icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey[700]),
          isDense: true,
          dropdownColor: Colors.white,
          items: options.map((time) {
            return DropdownMenuItem<TimeOfDay>(
              alignment: Alignment.center,
              value: time,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  formatTimeOfDay(time),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    ),
  );
}

/// Helper for building the time dropdowns (hour/minute)
DropdownButton<int> _buildTimeDropdown({
  required int value,
  required List<int> items,
  required ValueChanged<int?> onChanged,
  bool isPadded = false,
}) {
  return DropdownButton<int>(
    value: value,
    underline: const SizedBox(),
    icon: const SizedBox(),
    items: items
        .map(
          (val) => DropdownMenuItem(
            value: val,
            child: Text(
              isPadded ? val.toString().padLeft(2, '0') : val.toString(),
            ),
          ),
        )
        .toList(),
    onChanged: onChanged,
  );
}

/// Helper for building the period dropdown (AM/PM)
DropdownButton<DayPeriod> _buildPeriodDropdown({
  required DayPeriod value,
  required ValueChanged<DayPeriod?> onChanged,
}) {
  return DropdownButton<DayPeriod>(
    value: value,
    underline: const SizedBox(),
    items: DayPeriod.values
        .map(
          (p) => DropdownMenuItem(
            value: p,
            child: Text(
              p == DayPeriod.am ? 'AM' : 'PM',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ),
        )
        .toList(),
    onChanged: onChanged,
  );
}

String _formatTimePreview(int hour12, int minute, DayPeriod period) {
  final String hh = hour12.toString().padLeft(2, '0');
  final String mm = minute.toString().padLeft(2, '0');
  final String ampm = period == DayPeriod.am ? 'AM' : 'PM';
  return '$hh:$mm $ampm';
}
