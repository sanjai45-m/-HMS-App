import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/restaurant/restaurant_management_screen/restaurant_management_screen.dart';
import 'package:hms_backoffice/views/restaurant/update_restaurant_screen/update_restaurant_screen.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:intl/intl.dart';
import 'package:responsive_builder/responsive_builder.dart';

class RestaurantDetailScreen extends StatefulWidget {
  final int restaurantid;
  final String? restaurantId;
  final String? branchName;
  final String? mobileNumber;
  final String? email;
  final String name;
  final String displayName;
  final bool? hasRoomService;
  final bool? hasBuffet;
  final String? openingTime;
  final String? closingTime;
  final List<String> restaurantTypes;
  final List<String> cuisines;
  final List<dynamic> images;
  final List<String> amenities;
  final String description;
  final bool status;
  final String createdOn;
  final String updatedOn;
  final bool canEditAndDelete;

  final Map<String, Map<String, String>> operationalTimings;
  final List<Map<String, String>> mealTimings;

  final String? breakfastStart;
  final String? breakfastEnd;
  final String? lunchStart;
  final String? lunchEnd;
  final String? dinnerStart;
  final String? dinnerEnd;
  final List<dynamic> operatingDays;

  const RestaurantDetailScreen({
    super.key,
    required this.name,
    required this.displayName,
    required this.restaurantTypes,
    required this.cuisines,
    required this.description,
    required this.status,
    required this.createdOn,
    required this.updatedOn,
    required this.operationalTimings,
    required this.mealTimings,
    this.restaurantId,
    this.branchName,
    this.mobileNumber,
    this.email,
    this.hasRoomService,
    this.openingTime,
    this.closingTime,
    required this.images,
    required this.amenities,
    this.hasBuffet,
    required this.restaurantid,
    this.breakfastStart,
    this.breakfastEnd,
    this.lunchStart,
    this.lunchEnd,
    this.dinnerStart,
    this.dinnerEnd,
    required this.operatingDays,
    required this.canEditAndDelete,
  });

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  Color get _statusBg =>
      widget.status == true ? const Color(0xFFF4FFF1) : const Color(0xFFFFF1F1);

  Color get _statusBorder =>
      widget.status == true ? const Color(0xFFD7F2CD) : const Color(0xFFF8C8C8);

