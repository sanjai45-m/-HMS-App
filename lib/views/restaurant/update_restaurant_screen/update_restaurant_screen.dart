import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:hms_backoffice/models/restaurant_model/update_restaurant_model.dart';
import 'package:hms_backoffice/providers/branch/selected_branch_provider.dart';
import 'package:hms_backoffice/providers/restaurant_api/update_restaurant_provider.dart';
import 'package:hms_backoffice/views/restaurant/cuisineapiservice.dart';
import 'package:hms_backoffice/views/restaurant/restaurant_detail_screen/restaurant_detail_screen.dart';
import 'package:hms_backoffice/views/restaurant/restaurant_management_screen/restaurant_management_screen.dart';
import 'package:hms_backoffice/views/restaurant/restaurant_operational_tab.dart';
import 'package:hms_backoffice/views/restaurant/restaurant_type_api_service.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:hms_backoffice/widgets/new_label_fields.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

class UpdateRestaurantScreen extends StatefulWidget {
  final int restaurantid;
  final String name;
  final List<String> restaurantTypes;
  final String? mobilenumber;
  final String? email;
  final bool? hasRoomService;
  final bool status;
  final List<dynamic> images;
  final List<String> cuisines;
  final String description;
  final Map<String, Map<String, String>> operationalTimings;
  final List<Map<String, String>> mealTimings;

  final List<dynamic> operatingDays;
  final String? breakfastStart;
  final String? breakfastEnd;
  final String? lunchStart;
  final String? lunchEnd;
  final String? dinnerStart;
  final String? dinnerEnd;
  final List<String> amenities;
  final String createdon;
  final String updatedon;
  final String displayname;
  final bool canEditAndDelete;

  const UpdateRestaurantScreen({
    super.key,
    required this.name,
    required this.restaurantTypes,
    required this.cuisines,
    required this.description,
    required this.operationalTimings,
    required this.mealTimings,
    required this.operatingDays,
    this.mobilenumber,
    this.email,
    this.hasRoomService,
    required this.images,
    required this.restaurantid,
    this.breakfastStart,
    this.breakfastEnd,
    this.lunchStart,
    this.lunchEnd,
    this.dinnerStart,
    this.dinnerEnd,
    required this.status,
    required this.amenities,
    required this.createdon,
    required this.updatedon,
    required this.displayname,
    required this.canEditAndDelete,
  });
  @override
  State<UpdateRestaurantScreen> createState() => _UpdateRestaurantScreenState();
}

