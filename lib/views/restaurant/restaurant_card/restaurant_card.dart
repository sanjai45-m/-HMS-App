import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/restaurant/restaurant_card/imageloading.dart';
import 'package:hms_backoffice/views/restaurant/restaurant_detail_screen/restaurant_detail_screen.dart';
import 'package:hms_backoffice/views/restaurant/restaurant_model.dart';
import 'package:responsive_builder/responsive_builder.dart';

class RestaurantCard extends StatelessWidget {
  final RestaurantModel data;
  final bool canEditAndDelete;
  const RestaurantCard({
    super.key,
    required this.data,
    required this.canEditAndDelete,
  });

  Color get _statusBg =>
      data.status == true ? const Color(0xFFF4FFF1) : const Color(0xFFFFF1F1);

  Color get _statusBorder =>
      data.status == true ? const Color(0xFFD7F2CD) : const Color(0xFFF8C8C8);

  Color get _statusText =>
      data.status == true ? const Color(0xFF1FA155) : const Color(0xFFD32F2F);

  Widget _buildDaysText(bool isTablet) {
    if (data.operatingDays != null && data.operatingDays!.isNotEmpty) {
      final dayorder = {
        'Monday': 1,
        'Tuesday': 2,
        'Wednesday': 3,
        'Thursday': 4,
        'Friday': 5,
        'Saturday': 6,
        'Sunday': 7,
      };
      final sortorder = List.from(data.operatingDays!)
        ..sort((a, b) {
          final aOrder = dayorder[a.dayName ?? ''] ?? 8;
          final bOrder = dayorder[b.dayName ?? ''] ?? 8;
          return aOrder.compareTo(bOrder);
        });
      return Row(
        children: sortorder.map((day) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.w),
            child: Text(
              _getShortDayName(day.dayName ?? ""),
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 11.sp,
                fontWeight: day.status == true
                    ? FontWeight.w600
                    : FontWeight.w500,
                color: day.status == true
                    ? const Color(0xFF2F69FF)
                    : const Color.fromARGB(255, 160, 182, 217),
                decoration: day.status == true
                    ? TextDecoration.underline
                    : TextDecoration.none,
                decorationThickness: 2,
              ),
            ),
          );
        }).toList(),
      );
    }

    const List<String> shortDays = [];
    return Row(
      children: shortDays.map((day) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 2.w),
          child: Text(
            day,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              fontWeight: FontWeight.w500,
              color: const Color.fromARGB(255, 160, 182, 217),
            ),
          ),
        );
      }).toList(),
    );
  }

  String _getShortDayName(String fullDayName) {
    switch (fullDayName.toLowerCase()) {
      case 'monday':
        return 'M';
      case 'tuesday':
        return 'T';
      case 'wednesday':
        return 'W';
      case 'thursday':
        return 'T';
      case 'friday':
        return 'F';
      case 'saturday':
        return 'S';
      case 'sunday':
        return 'S';
      default:
        return fullDayName.isNotEmpty ? fullDayName[0] : '';
    }
  }

  Widget _buildServiceInfo(bool isTablet) {
    final List<Widget> serviceWidgets = [];

    // Room Service Status (Shows both True and False states)
    serviceWidgets.add(
      Transform.translate(
        offset: Offset(-4.w, -2.h),
        child: Row(
          children: [
            Image.asset(
              "assets/images/roomservice.png",
              width: isTablet ? 10.w : 16.w,
              height: isTablet ? 10.h : 16.h,
              // Change color to Grey if not available, or keep Red
              color: data.hasRoomService == true
                  ? const Color(0xFFD04A4A)
                  : Colors.grey,
            ),
            SizedBox(width: 5.w),
            Text(
              data.hasRoomService == true
                  ? "Room service Available"
                  : "No Room service Available",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 10.sp,
                // Dark color for available, lighter grey for unavailable
                color: data.hasRoomService == true
                    ? const Color(0xFF303030)
                    : Colors.grey.shade600,
                fontWeight: data.hasRoomService == true
                    ? FontWeight.w500
                    : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );

    // Buffet Available (Only shows if true)
    if (data.hasBuffet == true) {
      serviceWidgets.add(
        Transform.translate(
          offset: Offset(-4.w, -2.h),
          child: Row(
            children: [
              SizedBox(width: 5.w),
              Text(
                "Buffet Available",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 10.sp,
                  color: const Color(0xFF303030),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: serviceWidgets,
    );
  }

  String _buildCategories() {
    final List<String> categories = [];

    if (data.restaurantTypes != null && data.restaurantTypes!.isNotEmpty) {
      categories.addAll(
        data.restaurantTypes!.map((type) => type.typeName ?? ""),
      );
    }

    final uniqueCategories = categories
        .where((cat) => cat.isNotEmpty)
        .toSet()
        .toList();

    return uniqueCategories.isNotEmpty
        ? uniqueCategories.join(", ")
        : "Restaurant";
  }

  @override
  Widget build(BuildContext context) {
    print('Restaurant: ${data.name}');
    print('Restaurant Types: ${data.restaurantTypes}');
    print('Cuisines: ${data.cuisines}');

    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final bool isTablet =
            sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return GestureDetector(
          onTap: () {
            Map<String, Map<String, String>> operationalTimings = {};
            if (data.operatingDays != null) {
              for (final day in data.operatingDays!) {
                if (day.status == true) {
                  operationalTimings[day.dayName ?? ''] = {
                    'start': day.operationalStartTime ?? data.openTime ?? '',
                    'end': day.operationalEndTime ?? data.closeTime ?? '',
                  };
                }
              }
            }

            List<Map<String, String>> mealTimings = [];

            if (data.breakfastStart != null &&
                data.breakfastStart!.isNotEmpty &&
                data.breakfastEnd != null &&
                data.breakfastEnd!.isNotEmpty) {
              mealTimings.add({
                'title': 'Breakfast',
                'start': data.breakfastStart!,
                'end': data.breakfastEnd!,
              });
            }

            // Lunch
            if (data.lunchStart != null &&
                data.lunchStart!.isNotEmpty &&
                data.lunchEnd != null &&
                data.lunchEnd!.isNotEmpty) {
              mealTimings.add({
                'title': 'Lunch',
                'start': data.lunchStart!,
                'end': data.lunchEnd!,
              });
            }

            // Dinner
            if (data.dinnerStart != null &&
                data.dinnerStart!.isNotEmpty &&
                data.dinnerEnd != null &&
                data.dinnerEnd!.isNotEmpty) {
              mealTimings.add({
                'title': 'Dinner',
                'start': data.dinnerStart!,
                'end': data.dinnerEnd!,
              });
            }

            // Buffet
            if (data.hasBuffet == true &&
                data.buffetStart != null &&
                data.buffetStart!.isNotEmpty &&
                data.buffetEnd != null &&
                data.buffetEnd!.isNotEmpty) {
              mealTimings.add({
                'title': 'Buffet',
                'start': data.buffetStart!,
                'end': data.buffetEnd!,
              });
            }

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RestaurantDetailScreen(
                  restaurantid: data.id,
                  name: data.name,
                  displayName: data.name,
                  restaurantTypes:
                      data.restaurantTypes
                          ?.map((type) => type.typeName ?? "")
                          .where((name) => name.isNotEmpty)
                          .toList() ??
                      [],
                  cuisines:
                      data.cuisines
                          ?.map((cuisine) => cuisine.cuisineName ?? "")
                          .where((name) => name.isNotEmpty)
                          .toList() ??
                      [],
                  description: data.description ?? "No description available",
                  status: data.status,
                  createdOn: data.createdOn ?? '',
                  updatedOn: data.updatedOn ?? '',
                  operationalTimings: operationalTimings,
                  mealTimings: mealTimings,
                  mobileNumber: data.mobileNumber,
                  email: data.email,
                  hasRoomService: data.hasRoomService,
                  images: data.images ?? [],
                  amenities: data.amenities ?? [],
                  restaurantId: data.restaurantId,
                  branchName: data.branchName,
                  openingTime: data.openTime,
                  closingTime: data.closeTime,
                  hasBuffet: data.hasBuffet,
                  breakfastStart: data.breakfastStart,
                  breakfastEnd: data.breakfastEnd,
                  lunchStart: data.lunchStart,
                  lunchEnd: data.lunchEnd,
                  dinnerStart: data.dinnerStart,
                  dinnerEnd: data.dinnerEnd,
                  operatingDays: data.operatingDays ?? [],
                  canEditAndDelete: canEditAndDelete,
                ),
              ),
            );
          },
          child: Container(
            width: isTablet ? 400.w : 382.w,
            height: isTablet ? 75.h : 85.h,
            padding: EdgeInsets.fromLTRB(8.w, 7.h, 8.w, 7.h),
            margin: EdgeInsets.only(bottom: 12.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1A000000),
                  offset: Offset(0, 1),
                  blurRadius: 2,
                ),
              ],
            ),

            child: Row(
              children: [
                fixedImage(data.image),
                SizedBox(width: 16.w),

                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.name.isNotEmpty ? data.name : "Unnamed Restaurant",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF303030),
                        ),
                      ),

                      SizedBox(height: 4.h),
                      Text(
                        _buildCategories(),
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: const Color(0xFF7A7A7A),
                        ),
                      ),

                      SizedBox(height: 6.h),
                      _buildServiceInfo(isTablet),
                    ],
                  ),
                ),

                // RIGHT COLUMN
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildDaysText(isTablet),
                    SizedBox(height: 24.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: _statusBg,
                        borderRadius: BorderRadius.circular(6.r),
                        border: Border.all(color: _statusBorder),
                      ),
                      child: Text(
                        data.status == true ? "Active" : "InActive",
                        style: TextStyle(
                          color: _statusText,
                          fontSize: isTablet ? 7.sp : 11.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
