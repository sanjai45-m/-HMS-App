import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/models/restaurant_model/restaurant_details_model.dart';
import 'package:hms_backoffice/models/restaurant_model/get_all_restaurant_response_model.dart';
import 'package:hms_backoffice/views/restaurant/restaurant_card/restaurant_card.dart';
import 'package:hms_backoffice/views/restaurant/restaurant_model.dart';
import 'package:intl/intl.dart';
import 'restaurant_management_controller.dart';

class RestaurantList extends StatelessWidget {
  final RestaurantManagementController controller;
  final bool isTablet;
  final bool canEditAndDelete;

  const RestaurantList({
    super.key,
    required this.controller,
    required this.isTablet,
    required this.canEditAndDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (controller.displayRestaurants.isEmpty && !controller.isLoadMore) {
      return _buildEmptyState();
    }

    final groupedRestaurants = controller.getGroupedRestaurants();
    final entries = groupedRestaurants.entries.toList();

    return ListView.builder(
      controller: controller.scrollController,
      padding: EdgeInsets.fromLTRB(15.w, 10.h, 15.w, 90.h),
      itemCount: entries.length + (controller.isLoadMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (controller.isLoadMore && index == entries.length) {
          return _buildLoadMoreIndicator();
        }

        final entry = entries[index];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: 6.h, top: 10.h),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/calender.png',
                    width: isTablet ? 10.w : 16.w,
                    height: isTablet ? 10.h : 16.h,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                  DateFormat('dd MMM yyyy').format(_parseDateString(entry.key)),
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF444444),
                    ),
                  ),
                ],
              ),
            ),
            ...entry.value.map((restaurantData) {
              return RestaurantCard(
                data: RestaurantModel(
                  id: (restaurantData["restaurantId"] is int)
                      ? restaurantData["restaurantId"] as int
                      : int.tryParse(restaurantData["restaurantId"]?.toString() ?? '0') ?? 0,
                  createdOn: restaurantData["createdDate"] ?? '',
                  updatedOn: restaurantData["updatedDate"] ?? '',
                  name: restaurantData["name"] ?? "Unnamed Restaurant",
                  category: restaurantData["category"] ?? "Restaurant",
                  status: restaurantData["status"] ?? true,
                  service: restaurantData["service"] ?? "",
                  days: restaurantData["days"] ?? "",
                  openTime: _formatTime(restaurantData["openTime"]),
                  closeTime: _formatTime(restaurantData["closeTime"]),
                  image: _extractImageUrl(restaurantData["images"]),
                  restaurantId:
                  restaurantData["restaurantId"]?.toString() ?? "",
                  branchName: restaurantData["branchName"] ?? "",
                  mobileNumber: restaurantData["mobileNumber"]?.toString(),
                  email: restaurantData["email"],
                  description: restaurantData["description"],
                  hasRoomService: restaurantData["hasRoomService"] == true,
                  hasBuffet: restaurantData["hasBuffet"] == true,
                  breakfastStart: _formatTime(restaurantData["breakfastStart"]),
                  breakfastEnd: _formatTime(restaurantData["breakfastEnd"]),
                  lunchStart: _formatTime(restaurantData["lunchStart"]),
                  lunchEnd: _formatTime(restaurantData["lunchEnd"]),
                  dinnerStart: _formatTime(restaurantData["dinnerStart"]),
                  dinnerEnd: _formatTime(restaurantData["dinnerEnd"]),
                  buffetStart: _formatTime(restaurantData["buffetStart"]),
                  buffetEnd: _formatTime(restaurantData["buffetEnd"]),
                  restaurantTypes: _parseRestaurantTypes(
                    restaurantData["restaurantTypes"],
                  ),
                  cuisines: _parseCuisines(restaurantData["cuisines"]),
                  operatingDays: _parseOperatingDays(
                    restaurantData["operatingDays"],
                  ),
                  amenities: _parseList(restaurantData["amenities"]),
                  images: _parseImages(restaurantData["images"]),
                ),
                canEditAndDelete: canEditAndDelete,
              );
            }),
          ],
        );
      },
    );
  }

  void _debugPrintRestaurantData(dynamic restaurantData) {
    final operatingDays = restaurantData["operatingDays"];
    if (operatingDays != null && operatingDays is List) {
      for (var day in operatingDays) {
        if (day is Map<String, dynamic>) {
          print(
            "  - ${day["dayName"]}: ${day["operationalStartTime"]} - ${day["operationalEndTime"]} (Status: ${day["status"]})",
          );
        } else {
          print(
            "  - ${day.dayName}: ${day.operationalStartTime} - ${day.operationalEndTime} (Status: ${day.status})",
          );
        }
      }
    } else {
      print("No operating days data or wrong format: $operatingDays");
    }
  }

  String _extractImageUrl(dynamic imagesData) {
    if (imagesData == null || imagesData is! List || imagesData.isEmpty) {
      return "";
    }
    try {
      final firstImage = imagesData[0];

      if (firstImage is Map<String, dynamic>) {
        final imageUrl = firstImage["imageUrl"]?.toString();
        if (imageUrl != null && imageUrl.isNotEmpty) {
          return imageUrl;
        }
      }
      return "";
    } catch (e) {
      return "";
    }
  }

  List<dynamic>? _parseImages(dynamic imagesData) {
    if (imagesData == null || imagesData is! List) {
      return null;
    }

    try {
      final List<dynamic> imageObjects = [];
      for (var image in imagesData) {
        if (image is Map<String, dynamic>) {
          imageObjects.add(image);
        } else if (image is String && image.isNotEmpty) {
          // Handle case where image is just a URL string
          imageObjects.add({"imageUrl": image});
        }
      }
      return imageObjects.isNotEmpty ? imageObjects : null;
    } catch (e) {
      return null;
    }
  }

  String? _formatTime(String? timeString) {
    if (timeString == null) return null;

    try {
      if (timeString.contains("AM") || timeString.contains("PM")) {
        return timeString;
      }

      final parts = timeString.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute =
        parts[1].length >= 2 ? parts[1].substring(0, 2) : parts[1];

        if (hour == 0) {
          return "";
        } else if (hour < 12) {
          return "$hour:$minute AM";
        } else if (hour == 12) {
          return "12:$minute PM";
        } else {
          return "${hour - 12}:$minute PM";
        }
      }
      return timeString;
    } catch (e) {
      return timeString;
    }
  }

  List<RestaurantType>? _parseRestaurantTypes(dynamic typesData) {
    if (typesData == null) return null;

    if (typesData is List<RestaurantTypes>) {
      return typesData.map((item) {
        return RestaurantType(
          restaurantTypeId: item.restaurantTypeId ?? 0,
          typeName: item.typeName ?? '',
          restaurantTypeMappingId: item.restaurantTypeMappingId ?? 0,
          description: item.description ?? '',
          status: item.status ?? false,
        );
      }).toList();
    }

    if (typesData is List) {
      return typesData.map((item) {
        if (item is Map<String, dynamic>) {
          return RestaurantType(
            restaurantTypeId: item["restaurantTypeId"] ?? 0,
            typeName: item["typeName"] ?? '',
            restaurantTypeMappingId: item["restaurantTypeMappingId"] ?? 0,
            description: item["description"] ?? '',
            status: item["status"] ?? false,
          );
        }
        return RestaurantType(
          restaurantTypeId: 0,
          typeName: '',
          restaurantTypeMappingId: 0,
          description: '',
          status: false,
        );
      }).toList();
    }

    return null;
  }

  List<Cuisine>? _parseCuisines(dynamic cuisinesData) {
    if (cuisinesData == null) return null;

    if (cuisinesData is List<Cuisines>) {
      return cuisinesData.map((item) {
        return Cuisine(
          cuisineId: item.cuisineId ?? 0,
          cuisineName: item.cuisineName ?? '',
          restaurantCuisineMappingId: item.restaurantCuisineMappingId ?? 0,
          description: item.description ?? '',
          status: item.status ?? false,
        );
      }).toList();
    }

    if (cuisinesData is List) {
      return cuisinesData.map((item) {
        if (item is Map<String, dynamic>) {
          return Cuisine(
            cuisineId: item["cuisineId"] ?? 0,
            cuisineName: item["cuisineName"] ?? '',
            restaurantCuisineMappingId: item["restaurantCuisineMappingId"] ?? 0,
            description: item["description"] ?? '',
            status: item["status"] ?? false,
          );
        }
        return Cuisine(
          cuisineId: 0,
          cuisineName: '',
          restaurantCuisineMappingId: 0,
          description: '',
          status: false,
        );
      }).toList();
    }

    return null;
  }

  List<OperatingDay>? _parseOperatingDays(dynamic operatingDaysData) {
    if (operatingDaysData == null) return null;

    if (operatingDaysData is List<OperatingDays>) {
      return operatingDaysData.map((item) {
        return OperatingDay(
          dayName: item.dayName ?? '',
          shortName: item.shortName ?? '',
          status: item.status ?? false,
          restaurantOperatingDayId: item.restaurantOperatingDayId ?? 0,
          dayId: item.dayId ?? 0,
          operationalStartTime: _formatTime(item.operationalStartTime),
          operationalEndTime: _formatTime(item.operationalEndTime),
        );
      }).toList();
    }

    if (operatingDaysData is List) {
      return operatingDaysData.map((item) {
        if (item is Map<String, dynamic>) {
          return OperatingDay(
            dayName: item["dayName"] ?? '',
            shortName: item["shortName"] ?? '',
            status: item["status"] ?? false,
            restaurantOperatingDayId: item["restaurantOperatingDayId"] ?? 0,
            dayId: item["dayId"] ?? 0,
            operationalStartTime: _formatTime(item["operationalStartTime"]),
            operationalEndTime: _formatTime(item["operationalEndTime"]),
          );
        }
        return OperatingDay(
          dayName: '',
          shortName: '',
          status: false,
          restaurantOperatingDayId: 0,
          dayId: 0,
          operationalStartTime: null,
          operationalEndTime: null,
        );
      }).toList();
    }

    return null;
  }

  List<String>? _parseList(dynamic listData) {
    if (listData == null) return null;
    if (listData is List<String>) return listData;
    if (listData is List) {
      return listData.map((item) => item.toString()).toList();
    }
    return [];
  }

  Widget _buildLoadMoreIndicator() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF75985E)),
        ),
      ),
    );
  }

  DateTime _parseDateString(String dateString) {
    try {
      final formatController = DateFormat('d MMM yyyy');
      try {
        return formatController.parse(dateString);
      } catch (e) {
        final formatLong = DateFormat('MMMM d, yyyy');
        try {
          return formatLong.parse(dateString);
        } catch (e) {
          final formatSlash = DateFormat('MM/dd/yyyy');
          try {
            return formatSlash.parse(dateString);
          } catch (e) {
            final formatIso = DateFormat('yyyy-MM-dd');
            return formatIso.parse(dateString);
          }
        }
      }
    } catch (e) {
      return DateTime(1900);
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.restaurant,
              size: isTablet ? 45.w : 64.w, color: Colors.grey[400]),
          SizedBox(height: 16.h),
          Text(
            'No restaurants found',
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 16.sp,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Try adjusting your filters or search terms',
            style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}