class _UpdateRestaurantScreenState extends State<UpdateRestaurantScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ImagePicker _picker = ImagePicker();

  late List<String> restaurantTypes;
  late List<String> cuisines;
  late Map<String, Map<String, String>> operationalTimings;
  late List<Map<String, String>> mealTimings;

  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController descCtrl = TextEditingController();

  bool roomService = true;
  bool roomStatus = true;
  List<XFile> selectedImages = [];
  List<String> existingImageUrls = [];
  List<int> deleteImageIds = [];
  List<String> availableTypes = [];
  List<dynamic> restaurantImages = [];

  List<String> availableCuisines = [];
  Future<void> getRestaurantandgetcusinename() async {
    try {
      final restaurantList =
          await RestaurantTypeApiService.getRestauranttypeNamelist();
      final cuisinelist = await CuisineApiService.getCuisineNameList();

      setState(() {
        availableTypes = restaurantList
            .map((restuarant) => restuarant['typeName'] as String)
            .toList();
        availableCuisines = cuisinelist
            .map((restuarant) => restuarant['cuisineName'] as String)
            .toList();
      });
    } catch (e) {
      print('Error: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    getRestaurantandgetcusinename();

    // Debug logging
    print('=== UpdateRestaurantScreen initState ===');
    print('Mobile: ${widget.mobilenumber}');
    print('Email: ${widget.email}');
    print('Meal Timings: ${widget.mealTimings}');
    print('Breakfast: ${widget.breakfastStart} - ${widget.breakfastEnd}');
    print('Lunch: ${widget.lunchStart} - ${widget.lunchEnd}');
    print('Dinner: ${widget.dinnerStart} - ${widget.dinnerEnd}');
    print('Images: ${widget.images}');
    print('==============================');

    // Initialize controllers with widget data
    nameCtrl.text = widget.name;
    phoneCtrl.text = widget.mobilenumber ?? '';
    emailCtrl.text = widget.email ?? '';
    descCtrl.text = widget.description;
    roomService = widget.hasRoomService ?? true;
    roomStatus = widget.status;

    restaurantTypes = List.from(widget.restaurantTypes);
    cuisines = List.from(widget.cuisines);

    // Initialize images
    restaurantImages = List.from(widget.images);
    existingImageUrls.clear();
    deleteImageIds.clear();
    selectedImages.clear();

    // Parse images from widget.images
    _parseImages();

    // Initialize operational hours
    _parseOperationalHoursFromApi();

    // Initialize meal timings
    _parseMealTimingsFromApi();

    _tabController = TabController(length: 2, vsync: this);
  }

  void _parseImages() {
    existingImageUrls.clear();

    if (widget.images.isNotEmpty) {
      for (var image in widget.images) {
        if (image is Map<String, dynamic>) {
          final imageUrl =
              image['imageUrl']?.toString() ??
              image['url']?.toString() ??
              image['image']?.toString();

          if (imageUrl != null && imageUrl.isNotEmpty) {
            existingImageUrls.add(imageUrl.trim());
          }

          // Extract image ID for deletion tracking
          int? imageId;
          if (image['imageId'] != null) {
            final idValue = image['imageId'];
            imageId = idValue is int
                ? idValue
                : int.tryParse(idValue.toString());
          } else if (image['id'] != null) {
            final idValue = image['id'];
            imageId = idValue is int
                ? idValue
                : int.tryParse(idValue.toString());
          }

          if (imageId != null && imageId > 0) {
            // Track existing image IDs
          }
        } else if (image is String && image.isNotEmpty) {
          existingImageUrls.add(image.trim());
        }
      }
    }

    print('Parsed ${existingImageUrls.length} existing images');
  }

  void _parseOperationalHoursFromApi() {
    final Map<String, Map<String, String>> operationalMap = {};

    for (final day in widget.operatingDays) {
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

      if (dayName != null && dayName.isNotEmpty) {
        operationalMap[dayName] = {
          'start': _formatTimeFrom24Hour(startTime ?? '08:00:00'),
          'end': _formatTimeFrom24Hour(endTime ?? '23:00:00'),
        };
      }
    }

    operationalTimings = operationalMap;

    OperationalHoursData.instance.setData(operationalTimings);
  }

  void _parseMealTimingsFromApi() {
    print('=== Parsing Meal Timings ===');
    print('Breakfast: ${widget.breakfastStart} - ${widget.breakfastEnd}');
    print('Lunch: ${widget.lunchStart} - ${widget.lunchEnd}');
    print('Dinner: ${widget.dinnerStart} - ${widget.dinnerEnd}');
    print('Widget mealTimings: ${widget.mealTimings}');

    final Map<String, Map<String, String>> mealMap = {};

    if (widget.mealTimings.isNotEmpty) {
      for (var meal in widget.mealTimings) {
        final title = meal['title'] ?? '';
        final start = meal['start'] ?? '';
        final end = meal['end'] ?? '';

        if (title.isNotEmpty && start.isNotEmpty) {
          mealMap[title] = {
            'start': _formatTimeFrom24Hour(start),
            'end': _formatTimeFrom24Hour(end),
          };
        }
      }
    } else {
      if (widget.breakfastStart != null &&
          widget.breakfastStart!.isNotEmpty &&
          widget.breakfastStart != "00:00:00") {
        final startTime = _formatTimeFrom24Hour(widget.breakfastStart!);
        final endTime = _formatTimeFrom24Hour(widget.breakfastEnd ?? '');

        if (startTime.isNotEmpty) {
          mealMap['Breakfast'] = {'start': startTime, 'end': endTime};
        }
      }

      if (widget.lunchStart != null &&
          widget.lunchStart!.isNotEmpty &&
          widget.lunchStart != "00:00:00") {
        final startTime = _formatTimeFrom24Hour(widget.lunchStart!);
        final endTime = _formatTimeFrom24Hour(widget.lunchEnd ?? '');

        if (startTime.isNotEmpty) {
          mealMap['Lunch'] = {'start': startTime, 'end': endTime};
        }
      }

      if (widget.dinnerStart != null &&
          widget.dinnerStart!.isNotEmpty &&
          widget.dinnerStart != "00:00:00") {
        final startTime = _formatTimeFrom24Hour(widget.dinnerStart!);
        final endTime = _formatTimeFrom24Hour(widget.dinnerEnd ?? '');

        if (startTime.isNotEmpty) {
          mealMap['Dinner'] = {'start': startTime, 'end': endTime};
        }
      }
    }

    print('Final Meal Map: $mealMap');

    MealTimingsData.instance.setData(mealMap);

    // Also update local mealTimings
    mealTimings = mealMap.entries
        .map(
          (e) => {
            "title": e.key,
            "start": e.value["start"] ?? "",
            "end": e.value["end"] ?? "",
          },
        )
        .toList();

    print('Updated mealTimings: $mealTimings');

    if (mounted) {
      setState(() {});
    }
  }

  String _formatTimeFrom24Hour(String time24Hour) {
    if (time24Hour.isEmpty) return "";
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
      return "";
    }
  }

  String _buildImageUrl(String imagePath) {
    if (imagePath.isEmpty) return "";

    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return imagePath;
    }

    return '${BaseUrl.imageUrl}$imagePath'.trim();
  }

  @override
  void dispose() {
    _tabController.dispose();
    nameCtrl.dispose();
    phoneCtrl.dispose();
    emailCtrl.dispose();
    descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    FocusScopeNode currentFocus = FocusScope.of(context);
    if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
      currentFocus.focusedChild?.unfocus();
    }
    final List<XFile>? images = await _picker.pickMultiImage(
      imageQuality: 85,
      maxWidth: 1920,
      maxHeight: 1080,
    );

    if (images != null && images.isNotEmpty) {
      setState(() {
        existingImageUrls.clear();
        restaurantImages.clear();

        selectedImages.clear();
        selectedImages.addAll(images);

        for (var image in widget.images) {
          if (image is Map<String, dynamic>) {
            int? imageId;
            if (image['restaurantImageId'] != null) {
              final idValue = image['restaurantImageId'];
              imageId = idValue is int
                  ? idValue
                  : int.tryParse(idValue.toString());
            }

            if (imageId != null &&
                imageId > 0 &&
                !deleteImageIds.contains(imageId)) {
              deleteImageIds.add(imageId);
            }
          }
        }
      });
    }
  }

  void _removeImage(int index, bool isExistingImage) {
    setState(() {
      if (isExistingImage) {
        if (index < restaurantImages.length) {
          final image = restaurantImages[index];

          int? imageId;
          if (image is Map<String, dynamic>) {
            if (image['imageId'] != null) {
              final idValue = image['imageId'];
              imageId = idValue is int
                  ? idValue
                  : int.tryParse(idValue.toString());
            } else if (image['id'] != null) {
              final idValue = image['id'];
              imageId = idValue is int
                  ? idValue
                  : int.tryParse(idValue.toString());
            }
          }

          if (imageId != null && !deleteImageIds.contains(imageId)) {
            deleteImageIds.add(imageId);
          }

          restaurantImages.removeAt(index);
          if (index < existingImageUrls.length) {
            existingImageUrls.removeAt(index);
          }
        }
      } else {
        selectedImages.removeAt(index);
      }
    });
  }

  Future<int> _getBranchId() async {
    final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
      context,
      listen: false,
    );
    return int.parse(selectedBranchProvider.selectedBranchId!);
  }

  Future<void> _updateRestaurant() async {
    try {
      final operationalHours = OperationalHoursData.instance.getData();
      final mealTimings = MealTimingsData.instance.getData();

      List<File> imageFiles = [];
      List<String> imageUrlsToSend = [];

      for (var xfile in selectedImages) {
        imageFiles.add(File(xfile.path));
      }

      if (selectedImages.isNotEmpty) {
      } else {
        imageUrlsToSend.addAll(existingImageUrls);
      }

      // Convert to JSON strings
      final operatingDaysJson = _convertOperationalHoursToJson(
        operationalHours,
      );

      final mealTimes = _extractMealTimings(mealTimings);
      // Get IDs
      final restaurantTypeIds = await _getRestaurantTypeIds(restaurantTypes);
      final cuisineIds = await _getCuisineIds(cuisines);
      final branchId = await _getBranchId();

      final restaurantdetails = UpdateRestaurantModel(
        buffetStart: mealTimes['buffetStart'] ?? "",
        operatingDaysJson: operatingDaysJson,
        hasRoomService: roomService,
        restaurantTypeIds: restaurantTypeIds,
        closingTime: _getClosingTime(operationalHours),
        openingTime: _getOpeningTime(operationalHours),
        restaurantName: nameCtrl.text.trim(),
        breakfastStart: mealTimes['breakfastStart'] ?? "",
        breakfastEnd: mealTimes['breakfastEnd'] ?? "",
        lunchStart: mealTimes['lunchStart'] ?? "",
        lunchEnd: mealTimes['lunchEnd'] ?? "",
        dinnerStart: mealTimes['dinnerStart'] ?? "",
        dinnerEnd: mealTimes['dinnerEnd'] ?? "",
        mobileNumber: phoneCtrl.text.trim(),
        status: roomStatus,
        cuisineIds: cuisineIds,
        buffetEnd: mealTimes['buffetEnd'] ?? "",
        hasBuffet: mealTimes.containsKey('buffetStart'),
        email: emailCtrl.text.trim(),
        description: descCtrl.text.trim(),
        branchId: branchId,
        deleteImageIds: deleteImageIds,
      );

      final createModelProvider = Provider.of<UpdateRestaurantProvider>(
        context,
        listen: false,
      );

      final success = await createModelProvider.UpdateRestaurant(
        restaurantdetails,
        widget.restaurantid,
        imageFiles,
      );

      if (success) {
        ToastService.showSuccess(context, "Restaurant Updated Successfully");

        OperationalHoursData.instance.clear();
        MealTimingsData.instance.clear();

        if (mounted) {
          pushFast(context, RestaurantManagementScreen(), ms: 100);
        }
      } else {
        final errorMsg =
            createModelProvider.errorMessage ?? "Failed to update restaurant";
        ToastService.showError(context, errorMsg);
      }
    } catch (e) {
      ToastService.showError(context, "Error updating restaurant: $e");
      print("Stack trace: ${e.toString()}");
    }
  }

  String _convertOperationalHoursToJson(
    Map<String, Map<String, String>> operationalData,
  ) {
    try {
      final List<Map<String, dynamic>> daysList = [];

      final List<Map<String, dynamic>> dayDefinitions = [
        {'name': 'Sunday', 'id': 1},
        {'name': 'Monday', 'id': 2},
        {'name': 'Tuesday', 'id': 3},
        {'name': 'Wednesday', 'id': 4},
        {'name': 'Thursday', 'id': 5},
        {'name': 'Friday', 'id': 6},
        {'name': 'Saturday', 'id': 7},
      ];

      String convertTo24HourWithSeconds(String time12Hour) {
        if (time12Hour.isEmpty) return ""; // Return empty instead of default

        try {
          final format = DateFormat("hh:mm a");
          final dateTime = format.parse(time12Hour);
          return DateFormat("HH:mm:ss").format(dateTime);
        } catch (e) {
          if (time12Hour.length == 5 && time12Hour.contains(":")) {
            return "$time12Hour:00";
          }
          if (time12Hour.length == 8 && time12Hour.contains(":")) {
            return time12Hour;
          }
          return ""; // Return empty instead of default
        }
      }

      for (final dayDef in dayDefinitions) {
        final dayName = dayDef['name'] as String;
        final dayId = dayDef['id'] as int;

        final timing = operationalData[dayName];
        if (timing != null) {
          final startTime = timing['start'] ?? '';
          final endTime = timing['end'] ?? '';

          // Only add if both times are not empty
          if (startTime.isNotEmpty && endTime.isNotEmpty) {
            final convertedStart = convertTo24HourWithSeconds(startTime);
            final convertedEnd = convertTo24HourWithSeconds(endTime);

            if (convertedStart.isNotEmpty && convertedEnd.isNotEmpty) {
              daysList.add({
                'dayId': dayId,
                'operationalStartTime': convertedStart,
                'operationalEndTime': convertedEnd,
              });
            }
          }
        }
      }

      return jsonEncode(daysList);
    } catch (e) {
      print("Error converting operational hours to JSON: $e");
      return "[]";
    }
  }

  // update_restaurant_screen.dart

  Map<String, String> _extractMealTimings(
    Map<String, Map<String, String>> mealTimingsData,
  ) {
    final Map<String, String> timings = {};

    String convertTo24Hour(String time12Hour) {
      if (time12Hour.isEmpty) return "";

      try {
        final format = DateFormat("hh:mm a");
        final dateTime = format.parse(time12Hour);
        return DateFormat("HH:mm").format(dateTime);
      } catch (e) {
        if (time12Hour.contains(":") &&
            !time12Hour.contains("AM") &&
            !time12Hour.contains("PM")) {
          return time12Hour;
        }
        return "";
      }
    }

    if (mealTimingsData.containsKey('Breakfast')) {
      final breakfast = mealTimingsData['Breakfast']!;
      final start = convertTo24Hour(breakfast['start'] ?? '');
      final end = convertTo24Hour(breakfast['end'] ?? '');

      if (start.isNotEmpty) timings['breakfastStart'] = start;
      if (end.isNotEmpty) timings['breakfastEnd'] = end;
    }

    if (mealTimingsData.containsKey('Lunch')) {
      final lunch = mealTimingsData['Lunch']!;
      final start = convertTo24Hour(lunch['start'] ?? '');
      final end = convertTo24Hour(lunch['end'] ?? '');

      if (start.isNotEmpty) timings['lunchStart'] = start;
      if (end.isNotEmpty) timings['lunchEnd'] = end;
    }

    if (mealTimingsData.containsKey('Dinner')) {
      final dinner = mealTimingsData['Dinner']!;
      final start = convertTo24Hour(dinner['start'] ?? '');
      final end = convertTo24Hour(dinner['end'] ?? '');

      if (start.isNotEmpty) timings['dinnerStart'] = start;
      if (end.isNotEmpty) timings['dinnerEnd'] = end;
    }

    // The previous block mapping Lunch to Buffet is now removed.

    return timings;
  }

  Future<List<int>> _getRestaurantTypeIds(List<String> typeNames) async {
    try {
      final restaurantTypes =
          await RestaurantTypeApiService.getRestauranttypeNamelist();
      final List<int> ids = [];

      for (final name in typeNames) {
        final type = restaurantTypes.firstWhere(
          (type) =>
              (type['typeName'] as String).toLowerCase() == name.toLowerCase(),
          orElse: () => {},
        );

        if (type.isNotEmpty && type['restaurantTypeId'] != null) {
          final id = type['restaurantTypeId'] is int
              ? type['restaurantTypeId'] as int
              : int.tryParse(type['restaurantTypeId'].toString());
          if (id != null && id > 0) {
            ids.add(id);
            print("Found ID $id for type: $name");
          }
        } else {
          print("NOT FOUND: $name");
        }
      }

      if (ids.isEmpty) {
        ToastService.showError(
          context,
          "No valid restaurant types found. Please check your selections.",
        );
        throw Exception("No valid restaurant type IDs found");
      }

      return ids;
    } catch (e) {
      print("Error getting restaurant type IDs: $e");
      throw Exception("Failed to get restaurant type IDs: $e");
    }
  }

  Future<List<int>> _getCuisineIds(List<String> cuisineNames) async {
    try {
      final cuisines = await CuisineApiService.getCuisineNameList();
      final List<int> ids = [];

      for (final name in cuisineNames) {
        final cuisine = cuisines.firstWhere(
          (c) =>
              (c['cuisineName'] as String).toLowerCase() == name.toLowerCase(),
          orElse: () => {},
        );

        if (cuisine.isNotEmpty && cuisine['cuisineId'] != null) {
          final id = cuisine['cuisineId'] is int
              ? cuisine['cuisineId'] as int
              : int.tryParse(cuisine['cuisineId'].toString());
          if (id != null && id > 0) {
            ids.add(id);
            print("Found ID $id for cuisine: $name");
          }
        } else {
          print("NOT FOUND: $name");
        }
      }

      if (ids.isEmpty) {
        ToastService.showError(
          context,
          "No valid cuisines found. Please check your selections.",
        );
        throw Exception("No valid cuisine IDs found");
      }

      return ids;
    } catch (e) {
      print("Error getting cuisine IDs: $e");
      throw Exception("Failed to get cuisine IDs: $e");
    }
  }

  String _getOpeningTime(Map<String, Map<String, String>> operationalData) {
    String earliestTime = "23:59";

    for (final day in operationalData.values) {
      final startTime = day['start'] ?? '';
      if (startTime.isNotEmpty) {
        try {
          final format = DateFormat("hh:mm a");
          final dateTime = format.parse(startTime);
          final time24 = DateFormat("HH:mm").format(dateTime);

          if (time24.compareTo(earliestTime) < 0) {
            earliestTime = time24;
          }
        } catch (e) {
          if (startTime.compareTo(earliestTime) < 0) {
            earliestTime = startTime;
          }
        }
      }
    }

    return earliestTime != "23:59" ? earliestTime : "06:00";
  }

  String _getClosingTime(Map<String, Map<String, String>> operationalData) {
    String latestTime = "00:00";

    for (final day in operationalData.values) {
      final endTime = day['end'] ?? '';
      if (endTime.isNotEmpty) {
        try {
          final format = DateFormat("hh:mm a");
          final dateTime = format.parse(endTime);
          final time24 = DateFormat("HH:mm").format(dateTime);

          if (time24.compareTo(latestTime) > 0) {
            latestTime = time24;
          }
        } catch (e) {
          if (endTime.compareTo(latestTime) > 0) {
            latestTime = endTime;
          }
        }
      }
    }

    return latestTime != "00:00" ? latestTime : "22:00";
  }

  String _parseErrorMessage(String responseBody) {
    try {
      final json = jsonDecode(responseBody);
      return json['message'] ?? json['title'] ?? 'Unknown error';
    } catch (e) {
      return responseBody.isNotEmpty ? responseBody : 'Unknown error occurred';
    }
  }

  @override
  Widget build(BuildContext context) {
    print('deleteImageIds is $deleteImageIds');
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => RestaurantDetailScreen(
                name: widget.name,
                displayName: widget.displayname,
                restaurantTypes: widget.restaurantTypes,
                cuisines: widget.cuisines,
                description: widget.description,
                status: widget.status,
                createdOn: widget.createdon,
                updatedOn: widget.updatedon,
                operationalTimings: widget.operationalTimings,
                mealTimings: widget.mealTimings,
                images: widget.images,
                amenities: widget.amenities,
                restaurantid: widget.restaurantid,
                operatingDays: widget.operatingDays,
                canEditAndDelete: widget.canEditAndDelete,
                mobileNumber: widget.mobilenumber,
                email: widget.email,
                hasRoomService: widget.hasRoomService,
                breakfastStart: widget.breakfastStart,
                breakfastEnd: widget.breakfastEnd,
                lunchStart: widget.lunchStart,
                lunchEnd: widget.lunchEnd,
                dinnerStart: widget.dinnerStart,
                dinnerEnd: widget.dinnerEnd,
              ),
            ),
          );
        }
      },
      child: ResponsiveBuilder(
        builder: (context, sizingInfo) {
          final bool isTablet =
              sizingInfo.deviceScreenType == DeviceScreenType.tablet;

          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              FocusScope.of(context).unfocus();
            },
            child: Scaffold(
              backgroundColor: const Color(0xFFF4F5F4),
              appBar: _buildAppBar(isTablet),
              body: Column(
                children: [
                  _buildDescriptionBox(isTablet),
                  _buildTabBar(isTablet),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildBasicTab(isTablet),
                        const RestaurantOperationalTab(),
                      ],
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: _buildUpdateButton(isTablet),
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isTablet) {
    return GradientAppBar(
      title: "Update Restaurant",
      onBack: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => RestaurantDetailScreen(
              name: widget.name,
              displayName: widget.displayname,
              restaurantTypes: widget.restaurantTypes,
              cuisines: widget.cuisines,
              description: widget.description,
              status: widget.status,
              createdOn: widget.createdon,
              updatedOn: widget.updatedon,
              operationalTimings: widget.operationalTimings,
              mealTimings: widget.mealTimings,
              images: widget.images,
              amenities: widget.amenities,
              restaurantid: widget.restaurantid,
              operatingDays: widget.operatingDays,
              canEditAndDelete: widget.canEditAndDelete,
              mobileNumber: widget.mobilenumber,
              email: widget.email,
              hasRoomService: widget.hasRoomService,
              breakfastStart: widget.breakfastStart,
              breakfastEnd: widget.breakfastEnd,
              lunchStart: widget.lunchStart,
              lunchEnd: widget.lunchEnd,
              dinnerStart: widget.dinnerStart,
              dinnerEnd: widget.dinnerEnd,
            ),
          ),
        );
      },
    );
  }

  Widget _buildDescriptionBox(bool isTablet) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
      child: Text(
        "Update a new menu item and customize its price, type, and serving details.",
        style: TextStyle(
          fontSize: isTablet ? 8.sp : 12.sp,
          height: 1.4,
          color: const Color(0xFF303030),
        ),
      ),
    );
  }

  Widget _buildTabBar(bool isTablet) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF4F5F4),
      padding: EdgeInsets.only(left: 16.w, top: 14.h, bottom: 10.h),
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
            isScrollable: false,
            labelPadding: EdgeInsets.zero,
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorPadding: EdgeInsets.zero,
            indicatorColor: Colors.transparent,
            dividerColor: Colors.transparent,
            overlayColor: WidgetStateProperty.all(Colors.transparent),
            labelColor: Colors.white,
            unselectedLabelColor: const Color(0xFF000000),
            labelStyle: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w600,
            ),
            indicator: BoxDecoration(
              color: const Color(0xFF75985E),
              borderRadius: BorderRadius.circular(5.r),
            ),
            tabs: const [
              Tab(
                child: Center(
                  child: Text(
                    "Basic Information",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              Tab(
                child: Center(
                  child: Text(
                    "Operational Timings",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBasicTab(bool isTablet) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTypeCuisineCard(
            title: "Restaurant Type",
            list: restaurantTypes,
            onAdd: () => _showMultiSelector(
              "Restaurant Type",
              availableTypes,
              restaurantTypes,
              isTablet,
            ),
            isTablet: isTablet,
          ),
          SizedBox(height: 14.h),

          _buildMainDetailsCard(isTablet),

          SizedBox(height: 14.h),

          _buildTypeCuisineCard(
            title: "Cuisine",
            list: cuisines,
            onAdd: () => _showMultiSelector(
              "Cuisine",
              availableCuisines,
              cuisines,
              isTablet,
            ),
            isTablet: isTablet,
          ),

          SizedBox(height: 90.h),
        ],
      ),
    );
  }

  BoxDecoration _whiteCard() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12.r),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  Widget _buildTypeCuisineCard({
    required String title,
    required List<String> list,
    required VoidCallback onAdd,
    required bool isTablet,
  }) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: _whiteCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _titleRow(title, onAdd, isTablet),
          SizedBox(height: 10.h),
          if (list.isNotEmpty)
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: list
                  .map(
                    (e) => _buildChip(
                      text: e,
                      onRemove: () {
                        setState(() => list.remove(e));
                      },
                    ),
                  )
                  .toList(),
            )
          else
            Text(
              "No $title added",
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: const Color(0xFF8A8A8A),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChip({required String text, required VoidCallback onRemove}) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 6.w : 10.w,
        vertical: isTablet ? 4.h : 6.h,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F4F9),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: TextStyle(fontSize: isTablet ? 7.sp : 12.sp)),
          SizedBox(width: isTablet ? 4.w : 6.w),
          GestureDetector(
            onTap: onRemove,
            child: Icon(Icons.close, size: isTablet ? 10.sp : 14.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildMainDetailsCard(bool isTablet) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: _whiteCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildLabelFieldWithIcon(
            label: "Restaurant Name",
            hint: "--Enter Name--",
            controller: nameCtrl,
            iconPath: "assets/images/name.png",
            isRequired: true, // no *
          ),
          SizedBox(height: 16.h),

          buildLabelFieldWithIcon(
            label: "Contact Number",
            hint: "--Enter--",
            controller: phoneCtrl,
            iconPath: "assets/images/phone.png",
            keyboardType: TextInputType.phone,
            isRequired: true,
          ),
          SizedBox(height: 16.h),

          buildLabelFieldWithIcon(
            label: "Email ID",
            hint: "--Enter--",
            controller: emailCtrl,
            iconPath: "assets/images/email.png",
            keyboardType: TextInputType.emailAddress,
            isRequired: false,
          ),
          SizedBox(height: 16.h),

          Row(
            children: [
              Image.asset(
                "assets/images/roomservice.png",
                width: isTablet ? 12.w : 22.w,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  "Room Service Available",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ),
              Transform.scale(
                scale: 0.9,
                child: Switch(
                  value: roomService,
                  activeColor: Colors.white,
                  activeTrackColor: const Color.fromARGB(255, 14, 105, 240),
                  inactiveThumbColor: const Color.fromARGB(255, 173, 163, 163),
                  inactiveTrackColor: const Color(0xFFE0E0E0),
                  trackOutlineColor: WidgetStateProperty.all(
                    Colors.transparent,
                  ),
                  splashRadius: 0,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: (v) => setState(() => roomService = v),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Image.asset(
                "assets/images/status.png",
                width: isTablet ? 14.w : 22.w,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  "Status",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ),
              Transform.scale(
                scale: 0.9,
                child: Switch(
                  value: roomStatus,
                  activeColor: Colors.white,
                  activeTrackColor: const Color.fromARGB(255, 14, 105, 240),
                  inactiveThumbColor: const Color.fromARGB(255, 173, 163, 163),
                  inactiveTrackColor: const Color(0xFFE0E0E0),
                  trackOutlineColor: WidgetStateProperty.all(
                    Colors.transparent,
                  ),
                  splashRadius: 0,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: (v) => setState(() => roomStatus = v),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          buildCommonDescriptionField(
            controller: descCtrl,
            label: "Description",
            hint: "Eg: High-speed WiFi available.",
            isRequired: false,
          ),
          SizedBox(height: 16.h),

          Text(
            "Upload Image",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 13.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF303030),
            ),
          ),
          SizedBox(height: 6.h),

          GestureDetector(
            onTap: _pickImage,
            child: Container(
              height: isTablet ? 30.h : 40.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6.r),
                border: Border.all(color: const Color(0xFFE8E8E8)),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    "assets/images/addattachment.png",
                    width: isTablet ? 10.w : 18.w,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    "Add More Images",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      color: const Color(0xFF75985E),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (existingImageUrls.isNotEmpty) ...[
            SizedBox(height: 10.h),
            Text(
              "Existing Images:",
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 8.h),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8.w,
                mainAxisSpacing: 8.h,
                childAspectRatio: 1.0,
              ),
              itemCount: existingImageUrls.length,
              itemBuilder: (context, index) {
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: Image.network(
                        _buildImageUrl(existingImageUrls[index]),
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Center(
                              child: CircularProgressIndicator(
                                value:
                                    loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                    : null,
                              ),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: isTablet ? 8.sp : 24.sp,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  "Failed to load",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 10.sp,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      top: 4.h,
                      right: 4.w,
                      child: GestureDetector(
                        onTap: () => _removeImage(index, true),
                        child: Container(
                          padding: EdgeInsets.all(4.w),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            color: Colors.white,
                            size: isTablet ? 8.sp : 14.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
          if (selectedImages.isNotEmpty) ...[
            SizedBox(height: 10.h),
            Text(
              "New Images to Add:",
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight: FontWeight.w500,
                color: Colors.green[700],
              ),
            ),
            SizedBox(height: 8.h),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8.w,
                mainAxisSpacing: 8.h,
                childAspectRatio: 1.0,
              ),
              itemCount: selectedImages.length,
              itemBuilder: (context, index) {
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: Image.file(
                        File(selectedImages[index].path),
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 4.h,
                      right: 4.w,
                      child: GestureDetector(
                        onTap: () => _removeImage(index, false),
                        child: Container(
                          padding: EdgeInsets.all(4.w),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close,
                            color: Colors.white,
                            size: isTablet ? 8.sp : 14.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _titleRow(String title, VoidCallback onAdd, bool isTablet) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF303030),
              ),
            ),
            SizedBox(width: 3.w),
            Text(
              '*',
              style: AppTextStyles.baseTextStyle().copyWith(
                color: const Color(0xffEF4444),
                fontSize: isTablet ? 8.sp : 13.sp,
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: onAdd,
          child: Image.asset(
            "assets/images/addred.png",
            width: isTablet ? 10.w : 18.w,
            height: isTablet ? 10.w : 18.w,
          ),
        ),
      ],
    );
  }

  void _showMultiSelector(
    String title,
    List<String> options,
    List<String> selected,
    bool isTablet,
  ) {
    final TextEditingController searchCtrl = TextEditingController();
    List<String> temp = List.from(selected);
    FocusScopeNode currentFocus = FocusScope.of(context);
    if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
      currentFocus.focusedChild?.unfocus();
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setUI) {
            final filtered = options
                .where(
                  (i) =>
                      i.toLowerCase().contains(searchCtrl.text.toLowerCase()),
                )
                .toList();

            return AnimatedPadding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              child: Container(
                height: MediaQuery.of(context).size.height * 0.6,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20.r),
                  ),
                ),
                child: Column(
                  children: [
                    SizedBox(height: 10.h),
                    Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Select $title",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 15.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(color: const Color(0xFFE8E8E8)),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.search,
                              color: Colors.grey,
                              size: isTablet ? 10.sp : 22.sp,
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: TextField(
                                controller: searchCtrl,
                                onChanged: (_) => setUI(() {}),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  hintText: "Search…",
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Expanded(
                      child: filtered.isEmpty
                          ? Center(
                              child: Text(
                                searchCtrl.text.isEmpty
                                    ? "No $title available"
                                    : "No '$title' found for '${searchCtrl.text}'",
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 14.sp,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            )
                          : ListView.builder(
                              itemCount: filtered.length,
                              itemBuilder: (context, i) {
                                final item = filtered[i];
                                final isSelected = temp.contains(item);
                                return CheckboxListTile(
                                  value: isSelected,
                                  activeColor: const Color(0xFF75985E),
                                  title: Text(
                                    item,
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 14.sp,
                                    ),
                                  ),
                                  onChanged: (v) {
                                    setUI(() {
                                      if (v == true) {
                                        temp.add(item);
                                      } else {
                                        temp.remove(item);
                                      }
                                    });
                                  },
                                );
                              },
                            ),
                    ),
                    SafeArea(
                      top: false, // Add this
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: GestureDetector(
                          onTap: () {
                            selected
                              ..clear()
                              ..addAll(temp);
                            Navigator.pop(context);
                            setState(() {});
                          },
                          child: Container(
                            height: isTablet ? 30.h : 46.h,
                            decoration: BoxDecoration(
                              color: const Color(0xFF75985E),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              "Confirm",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isTablet ? 8.sp : 12.sp,
                              ),
                            ),
                          ),
                        ),
                      ),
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

  Widget _buildUpdateButton(bool isTablet) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
          child: GestureDetector(
            onTap: _updateRestaurant,
            child: Container(
              height: isTablet ? 30.h : 42.h,
              decoration: BoxDecoration(
                color: const Color(0xFF75985E),
                borderRadius: BorderRadius.circular(6.r),
              ),
              alignment: Alignment.center,
              child: Text(
                "Update Restaurant",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
