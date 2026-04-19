import 'package:flutter/material.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart'
    as dtPicker;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/services/toaster_message/toast_service.dart';

class RestaurantOperationalTab extends StatefulWidget {
  const RestaurantOperationalTab({super.key});
  @override
  State<RestaurantOperationalTab> createState() =>
      _RestaurantOperationalTabState();
}

class _RestaurantOperationalTabState extends State<RestaurantOperationalTab> {
  @override
  void initState() {
    super.initState();
    _ensureDataLoaded();
  }

  void _ensureDataLoaded() {
    if (OperationalHoursData.instance.getData().isEmpty) {
      print("No operational hours data found");
    }
    if (MealTimingsData.instance.getData().isEmpty) {
      print("No meal timings data found");
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Column(
            children: [
              _operationalCard(isTablet),
              SizedBox(height: 10.h),
              _mealCard(isTablet),
              SizedBox(height: 20.h),
            ],
          ),
        );
      },
    );
  }

  Widget _operationalCard(bool isTablet) {
    return ValueListenableBuilder<Map<String, Map<String, String>>>(
      valueListenable: OperationalHoursData.instance.dataNotifier,
      builder: (context, data, child) {
        final hasData = data.isNotEmpty;

        return GestureDetector(
          onTap: () async {
            await _showOperationalSheet(context, isTablet);
            setState(() {});
          },
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      "Operational Hours",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF303030),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      "Select",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 12.sp,
                        color: const Color(0xFF949494),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Icon(
                      Icons.chevron_right,
                      size: isTablet ? 12.sp : 18.sp,
                      color: Colors.grey,
                    ),
                  ],
                ),
                if (hasData) ...[
                  SizedBox(height: 10.h),
                  ...[
                    'Monday',
                    'Tuesday',
                    'Wednesday',
                    'Thursday',
                    'Friday',
                    'Saturday',
                    'Sunday',
                  ].map(
                    (d) => data.containsKey(d)
                        ? Padding(
                            padding: EdgeInsets.only(
                              bottom: d == 'Sunday' ? 0 : 8.h,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  d,
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF303030),
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  "${data[d]!['start']} - ${data[d]!['end']}",
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 11.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF4CAF50),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox(),
                  ),
                ] else ...[
                  SizedBox(height: 8.h),
                  Text(
                    "Tap to set timings for each day of the week.",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.sp,
                      color: const Color(0xFF9E9E9E),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _mealCard(bool isTablet) {
    return ValueListenableBuilder<Map<String, Map<String, String>>>(
      valueListenable: MealTimingsData.instance.dataNotifier,
      builder: (context, data, child) {
        final hasData = data.isNotEmpty;
        return GestureDetector(
          onTap: () async {
            await _showMealSheet(context, isTablet);
            setState(() {});
          },
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      "Meal Timings",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF303030),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      "Select",
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 12.sp,
                        color: const Color(0xFF949494),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Icon(
                      Icons.chevron_right,
                      size: isTablet ? 12.sp : 18.sp,
                      color: Colors.grey,
                    ),
                  ],
                ),
                if (hasData) ...[
                  SizedBox(height: 10.h),
                  ...['Breakfast', 'Lunch', 'Dinner'].map(
                    (m) => data.containsKey(m)
                        ? Padding(
                            padding: EdgeInsets.only(
                              bottom: m == 'Dinner' ? 0 : 8.h,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m,
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF303030),
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  "${data[m]!['start']} - ${data[m]!['end']}",
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 11.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF4CAF50),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox(),
                  ),
                ] else ...[
                  SizedBox(height: 8.h),
                  Text(
                    "Tap to set buffet timings for each meal.",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.sp,
                      color: const Color(0xFF9E9E9E),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showOperationalSheet(
    BuildContext context,
    bool isTablet,
  ) async {
    final height = MediaQuery.sizeOf(context).height * 0.8;
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      barrierColor: Colors.black.withOpacity(0.4),
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (_) => _FixedSheet(
        height: height,
        sheetHeight: isTablet ? 320.h : 450.h,
        title: "",
        child: OperationalHoursSelector(isTablet: isTablet),
      ),
    );
  }

  Future<void> _showMealSheet(BuildContext context, bool isTablet) async {
    final height = MediaQuery.of(context).size.height;
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (_) => _FixedSheet(
        height: height,
        sheetHeight: isTablet ? 175.h : 280.h,
        title: "Select Buffet Timings",
        child: MealTimingsSelector(isTablet: isTablet),
      ),
    );
  }
}

class _FixedSheet extends StatelessWidget {
  final double height;
  final double sheetHeight;
  final String title;
  final Widget child;

  const _FixedSheet({
    required this.height,
    required this.sheetHeight,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            // Transparent overlay covering the entire area
            Positioned.fill(child: Container(color: Colors.transparent)),

            // Content area - prevent closing when clicking on the sheet itself
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: GestureDetector(
                onTap:
                    () {}, // Empty handler to prevent parent GestureDetector from firing
                child: Container(
                  height: sheetHeight,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(22.r),
                    ),
                  ),
                  child: Column(
                    children: [
                      SizedBox(height: isTablet ? 3.h : 8.h),
                      Container(
                        width: isTablet ? 30.w : 44.w,
                        height: isTablet ? 3.h : 5.h,
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                      ),
                      SizedBox(height: isTablet ? 4.h : 12.h),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 12.w : 20.w,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: isTablet ? 5.h : 16.h),
                      Expanded(child: child),
                    ],
                  ),
                ),
              ),
            ),

            Positioned(
              left: 0,
              right: 0,
              bottom: sheetHeight + (isTablet ? 10.h : 15.h),
              child: Center(
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: isTablet ? 32.w : 45.w,
                    height: isTablet ? 32.h : 45.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF484640),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: isTablet ? 11.sp : 18.sp,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OperationalHoursSelector extends StatefulWidget {
  final bool isTablet;
  const OperationalHoursSelector({super.key, required this.isTablet});
  @override
  State<OperationalHoursSelector> createState() =>
      _OperationalHoursSelectorState();
}

class _OperationalHoursSelectorState extends State<OperationalHoursSelector> {
  final days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  final Map<String, bool> enabled = {};
  final Map<String, Map<String, String>> timings = {};

  @override
  void initState() {
    super.initState();
    final existingData = OperationalHoursData.instance.getData();

    for (var d in days) {
      enabled[d] = existingData.containsKey(d);

      if (existingData.containsKey(d)) {
        timings[d] = {
          'start': existingData[d]!['start'] ?? "",
          'end': existingData[d]!['end'] ?? "",
        };
      } else {
        timings[d] = {'start': "", 'end': ""};
      }
    }
  }

  String _fmt(DateTime dt) => DateFormat("hh:mm a").format(dt);

  void _pick(String day, String type) async {
    if (!enabled[day]!) return;
    final picked = await dtPicker.DatePicker.showTimePicker(
      context,
      currentTime: DateTime.now(),
      showSecondsColumn: false,
      locale: dtPicker.LocaleType.en,
    );
    if (picked != null) setState(() => timings[day]![type] = _fmt(picked));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: widget.isTablet ? 10.w : 10.w,
        right: widget.isTablet ? 10.w : 10.w,
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Select Operational Timings',
              style: TextStyle(
                fontSize: widget.isTablet ? 8.sp : 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.zero,
              itemCount: days.length,
              separatorBuilder: (_, __) =>
                  SizedBox(height: widget.isTablet ? 4.h : 5.h),
              itemBuilder: (_, i) {
                final d = days[i];
                final isDayEnabled = enabled[d] ?? false;
                return Row(
                  children: [
                    Transform.scale(
                      scale: widget.isTablet ? 0.75 : 0.9,
                      child: Switch(
                        value: isDayEnabled,
                        onChanged: (v) => setState(() => enabled[d] = v),
                        activeTrackColor: const Color(0xFF6B8E5C),
                      ),
                    ),
                    SizedBox(width: widget.isTablet ? 4.w : 8.w),
                    Expanded(
                      child: Text(
                        d,
                        style: TextStyle(
                          fontSize: widget.isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    _WideTimeBox(
                      time: timings[d]!['start']!.isEmpty
                          ? "Select Start"
                          : timings[d]!['start']!,
                      onTap: () => _pick(d, 'start'),
                      isEnabled: isDayEnabled,
                      isTablet: widget.isTablet,
                    ),
                    SizedBox(width: widget.isTablet ? 4.w : 10.w),
                    _WideTimeBox(
                      time: timings[d]!['end']!.isEmpty
                          ? "Select End"
                          : timings[d]!['end']!,
                      onTap: () => _pick(d, 'end'),
                      isEnabled: isDayEnabled,
                      isTablet: widget.isTablet,
                    ),
                  ],
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.only(
                top: widget.isTablet ? 3.h : 8.h,
                bottom: widget.isTablet ? 3.h : 8.h,
              ),
              child: SizedBox(
                width: double.infinity,
                height: widget.isTablet ? 26.h : 40.h,
                child: ElevatedButton(
                  onPressed: () {
                    for (var d in days) {
                      if (enabled[d] == true) {
                        final start = timings[d]?['start'] ?? "";
                        final end = timings[d]?['end'] ?? "";

                        if (start.isEmpty || end.isEmpty) {
                          ToastService.showError(
                            context,
                            "Please select both start and end time for $d",
                          );
                          return;
                        }
                      }
                    }

                    final save = <String, Map<String, String>>{};
                    enabled.forEach((k, v) {
                      if (v) {
                        save[k] = timings[k]!;
                      }
                    });
                    OperationalHoursData.instance.setData(save);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B8E5C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                  child: Text(
                    "Confirm",
                    style: TextStyle(
                      fontSize: widget.isTablet ? 7.sp : 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MealTimingsSelector extends StatefulWidget {
  final bool isTablet;
  const MealTimingsSelector({super.key, required this.isTablet});
  @override
  State<MealTimingsSelector> createState() => _MealTimingsSelectorState();
}

class _MealTimingsSelectorState extends State<MealTimingsSelector> {
  final meals = ['Breakfast', 'Lunch', 'Dinner'];
  final Map<String, bool> enabled = {};
  final Map<String, Map<String, String>> timings = {};

  @override
  void initState() {
    super.initState();
    _loadExistingData();
  }

  void _loadExistingData() {
    final existingData = MealTimingsData.instance.getData();
    print("=== LOADING EXISTING MEAL DATA ===");
    print("Existing data: $existingData");
    print("Existing keys: ${existingData.keys.toList()}");

    for (var m in meals) {
      final hasCompleteData =
          existingData.containsKey(m) &&
          existingData[m]!['start'] != null &&
          existingData[m]!['start']!.isNotEmpty &&
          existingData[m]!['end'] != null &&
          existingData[m]!['end']!.isNotEmpty;

      enabled[m] = hasCompleteData;

      if (hasCompleteData) {
        timings[m] = {
          'start': existingData[m]!['start']!,
          'end': existingData[m]!['end']!,
        };
        print("Loaded $m: ${timings[m]}");
      } else {
        timings[m] = {'start': "", 'end': ""};
        print("$m not found or incomplete in existing data");
      }
    }
    print("================================");
  }

  String _fmt(DateTime dt) => DateFormat("hh:mm a").format(dt);

  void _pick(String meal, String type) async {
    if (!enabled[meal]!) return;
    final picked = await dtPicker.DatePicker.showTimePicker(
      context,
      currentTime: DateTime.now(),
      showSecondsColumn: false,
      locale: dtPicker.LocaleType.en,
    );
    if (picked != null) {
      setState(() {
        timings[meal]![type] = _fmt(picked);
      });
    }
  }

  void _onSwitchChanged(String meal, bool value) {
    setState(() {
      enabled[meal] = value;
      if (!value) {
        // Clear times when disabling
        timings[meal] = {'start': "", 'end': ""};
        print("Cleared times for $meal");
      }
    });
  }

  void _onConfirm() {
    for (final meal in meals) {
      if (enabled[meal] == true) {
        final start = timings[meal]?['start'] ?? "";
        final end = timings[meal]?['end'] ?? "";

        if (start.isEmpty || end.isEmpty) {
          ToastService.showError(
            context,
            "Please select start and end time for $meal",
          );

          return;
        }
      }
    }

    final save = <String, Map<String, String>>{};
    enabled.forEach((meal, isEnabled) {
      if (isEnabled) {
        save[meal] = {
          'start': timings[meal]!['start']!,
          'end': timings[meal]!['end']!,
        };
      }
    });

    MealTimingsData.instance.setData(save);

    if (context.mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: widget.isTablet ? 10.w : 20.w),
      child: Column(
        children: [
          ...meals.map((m) {
            final isMealEnabled = enabled[m] ?? false;
            final startTime = timings[m]?['start'] ?? "";
            final endTime = timings[m]?['end'] ?? "";

            return Padding(
              padding: EdgeInsets.only(
                bottom: m == 'Dinner' ? 0 : (widget.isTablet ? 6.h : 12.h),
              ),
              child: Row(
                children: [
                  Transform.scale(
                    scale: widget.isTablet ? 0.75 : 0.9,
                    child: Switch(
                      value: isMealEnabled,
                      onChanged: (v) => _onSwitchChanged(m, v),
                      activeTrackColor: const Color(0xFF6B8E5C),
                      activeColor: Colors.white,
                    ),
                  ),
                  SizedBox(width: widget.isTablet ? 4.w : 8.w),
                  Expanded(
                    child: Text(
                      m,
                      style: TextStyle(
                        fontSize: widget.isTablet ? 7.sp : 14.sp,
                        fontWeight: FontWeight.w500,
                        color: isMealEnabled ? Colors.black : Colors.grey,
                      ),
                    ),
                  ),
                  _WideTimeBox(
                    time: startTime.isEmpty ? "Select Start" : startTime,
                    onTap: () => _pick(m, 'start'),
                    isEnabled: isMealEnabled,
                    isTablet: widget.isTablet,
                  ),
                  SizedBox(width: widget.isTablet ? 4.w : 10.w),
                  _WideTimeBox(
                    time: endTime.isEmpty ? "Select End" : endTime,
                    onTap: () => _pick(m, 'end'),
                    isEnabled: isMealEnabled,
                    isTablet: widget.isTablet,
                  ),
                ],
              ),
            );
          }).toList(),
          const Spacer(),

          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.only(
                top: widget.isTablet ? 3.h : 8.h,
                bottom: widget.isTablet ? 4.h : 12.h,
              ),
              child: SizedBox(
                width: double.infinity,
                height: widget.isTablet ? 26.h : 40.h,
                child: ElevatedButton(
                  onPressed: _onConfirm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B8E5C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                  child: Text(
                    "Confirm",
                    style: TextStyle(
                      fontSize: widget.isTablet ? 7.sp : 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WideTimeBox extends StatelessWidget {
  final String time;
  final VoidCallback onTap;
  final bool isEnabled;
  final bool isTablet;
  const _WideTimeBox({
    required this.time,
    required this.onTap,
    required this.isEnabled,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    final displayText = time.isEmpty ? "Select Time" : time;
    final textColor = isEnabled
        ? (time.isEmpty ? Colors.grey.shade500 : Colors.black)
        : Colors.grey.shade500;

    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: Container(
        width: isTablet ? 85.w : 85.w,
        height: isTablet ? 24.h : 20.h,
        padding: EdgeInsets.symmetric(horizontal: isTablet ? 5.w : 8.w),
        decoration: BoxDecoration(
          color: isEnabled ? const Color(0xFFF7F7F7) : const Color(0xFFF0F0F0),
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isEnabled ? Colors.grey.shade300 : Colors.grey.shade200,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                displayText,
                maxLines: 1,
                overflow: TextOverflow.fade,
                style: TextStyle(
                  fontSize: isTablet ? 6.sp : 10.sp,
                  color: textColor,
                  fontStyle: time.isEmpty ? FontStyle.italic : FontStyle.normal,
                ),
              ),
            ),
            SizedBox(width: isTablet ? 2.w : 3.w),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.keyboard_arrow_up,
                  size: isTablet ? 7.sp : 9.sp,
                  color: isEnabled ? Colors.grey : Colors.grey.shade400,
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: isTablet ? 7.sp : 9.sp,
                  color: isEnabled ? Colors.grey : Colors.grey.shade400,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class OperationalHoursData {
  static final OperationalHoursData _i = OperationalHoursData._internal();
  factory OperationalHoursData() => _i;
  OperationalHoursData._internal();
  static OperationalHoursData get instance => _i;

  Map<String, Map<String, String>> _data = {};

  final ValueNotifier<Map<String, Map<String, String>>> dataNotifier =
      ValueNotifier<Map<String, Map<String, String>>>({});

  bool get hasData => _data.isNotEmpty;
  Map<String, Map<String, String>> getData() => Map.from(_data);
  Map<String, Map<String, String>> get data => _data;

  void setData(Map<String, Map<String, String>> d) {
    _data = Map.from(d);
    dataNotifier.value = Map.from(d);
  }

  void clear() {
    _data = {};
    dataNotifier.value = {};
  }
}

class MealTimingsData {
  static final MealTimingsData _i = MealTimingsData._internal();
  factory MealTimingsData() => _i;
  MealTimingsData._internal();
  static MealTimingsData get instance => _i;

  Map<String, Map<String, String>> _data = {};

  final ValueNotifier<Map<String, Map<String, String>>> dataNotifier =
      ValueNotifier<Map<String, Map<String, String>>>({});

  bool get hasData => _data.isNotEmpty;
  Map<String, Map<String, String>> getData() => Map.from(_data);
  Map<String, Map<String, String>> get data => _data;

  void setData(Map<String, Map<String, String>> d) {
    _data = Map.from(d);
    dataNotifier.value = Map.from(d);
  }

  void clear() {
    _data = {};
    dataNotifier.value = {};
  }
}