  Color get _statusText =>
      widget.status == true ? const Color(0xFF1FA155) : const Color(0xFFD32F2F);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  String _safeFormatDate(String dateString) {
    if (dateString.isEmpty) return "N/A";

    try {
      final isoDate = DateTime.tryParse(dateString);
      if (isoDate != null) {
        return DateFormat('dd MMM yyyy').format(isoDate);
      }

      return dateString;
    } catch (e) {
      return dateString; // Fallback to original string on error
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => RestaurantManagementScreen(),
            ),
          );
        }
      },
      child: ResponsiveBuilder(
        builder: (context, sizingInfo) {
          final bool isTablet =
              sizingInfo.deviceScreenType == DeviceScreenType.tablet;
          final double pad = isTablet ? 16.w : 16.w;
          return Scaffold(
            backgroundColor: const Color(0xFFF4F5F4),

            appBar: GradientAppBar(
              title: "Restaurant Details",
              onBack: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => RestaurantManagementScreen(),
                ),
              ),
            ),

            body: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    color: Colors.white,
                    padding: EdgeInsets.only(bottom: 16.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name + Edit Row
                        Padding(
                          padding: EdgeInsets.fromLTRB(pad, 12.h, pad, 6.h),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  widget.name,
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF121319),
                                  ),
                                ),
                              ),
                              if (widget.canEditAndDelete)
                                GestureDetector(
                                  // In RestaurantDetailScreen's Edit button onTap
                                  onTap: () async {
                                    print('Passing data to Update screen:');
                                    print('Mobile: ${widget.mobileNumber}');
                                    print('Email: ${widget.email}');
                                    print(
                                      'Meal Timings: ${widget.mealTimings}',
                                    );

                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => UpdateRestaurantScreen(
                                          restaurantid: widget.restaurantid,
                                          name: widget.name,
                                          restaurantTypes:
                                              widget.restaurantTypes,
                                          cuisines: widget.cuisines,
                                          description: widget.description,
                                          operationalTimings:
                                              widget.operationalTimings,
                                          mealTimings: widget.mealTimings,
                                          operatingDays: widget.operatingDays,
                                          mobilenumber:
                                              widget.mobileNumber ?? '',
                                          email: widget.email ?? '',
                                          hasRoomService: widget.hasRoomService,
                                          images: widget.images,
                                          breakfastStart: widget.breakfastStart,
                                          breakfastEnd: widget.breakfastEnd,
                                          lunchStart: widget.lunchStart,
                                          lunchEnd: widget.lunchEnd,
                                          dinnerStart: widget.dinnerStart,
                                          dinnerEnd: widget.dinnerEnd,
                                          status: widget.status,
                                          amenities: widget.amenities,
                                          createdon: widget.createdOn,
                                          updatedon: widget.updatedOn,
                                          displayname: widget.displayName,
                                          canEditAndDelete:
                                              widget.canEditAndDelete,
                                        ),
                                      ),
                                    );

                                    // Handle the result from Update screen
                                    if (result != null && mounted) {
                                      if (result is Map<String, dynamic>) {
                                        print(
                                          'Received updated data from Update screen: $result',
                                        );

                                        // Extract meal timings from result
                                        final Map<String, Map<String, String>>?
                                        resultMealTimings =
                                            result['mealTimings']
                                                is Map<
                                                  String,
                                                  Map<String, String>
                                                >
                                            ? result['mealTimings']
                                                  as Map<
                                                    String,
                                                    Map<String, String>
                                                  >
                                            : null;

                                        // Convert to list format for Detail screen
                                        List<Map<String, String>>
                                        mealTimingsList = [];
                                        if (resultMealTimings != null &&
                                            resultMealTimings.isNotEmpty) {
                                          mealTimingsList = resultMealTimings
                                              .entries
                                              .map((e) {
                                                return {
                                                  'title': e.key,
                                                  'start':
                                                      e.value['start'] ?? '',
                                                  'end': e.value['end'] ?? '',
                                                };
                                              })
                                              .toList();
                                        }

                                        // Refresh with updated data
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                RestaurantDetailScreen(
                                                  name:
                                                      result['name'] ??
                                                      widget.name,
                                                  displayName:
                                                      widget.displayName,
                                                  restaurantTypes:
                                                      (result['restaurantTypes']
                                                          as List<String>?) ??
                                                      widget.restaurantTypes,
                                                  cuisines:
                                                      (result['cuisines']
                                                          as List<String>?) ??
                                                      widget.cuisines,
                                                  description:
                                                      result['description'] ??
                                                      widget.description,
                                                  status:
                                                      result['status'] ??
                                                      widget.status,
                                                  createdOn: widget.createdOn,
                                                  updatedOn: widget.updatedOn,
                                                  operationalTimings:
                                                      (result['operationalTimings']
                                                          as Map<
                                                            String,
                                                            Map<String, String>
                                                          >?) ??
                                                      widget.operationalTimings,
                                                  mealTimings:
                                                      mealTimingsList.isNotEmpty
                                                      ? mealTimingsList
                                                      : widget.mealTimings,
                                                  images:
                                                      (result['images']
                                                          as List<dynamic>?) ??
                                                      widget.images,
                                                  amenities:
                                                      (result['amenities']
                                                          as List<String>?) ??
                                                      widget.amenities,
                                                  restaurantid:
                                                      widget.restaurantid,
                                                  operatingDays:
                                                      widget.operatingDays,
                                                  canEditAndDelete:
                                                      widget.canEditAndDelete,
                                                  restaurantId:
                                                      widget.restaurantId,
                                                  branchName: widget.branchName,
                                                  mobileNumber:
                                                      result['mobileNumber'] ??
                                                      widget.mobileNumber,
                                                  email:
                                                      result['email'] ??
                                                      widget.email,
                                                  hasRoomService:
                                                      result['hasRoomService'] ??
                                                      widget.hasRoomService,
                                                  hasBuffet: widget.hasBuffet,
                                                  openingTime:
                                                      result['openingTime'] ??
                                                      widget.openingTime,
                                                  closingTime:
                                                      result['closingTime'] ??
                                                      widget.closingTime,
                                                  breakfastStart:
                                                      result['breakfastStart'] ??
                                                      widget.breakfastStart,
                                                  breakfastEnd:
                                                      result['breakfastEnd'] ??
                                                      widget.breakfastEnd,
                                                  lunchStart:
                                                      result['lunchStart'] ??
                                                      widget.lunchStart,
                                                  lunchEnd:
                                                      result['lunchEnd'] ??
                                                      widget.lunchEnd,
                                                  dinnerStart:
                                                      result['dinnerStart'] ??
                                                      widget.dinnerStart,
                                                  dinnerEnd:
                                                      result['dinnerEnd'] ??
                                                      widget.dinnerEnd,
                                                ),
                                          ),
                                        );
                                      }
                                    }
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10.w,
                                      vertical: 6.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEEF2FF),
                                      borderRadius: BorderRadius.circular(6.r),
                                    ),
                                    child: Row(
                                      children: [
                                        Image.asset(
                                          'assets/images/edit.png',
                                          width: isTablet ? 10.w : 15.w,
                                          height: isTablet ? 10.h : 15.h,
                                          color: const Color(0xFF4260BA),
                                        ),
                                        SizedBox(width: 6.w),
                                        Text(
                                          "Edit",
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 11.sp,
                                            fontWeight: FontWeight.w500,
                                            color: const Color(0xFF4260BA),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),

                        const Divider(color: Color(0xFFE0E0E0), thickness: 1),
                        _sectionTitle("Restaurant Type", pad),
                        _chipWrap(
                          widget.restaurantTypes,
                          pad,
                          chipColor: const Color(0xFFE8F4FF),
                        ),
                        SizedBox(height: 10.h),

                        _sectionTitle("Cuisine", pad),
                        _chipWrap(
                          widget.cuisines,
                          pad,
                          chipColor: const Color(0xFFFFF7DB),
                        ),
                        SizedBox(height: 10.h),

                        // Description
                        _sectionTitle("Description", pad),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: pad),
                          child: Text(
                            widget.description,
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 11.sp,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                              color: const Color(0xFF4B5563),
                            ),
                          ),
                        ),
                        SizedBox(height: 10.h),

                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: pad),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _sectionTitle("Status", pad, noPadding: true),
                              SizedBox(height: 6.h),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: isTablet ? 8.w : 8.w,
                                  vertical: isTablet ? 3.h : 5.h,
                                ),
                                decoration: BoxDecoration(
                                  color: _statusBg,
                                  borderRadius: BorderRadius.circular(5.r),
                                  border: Border.all(color: _statusBorder),
                                ),
                                child: Text(
                                  widget.status == true ? 'Active' : 'InActive',
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 11.sp,
                                    fontWeight: FontWeight.w600,
                                    color: _statusText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 10.h),

                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: pad),
                          child: Row(
                            children: [
                              Expanded(
                                child: _infoBox(
                                  "Created On",
                                  _safeFormatDate(widget.createdOn),
                                ),
                              ),
                              SizedBox(width: 40.w),
                              Expanded(
                                child: _infoBox(
                                  "Last Updated On",
                                  _safeFormatDate(widget.updatedOn),
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 10.h),
                      ],
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 5.h),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: isTablet ? 200.w : 255.w,
                        height: isTablet ? 28.h : 35.h,
                        padding: EdgeInsets.all(2.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(5.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TabBar(
                          controller: _tabController,
                          labelPadding: EdgeInsets.zero,
                          indicatorPadding: EdgeInsets.zero,
                          dividerColor: Colors.transparent,
                          isScrollable: false,
                          labelColor: Colors.white,
                          unselectedLabelColor: Colors.black,
                          labelStyle: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          unselectedLabelStyle: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          indicator: BoxDecoration(
                            color: const Color(0xFF75985E),
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                          tabs: [
                            Tab(
                              child: Center(
                                child: Text(
                                  "Operational Timing",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12,
                                  ),
                                ),
                              ),
                            ),
                            Tab(
                              child: Center(
                                child: Text(
                                  "Meal Timing",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(
                    height: 400.h,
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _operationalTimingList(isTablet),
                        _mealTimingList(isTablet),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(bool isTablet, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.access_time_outlined,
            size: isTablet ? 25.w : 40.w,
            color: Colors.grey.shade300,
          ),
          SizedBox(height: 10.h),
          Text(
            message,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, double pad, {bool noPadding = false}) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: noPadding
          ? EdgeInsets.zero
          : EdgeInsets.symmetric(horizontal: pad),
      child: Text(
        title,
        style: TextStyle(
          fontSize: isTablet ? 8.sp : 11.sp,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF4B5563),
        ),
      ),
    );
  }

  Widget _chipWrap(List<String> items, double pad, {required Color chipColor}) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: pad),
      child: Wrap(
        spacing: 8.w,
        runSpacing: 6.h,
        children: items
            .map(
              (e) => Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 6.w : 5.w,
                  vertical: isTablet ? 3.h : 4.h,
                ),
                decoration: BoxDecoration(
                  color: chipColor,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Text(
                  e,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 10.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF303030),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _infoBox(String title, String value) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 11.sp,
            color: const Color(0xFF4B5563),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 11.sp,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF121319),
          ),
        ),
      ],
    );
  }

  Widget _operationalTimingList(bool isTablet) {
    if (widget.operationalTimings.isNotEmpty) {
      final orderedEntries = _getOrderedOperationalEntries(
        widget.operationalTimings,
      );

      return ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        children: orderedEntries.map((entry) {
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.key,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  "${entry.value["start"] ?? "Not set"} - ${entry.value["end"] ?? "Not set"}",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 11.sp,
                    color: const Color(0xFF7A9A5D),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      );
    }

    if (widget.operatingDays.isNotEmpty) {
      final orderedDays = _getOrderedOperatingDays(widget.operatingDays);

      return ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        children: orderedDays.map((day) {
          String? dayName;
          String? startTime;
          String? endTime;

          if (day is Map<String, dynamic>) {
            dayName = day["dayName"]?.toString();
            startTime = day["operationalStartTime"]?.toString();
            endTime = day["operationalEndTime"]?.toString();
          } else {
            dayName = day.dayName;
            startTime = day.operationalStartTime;
            endTime = day.operationalEndTime;
          }

          String formatTime(String? time) {
            if (time == null || time.isEmpty) return "Not set";
            try {
              if (time.contains("AM") || time.contains("PM")) return time;
              final parts = time.split(':');
              if (parts.length >= 2) {
                final hour = int.parse(parts[0]);
                final minute = parts[1];
                if (hour == 0) return "12:$minute AM";
                if (hour < 12) return "$hour:$minute AM";
                if (hour == 12) return "12:$minute PM";
                return "${hour - 12}:$minute PM";
              }
              return time;
            } catch (e) {
              return time ?? "Not set";
            }
          }

          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dayName ?? "Unknown Day",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  "${formatTime(startTime)} - ${formatTime(endTime)}",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 11.sp,
                    color: const Color(0xFF7A9A5D),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      );
    }

    return _buildEmptyState(isTablet, "No Operational Timing");
  }

  List<MapEntry<String, Map<String, String>>> _getOrderedOperationalEntries(
    Map<String, Map<String, String>> operationalTimings,
  ) {
    final dayOrder = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return operationalTimings.entries.toList()..sort((a, b) {
      final aIndex = dayOrder.indexOf(a.key);
      final bIndex = dayOrder.indexOf(b.key);
      return aIndex.compareTo(bIndex);
    });
  }

  List<dynamic> _getOrderedOperatingDays(List<dynamic> operatingDays) {
    final dayOrder = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return List.from(operatingDays)..sort((a, b) {
      String? aDayName;
      String? bDayName;
      if (a is Map<String, dynamic>) {
        aDayName = a["dayName"]?.toString();
      } else {
        aDayName = a.dayName;
      }
      if (b is Map<String, dynamic>) {
        bDayName = b["dayName"]?.toString();
      } else {
        bDayName = b.dayName;
      }
      final aIndex = dayOrder.indexOf(aDayName ?? '');
      final bIndex = dayOrder.indexOf(bDayName ?? '');
      return aIndex.compareTo(bIndex);
    });
  }

  Widget _mealTimingList(bool isTablet) {
    if (widget.mealTimings.isNotEmpty) {
      return ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        children: widget.mealTimings.map((m) {
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m["title"] ?? "Unknown Meal",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  "${m["start"] ?? "Not set"} - ${m["end"] ?? "Not set"}",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 11.sp,
                    color: const Color(0xFF7A9A5D),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      );
    }

    final List<Map<String, String>> mealData = [];
    if (widget.breakfastStart != null && widget.breakfastStart!.isNotEmpty) {
      mealData.add({
        'title': 'Breakfast',
        'start': _formatTimeFrom24Hour(widget.breakfastStart!),
        'end': _formatTimeFrom24Hour(widget.breakfastEnd ?? ''),
      });
    }

    if (widget.lunchStart != null && widget.lunchStart!.isNotEmpty) {
      mealData.add({
        'title': 'Lunch',
        'start': _formatTimeFrom24Hour(widget.lunchStart!),
        'end': _formatTimeFrom24Hour(widget.lunchEnd ?? ''),
      });
    }

    if (widget.dinnerStart != null && widget.dinnerStart!.isNotEmpty) {
      mealData.add({
        'title': 'Dinner',
        'start': _formatTimeFrom24Hour(widget.dinnerStart!),
        'end': _formatTimeFrom24Hour(widget.dinnerEnd ?? ''),
      });
    }

    if (mealData.isNotEmpty) {
      return ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        children: mealData.map((m) {
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m["title"] ?? "Unknown Meal",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  "${m["start"] ?? "Not set"} - ${m["end"] ?? "Not set"}",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    color: const Color(0xFF7A9A5D),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      );
    }

    return _buildEmptyState(isTablet, "No Meal Timing");
  }

  String _formatTimeFrom24Hour(String time24Hour) {
    if (time24Hour.isEmpty) return "Not set";

    try {
      if (time24Hour.contains("AM") || time24Hour.contains("PM")) {
        return time24Hour;
      }

      final timeWithoutSeconds = time24Hour.split(':').sublist(0, 2).join(':');
      final parts = timeWithoutSeconds.split(':');

      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = parts[1];

        if (hour == 0) {
          return "12:$minute AM";
        } else if (hour < 12) {
          return "$hour:$minute AM";
        } else if (hour == 12) {
          return "12:$minute PM";
        } else {
          return "${hour - 12}:$minute PM";
        }
      }
      return time24Hour;
    } catch (e) {
      return time24Hour;
    }
  }
}
