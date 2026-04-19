import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/models/restaurant_model/create_restaurant_model.dart';
import 'package:hms_backoffice/providers/branch/selected_branch_provider.dart';
import 'package:hms_backoffice/providers/restaurant_api/create_restaurant_provider.dart';
import 'package:hms_backoffice/views/restaurant/cuisineapiservice.dart';
import 'package:hms_backoffice/views/restaurant/restaurant_management_screen/restaurant_management_screen.dart';
import 'package:hms_backoffice/views/restaurant/restaurant_operational_tab.dart';
import 'package:hms_backoffice/views/restaurant/restaurant_type_api_service.dart';
import 'package:hms_backoffice/widgets/new_label_fields.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../../core/utils/helpers.dart';
import '../../../widgets/custom/gradient_app_bar.dart';

class NewRestaurantScreen extends StatefulWidget {
  const NewRestaurantScreen({super.key});

  @override
  State<NewRestaurantScreen> createState() => _NewRestaurantScreenState();
}

class _NewRestaurantScreenState extends State<NewRestaurantScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ImagePicker _picker = ImagePicker();
  List<String> restaurantTypes = [];
  List<String> cuisines = [];
  List<String> availableTypes = [];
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
    } catch (e) {}
  }

  bool roomService = true;
  bool roomStatus = true;

  XFile? selectedImage;
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController descCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    getRestaurantandgetcusinename();
    OperationalHoursData.instance.clear();
    MealTimingsData.instance.clear();

    _tabController = TabController(length: 2, vsync: this);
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

  void _showSelectionBottomSheet({
    required String title,
    required List<String> options,
    required List<String> selectedItems,
    required Function(List<String>) onConfirm,
    required bool isTablet,
  }) {
    final TextEditingController searchCtrl = TextEditingController();
    List<String> tempSelected = List.from(selectedItems);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true, // Add this
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            List<String> filteredOptions = options
                .where(
                  (item) => item.toLowerCase().contains(
                    searchCtrl.text.toLowerCase(),
                  ),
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
                    Padding(
                      padding: EdgeInsets.only(top: 12.h),
                      child: Container(
                        width: 40.w,
                        height: 4.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0E0E0),
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                    ),

                    Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 12.h),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Select $title",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 15.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF303030),
                          ),
                        ),
                      ),
                    ),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Container(
                        height: isTablet ? 32.h : 42.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(color: const Color(0xFFE8E8E8)),
                        ),
                        child: Row(
                          children: [
                            Padding(
                              padding: EdgeInsets.only(left: 12.w, right: 8.w),
                              child: Icon(
                                Icons.search,
                                color: const Color(0xFF8A8A8A),
                                size: isTablet ? 18.sp : 20.sp,
                              ),
                            ),
                            Expanded(
                              child: TextField(
                                controller: searchCtrl,
                                onChanged: (value) => setModalState(() {}),
                                decoration: InputDecoration(
                                  hintText: "Search...",
                                  hintStyle: TextStyle(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    color: const Color(0xFF8A8A8A),
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 12.h,
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                ),
                              ),
                            ),
                            // Add clear button for search
                            if (searchCtrl.text.isNotEmpty)
                              GestureDetector(
                                onTap: () {
                                  searchCtrl.clear();
                                  setModalState(() {});
                                },
                                child: Padding(
                                  padding: EdgeInsets.only(right: 12.w),
                                  child: Icon(
                                    Icons.clear,
                                    color: const Color(0xFF8A8A8A),
                                    size: isTablet ? 16.sp : 18.sp,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 12.h),
                    Expanded(
                      child: filteredOptions.isEmpty
                          ? Center(
                              child: Padding(
                                padding: EdgeInsets.all(20.w),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.search_off,
                                      size: isTablet ? 40.sp : 50.sp,
                                      color: const Color(0xFFE0E0E0),
                                    ),
                                    SizedBox(height: 16.h),
                                    Text(
                                      searchCtrl.text.isEmpty
                                          ? "No $title available"
                                          : "No results found for '${searchCtrl.text}'",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 14.sp,
                                        color: const Color(0xFF8A8A8A),
                                        fontWeight: FontWeight.w500,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    if (searchCtrl.text.isNotEmpty)
                                      Padding(
                                        padding: EdgeInsets.only(top: 12.h),
                                        child: TextButton(
                                          onPressed: () {
                                            searchCtrl.clear();
                                            setModalState(() {});
                                          },
                                          child: Text(
                                            "Clear search",
                                            style: TextStyle(
                                              fontSize: isTablet ? 7.sp : 13.sp,
                                              color: const Color(0xFF75985E),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              itemCount: filteredOptions.length,
                              itemBuilder: (context, index) {
                                final item = filteredOptions[index];
                                final isSelected = tempSelected.contains(item);

                                return CheckboxListTile(
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 4.w,
                                    vertical: 0.h,
                                  ),
                                  title: Text(
                                    item,
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 14.sp,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF303030),
                                    ),
                                  ),
                                  value: isSelected,
                                  activeColor: const Color(0xFF75985E),
                                  checkColor: Colors.white,
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                  onChanged: (bool? value) {
                                    setModalState(() {
                                      if (value == true) {
                                        tempSelected.add(item);
                                      } else {
                                        tempSelected.remove(item);
                                      }
                                    });
                                  },
                                );
                              },
                            ),
                    ),

                    Container(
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
                        top:
                            false, // Add this to prevent unnecessary top padding
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 12.h),
                          child: GestureDetector(
                            onTap: () {
                              onConfirm(tempSelected);
                              Navigator.pop(context);
                            },
                            child: Container(
                              height: isTablet ? 32.h : 44.h,
                              decoration: BoxDecoration(
                                color: const Color(0xFF75985E),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                "Confirm",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isTablet ? 8.sp : 14.sp,
                                  fontWeight: FontWeight.w600,
                                ),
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

  void _addType() {
    final bool isTablet = MediaQuery.of(context).size.width > 600;

    FocusScopeNode currentFocus = FocusScope.of(context);
    if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
      currentFocus.focusedChild?.unfocus();
    }

    Future.delayed(Duration(milliseconds: 50), () {
      _showSelectionBottomSheet(
        title: "Restaurant Type",
        options: availableTypes,
        selectedItems: restaurantTypes,
        isTablet: isTablet,
        onConfirm: (selected) {
          setState(() {
            restaurantTypes = selected;
          });
        },
      );
    });
  }

  void _addCuisine() {
    final bool isTablet = MediaQuery.of(context).size.width > 600;
    FocusScopeNode currentFocus = FocusScope.of(context);
    if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
      currentFocus.focusedChild?.unfocus();
    }
    Future.delayed(Duration(milliseconds: 50), () {
      _showSelectionBottomSheet(
        title: "Cuisine",
        options: availableCuisines,
        selectedItems: cuisines,
        isTablet: isTablet,
        onConfirm: (selected) {
          setState(() {
            cuisines = selected;
          });
        },
      );
    });
  }

  Future<int> _getBranchId() async {
    final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
      context,
      listen: false,
    );
    return int.parse(selectedBranchProvider.selectedBranchId!);
  }

  Future<void> _pickImage() async {
    FocusScopeNode currentFocus = FocusScope.of(context);
    if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
      currentFocus.focusedChild?.unfocus();
    }
    Future.delayed(Duration(milliseconds: 50), () async {
      final img = await _picker.pickImage(source: ImageSource.gallery);
      if (img != null) {
        setState(() => selectedImage = img);
      }
    });
  }

  void _removeImage() {
    setState(() => selectedImage = null);
  }

  Future<void> _saveRestaurant() async {
    if (nameCtrl.text.trim().isEmpty) {
      ToastService.showError(context, "Enter restaurant name");
      return;
    }

    if (phoneCtrl.text.trim().isEmpty) {
      ToastService.showError(context, "Enter contact number");
      return;
    }

    if (restaurantTypes.isEmpty) {
      ToastService.showError(context, "Add at least one restaurant type");
      return;
    }

    if (cuisines.isEmpty) {
      ToastService.showError(context, "Add at least one cuisine");
      return;
    }

    final operationalHours = OperationalHoursData.instance.getData();
    final mealTimings = MealTimingsData.instance.getData();

    try {
      final operatingDaysJson = _convertOperationalHoursToJson(
        operationalHours,
      );

      final mealTimes = _extractMealTimings(mealTimings);

      final restaurantTypeIds = await _getRestaurantTypeIds(restaurantTypes);
      final cuisineIds = await _getCuisineIds(cuisines);
      final branchId = await _getBranchId();

      final restaurantdetails = CreateRestaurantModel(
        breakfastEnd: mealTimes['breakfastEnd'] ?? "",
        buffetStart: mealTimes['buffetStart'] ?? "",
        operatingDaysJson: operatingDaysJson,
        hasRoomService: roomService,
        restaurantTypeIds: restaurantTypeIds,
        closingTime: _getClosingTime(operationalHours),
        openingTime: _getOpeningTime(operationalHours),
        breakfastStart: mealTimes['breakfastStart'] ?? "",
        restaurantName: nameCtrl.text.trim(),
        dinnerEnd: mealTimes['dinnerEnd'] ?? "",
        mobileNumber: phoneCtrl.text.trim(),
        dinnerStart: mealTimes['dinnerStart'] ?? "",
        lunchEnd: mealTimes['lunchEnd'] ?? "",
        status: true,
        cuisineIds: cuisineIds,
        images: selectedImage != null ? [selectedImage!.path] : [],
        lunchStart: mealTimes['lunchStart'] ?? "",
        buffetEnd: mealTimes['buffetEnd'] ?? "",
        hasBuffet: mealTimes.containsKey('buffetStart'),
        email: emailCtrl.text.trim(),
        description: descCtrl.text.trim(),
        branchId: branchId,
      );

      final createModelProvider = Provider.of<CreateRestaurantProvider>(
        context,
        listen: false,
      );

      final success = await createModelProvider.CreateRestaurant(
        restaurantdetails,
        selectedImage != null ? [File(selectedImage!.path)] : null,
      );

      if (success) {
        ToastService.showSuccess(context, "Restaurant Created Successfully");

        OperationalHoursData.instance.clear();
        MealTimingsData.instance.clear();

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => RestaurantManagementScreen()),
        );
      } else {
        final errorMsg =
            createModelProvider.errorMessage ?? "Failed to create restaurant";
        ToastService.showError(context, errorMsg);
      }
    } catch (e) {
      ToastService.showError(context, "Error creating restaurant: $e");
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
        if (time12Hour.isEmpty) return "";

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
          return "";
        }
      }

      for (final dayDef in dayDefinitions) {
        final dayName = dayDef['name'] as String;
        final dayId = dayDef['id'] as int;

        final timing = operationalData[dayName];
        if (timing != null) {
          final startTime = timing['start'] ?? '';
          final endTime = timing['end'] ?? '';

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
      return "[]";
    }
  }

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

    // if (mealTimingsData.containsKey('Lunch')) {
    //   final lunch = mealTimingsData['Lunch']!;
    //   final start = convertTo24Hour(lunch['start'] ?? '');
    //   final end = convertTo24Hour(lunch['end'] ?? '');
    //
    //   if (start.isNotEmpty) timings['buffetStart'] = start;
    //   if (end.isNotEmpty) timings['buffetEnd'] = end;
    // }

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
          }
        } else {}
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
          }
        } else {}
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
    String earliestTime = "";

    for (final day in operationalData.values) {
      final startTime = day['start'] ?? '';
      if (startTime.isNotEmpty) {
        try {
          final format = DateFormat("hh:mm a");
          final dateTime = format.parse(startTime);
          final time24 = DateFormat("HH:mm").format(dateTime);

          if (earliestTime.isEmpty || time24.compareTo(earliestTime) < 0) {
            earliestTime = time24;
          }
        } catch (e) {
          if (earliestTime.isEmpty || startTime.compareTo(earliestTime) < 0) {
            earliestTime = startTime;
          }
        }
      }
    }

    return earliestTime;
  }

  String _getClosingTime(Map<String, Map<String, String>> operationalData) {
    String latestTime = "";

    for (final day in operationalData.values) {
      final endTime = day['end'] ?? '';
      if (endTime.isNotEmpty) {
        try {
          final format = DateFormat("hh:mm a");
          final dateTime = format.parse(endTime);
          final time24 = DateFormat("HH:mm").format(dateTime);

          if (latestTime.isEmpty || time24.compareTo(latestTime) > 0) {
            latestTime = time24;
          }
        } catch (e) {
          if (latestTime.isEmpty || endTime.compareTo(latestTime) > 0) {
            latestTime = endTime;
          }
        }
      }
    }

    return latestTime;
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
                        RestaurantOperationalTab(),
                      ],
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: _buildSaveButton(isTablet),
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isTablet) {
    return GradientAppBar(
      title: "Add New Restaurant",
      onBack: () => Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => RestaurantManagementScreen()),
      ),
    );
  }

  Widget _buildDescriptionBox(bool isTablet) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
      child: Text(
        "Create a new menu item and customize its price, type, and serving details.",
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
          width: isTablet ? 220.w : 255.w,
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
            tabs: [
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
            onAdd: _addType,

            isTablet: isTablet,
          ),
          SizedBox(height: 14.h),

          _buildMainDetailsCard(isTablet),

          SizedBox(height: 14.h),

          _buildTypeCuisineCard(
            title: "Cuisine",
            list: cuisines,
            onAdd: _addCuisine,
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
          // Restaurant Name
          buildLabelFieldWithIcon(
            label: "Restaurant Name",
            hint: "--Enter Name--",
            controller: nameCtrl,
            iconPath: "assets/images/name.png",
            isRequired: true,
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
                width: isTablet ? 14.w : 22.w,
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

          // Upload image box
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              height: isTablet ? 32.h : 40.h,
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
                    width: isTablet ? 12.w : 18.w,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    selectedImage == null ? "Add Image" : "Change Image",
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

          if (selectedImage != null) ...[
            SizedBox(height: 10.h),
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: Image.file(
                    File(selectedImage!.path),
                    width: double.infinity,
                    height: isTablet ? 120.h : 140.h,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8.h,
                  right: 8.w,
                  child: GestureDetector(
                    onTap: _removeImage,
                    child: Container(
                      padding: EdgeInsets.all(isTablet ? 3.w : 6.w),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        color: Colors.white,
                        size: isTablet ? 8.sp : 18.sp,
                      ),
                    ),
                  ),
                ),
              ],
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
            width: isTablet ? 12.w : 18.w,
            height: isTablet ? 12.w : 18.w,
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton(bool isTablet) {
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
            onTap: _saveRestaurant,
            child: Container(
              height: isTablet ? 30.h : 42.h,
              decoration: BoxDecoration(
                color: const Color(0xFF75985E),
                borderRadius: BorderRadius.circular(6.r),
              ),
              alignment: Alignment.center,
              child: Text(
                "Save Restaurant",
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
