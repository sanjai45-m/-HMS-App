import 'dart:async';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/amenity/amenity_model.dart';
import '../../providers/amenity/amenity_provider.dart';
import '../../widgets/amenities/groupbydate_function.dart';
import 'amenities_details.dart';
import 'create_amenities.dart';

class AmenitiesManagementWrapper extends StatelessWidget {
  const AmenitiesManagementWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AmenityProvider(),
      child: const AmenitiesManagement(),
    );
  }
}

class AmenitiesManagement extends StatefulWidget {
  const AmenitiesManagement({super.key});

  @override
  State<AmenitiesManagement> createState() => _AmenitiesManagementState();
}

class _AmenitiesManagementState extends State<AmenitiesManagement> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;
  bool _isSearching = false;
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    _setupSearchListener();
    _loadInitialData();
    _loadPermissions();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("amenities");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }


  void _loadInitialData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AmenityProvider>(context, listen: false);
      provider.setStatusFilter("All Status");
      provider.setSearchTerm('');
      provider.setSorting('name', 'asc');
      provider.fetchAmenities(context: context);
    });
  }

  void _setupSearchListener() {
    _searchController.addListener(() {
      if (_isSearching) {
        _debounceSearch();
      }
    });
  }

  void _debounceSearch() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      final provider = Provider.of<AmenityProvider>(context, listen: false);
      provider.setSearchTerm(_searchController.text);
      provider.fetchAmenities(context: context);
    });
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (_isSearching) {
        _searchFocusNode.requestFocus();
      } else {
        _searchFocusNode.unfocus();
        _searchController.clear();
        final provider = Provider.of<AmenityProvider>(context, listen: false);
        provider.setSearchTerm('');
        provider.fetchAmenities(context: context);
      }
    });
  }

  Widget _buildShimmerLoading(bool isTablet) {
    return ListView.separated(
      padding: EdgeInsets.only(top: 8.h, bottom: 80.h),
      itemCount: 6,
      separatorBuilder: (_, __) => SizedBox(height: isTablet ? 5.h : 10.h),
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5.r),
              border: Border.all(color: const Color(0xFFF4F4F6)),
            ),
            child: Row(
              children: [
                Container(
                  height: isTablet ? 30.r : 36.r,
                  width: isTablet ? 30.r : 36.r,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: isTablet ? 8.h : 12.h,
                        width: double.infinity,
                        color: Colors.white,
                      ),
                      SizedBox(height: 6.h),
                      Container(
                        height: isTablet ? 8.h : 10.h,
                        width: 150.w,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                Container(
                  height: isTablet ? 16.h : 20.h,
                  width: isTablet ? 40.w : 60.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _navigateToCreateAmenity() async {
    if (_isSearching) {
      _searchFocusNode.unfocus();
    }
    final newAmenity = await pushFast(
      context,
      const CreateAmenities(),
      ms: 100,
    );
    if (newAmenity != null) {
      final provider = Provider.of<AmenityProvider>(context, listen: false);
      provider.fetchAmenities(context: context);
    }
  }


  Widget _buildDefaultAppBar() {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      key: const ValueKey('defaultAppBar'),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => NavigationHelper.navigateToMasterControl(context),
            child: Image.asset(
              'assets/images/green_back.png',
              width: isTablet ? 20.w : 26.w,
              height: isTablet ? 20.h : 26.h,
              fit: BoxFit.contain,
            ),
          ),
          Expanded(
            child: Text(
              "Amenities",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: isTablet ? 8.sp : 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          GestureDetector(
            onTap: _toggleSearch,
            child: Image.asset(
              'assets/images/search_image.png',
              width: isTablet ? 20.w : 26.w,
              height: isTablet ? 20.h : 26.h,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAppBar() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      key: const ValueKey('searchAppBar'),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: _toggleSearch,
            child: Container(
              height: isTablet ? 20.h : 26.h,
              width: isTablet ? 20.w : 26.w,
              padding: const EdgeInsets.all(4.0),
              child: const Icon(Icons.arrow_back, color: Colors.white),
            ),
          ),
          Expanded(
            child: Container(
              height: isTablet ? 28.h : 30.h,
              margin: EdgeInsets.symmetric(horizontal: 10.w),
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8.r),
              ),
              alignment: Alignment.center,
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                autofocus: true,
                cursorColor: Colors.white,
                textAlign: TextAlign.start,
                textAlignVertical: TextAlignVertical.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isTablet ? 8.sp : 14.sp,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: "Search amenities...",
                  hintStyle: TextStyle(
                    color: Colors.white70,
                    fontSize: isTablet ? 8.sp : 13.sp,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.close,
                            color: Colors.white,
                            size: isTablet ? 10.sp : 18,
                          ),
                          onPressed: () => _searchController.clear(),
                        )
                      : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          await NavigationHelper.navigateToMasterControl(context);
        }
      },
      child: Consumer<AmenityProvider>(
        builder: (context, provider, child) {
          return ResponsiveBuilder(
            builder: (context, sizingInfo) {
              final isTablet =
                  sizingInfo.deviceScreenType == DeviceScreenType.tablet;

              return Scaffold(
                appBar: PreferredSize(
                  preferredSize: Size.fromHeight(
                    isTablet ? 120.h : 80.h,
                  ),
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF75985E), Color(0xFF567A3F)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    padding: isTablet
                        ? EdgeInsets.only(
                            top: 45.h,
                            left: 12.w,
                            right: 12.w,
                            bottom: 5.h,
                          )
                        : EdgeInsets.only(
                            top: MediaQuery.of(context).padding.top + 10.h,
                            left: 16.w,
                            right: 16.w,
                            bottom: 10.h,
                          ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, animation) =>
                          FadeTransition(opacity: animation, child: child),
                      child: _isSearching
                          ? _buildSearchAppBar()
                          : _buildDefaultAppBar(),
                    ),
                  ),
                ),
                backgroundColor: const Color(0xFFF4F5F4),
                body: Stack(
                  children: [
                    RefreshIndicator(
                      onRefresh: () => provider.refreshAmenities(),
                      child: GestureDetector(
                        onTap: () => FocusScope.of(context).unfocus(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: EdgeInsets.all(10.w),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          "Manage hotel amenities and services for guest convenience",
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            color: Colors.black,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () =>
                                            _showSortBottomSheet(context),
                                        child: Image.asset(
                                          "assets/images/filter_img.png",
                                          height: isTablet ? 22.h : 28.h,
                                          width: isTablet ? 22.w : 28.w,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 10.h),
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: 110.w,
                                        child: _buildFilterDropdown(
                                          items: const [
                                            "All Status",
                                            "Active",
                                            "Inactive",
                                          ],
                                          currentValue:
                                              provider.selectedStatusFilter,
                                          onChanged: (val) {
                                            provider.setStatusFilter(val);
                                            provider.fetchAmenities(context: context);
                                          },
                                          isTablet: isTablet,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                child: _buildAmenitiesList(provider, isTablet),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_canCreate)
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 30.h),
                        child: ElevatedButton(
                          onPressed: _navigateToCreateAmenity,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF75985E),
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: isTablet ? 6.h : 8.h,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: isTablet ? 6.r : 8.r,
                                backgroundColor: Colors.white,
                                child: Icon(
                                  Icons.add,
                                  color: const Color(0xFF75985E),
                                  size: isTablet ? 10.sp : 12.sp,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                "Add Amenity",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (provider.isLoading && provider.amenities.isEmpty)
                      _buildLoadingOverlay(),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildAmenitiesList(AmenityProvider provider, bool isTablet) {
    if (provider.isLoading && provider.amenities.isEmpty) {
      return _buildShimmerLoading(isTablet);
    }

    if (provider.amenities.isEmpty) {
      return _emptyStateWidget(
        _isSearching && _searchController.text.isNotEmpty
            ? "No amenities found for '${_searchController.text}'"
            : "No Amenities Have Been Created",
      );
    }
    final Map<String, List<dynamic>> groupedByDate = {};

    for (final amenity in provider.amenities) {
      final dateKey = _formatDate(amenity.createdDate!);
      if (!groupedByDate.containsKey(dateKey)) {
        groupedByDate[dateKey] = [];
      }
      groupedByDate[dateKey]!.add(amenity);
    }

    final groupedList = groupedByDate.entries.toList();
    return NotificationListener<ScrollNotification>(
      onNotification: (scrollNotification) {
        if (scrollNotification is ScrollEndNotification) {
          final metrics = scrollNotification.metrics;
          if (metrics.pixels >= metrics.maxScrollExtent - 100 &&
              !provider.isLoading &&
              provider.page < provider.totalPages) {
            provider.loadMoreAmenities();
          }
        }
        return false;
      },

      child: ListView.separated(
        padding: EdgeInsets.only(top: 2.h, bottom: 80.h),
        itemCount: groupedList.length + (provider.isLoading ? 1 : 0),
        separatorBuilder: (_, __) => SizedBox(height: isTablet ? 5.h : 5.h),
        itemBuilder: (context, index) {
          if (index == groupedList.length) {
            return _buildLoadMoreIndicator();
          }

          final amenity = groupedList[index];
          final date = amenity.key;
          final amenitiesForDate = amenity.value;

          return Padding(
            padding: EdgeInsets.symmetric(vertical: 5.h),
            child: Column(
              children: [
                Row(
                  children: [
                    Image.asset(
                      "assets/images/date.png",
                      height: isTablet ? 10.h : 15.h,
                      color: Color(0xFF6B6E7B),
                      width: isTablet ? 10.w : 15.w,
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      '${date}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6B6E7B),
                        fontSize: isTablet ? 7.sp : 12.sp,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: amenitiesForDate.map<Widget>((amenity) {
                    return Padding(
                      padding: EdgeInsets.only(
                          bottom: amenitiesForDate.indexOf(amenity) ==
                              amenitiesForDate.length - 1 ? 6.h : 8.h),
                      child: buildGestureDetector(
                          amenity as AmenityModel, isTablet),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        }
      ),
    );
  }
  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return 'Invalid date';
    }
  }

  Widget _buildLoadMoreIndicator() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFF75985E)),
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.3),
      child: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFF75985E)),
        ),
      ),
    );
  }

  GestureDetector buildGestureDetector(AmenityModel amenity, bool isTablet) {
    return GestureDetector(
      onTap: () =>
          pushFast(context, AmenitiesDetailsScreen(amenity: amenity,canEditAndDelete: _canCreate,), ms: 100),
      child: Container(
        padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5.r),
          border: Border.all(color: const Color(0xFFF4F4F6)),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: isTablet ? 30.r : 24.r,
              width: isTablet ? 30.r : 24.r,
              decoration: const BoxDecoration(
                color: Color(0xFFF1FFF2),
                shape: BoxShape.circle,
              ),
              child: Image.network(
                height: 20.h,
                width: 20.w,
                "${BaseUrl.imageUrl}/${amenity.amenityImage}",
                errorBuilder: (context, error, stackTrace) {
                  return Image.asset(
                    'assets/images/amenities.png', // dummy image
                    fit: BoxFit.cover,
                  );
                },
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    amenity.amenityName,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    amenity.description ?? "No description available",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 10.sp,
                      color: const Color(0xFF6B6E7B),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 7.w,
                vertical: isTablet ? 2.h : 2.h,
              ),
              decoration: BoxDecoration(
                color: amenity.status
                    ? const Color(0xFFE6F5E3)
                    : const Color(0xFFFDE9E9),
                borderRadius: BorderRadius.circular(5.r),
                border: Border.all(
                  color: amenity.status
                      ? const Color(0xFFB4DDB8)
                      : const Color(0xFFF4C5C5),
                ),
              ),
              child: Text(
                amenity.status ? "Active" : "Inactive",
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 9.sp,
                  color: amenity.status
                      ? const Color(0xFF1E8D44)
                      : const Color(0xFFD92D20),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterDropdown({
    required List<String> items,
    required String currentValue,
    required Function(String) onChanged,
    required bool isTablet,
  }) {
    return SizedBox(
      height: isTablet ? 30.h : 30.h,
      child: DropdownButtonHideUnderline(
        child: DropdownButton2<String>(
          value: currentValue,
          isExpanded: true,
          hint: Text(
            currentValue,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 11.sp,
              color: const Color(0xFF121319),
              fontWeight: FontWeight.w400,
            ),
          ),
          selectedItemBuilder: (context) {
            return items.map((item) {
              return Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  item,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 11.sp,
                    color: const Color(0xFF121319),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              );
            }).toList();
          },
          items: items.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 11.sp,
                  color: const Color(0xFF121319),
                  fontWeight: FontWeight.w400,
                ),
              ),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              onChanged(newValue);
            }
          },
          buttonStyleData: ButtonStyleData(
            height: 30.h,
            width: 110.w,
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF9F9F9),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: const Color(0xFFE3E3E3)),
            ),
          ),
          iconStyleData: IconStyleData(
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              size: isTablet ? 15.sp : 18.sp,
              color: const Color(0xFF707070),
            ),
          ),
          dropdownStyleData: DropdownStyleData(
            maxHeight: 180.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: const Color(0xFFE3E3E3),
                width: 1,
              ),
            ),
          ),
          menuItemStyleData: MenuItemStyleData(
            height: 36.h,
            padding: EdgeInsets.symmetric(horizontal: 10.w),
          ),
        ),
      ),
    );
  }

  void _showSortBottomSheet(BuildContext context) {
    final provider = Provider.of<AmenityProvider>(context, listen: false);
    final bool isTablet = ScreenUtil().screenWidth > 600;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (bottomSheetContext) {
        String? selectedOrderBy = provider.selectedOrderBy;
        String? selectedOrder = provider.selectedOrder;

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned(
                  top: isTablet ? -35.h : -55.h,
                  child: GestureDetector(
                    // Use the main context to pop, not the bottom sheet's
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: isTablet ? 30.w : 45.w,
                      height: isTablet ? 30.h : 45.h,
                      decoration: const BoxDecoration(
                        color: Color(0xFF484640),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: isTablet ? 12.sp : 16.sp,
                        ),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Container(
                    width: 402.w,
                    height: isTablet ? 190.h : 210.h,
                    padding: EdgeInsets.symmetric(
                      horizontal: 18.w,
                      vertical: 15.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(13.r),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Image.asset(
                                    'assets/images/filtericon.png',
                                    width: isTablet ? 12.w : 18.w,
                                    height: isTablet ? 12.h : 18.h,
                                    fit: BoxFit.contain,
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    "Sort By",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 14.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                      height: 1.0,
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () => Navigator.pop(bottomSheetContext),
                                child: const Icon(Icons.close),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          // Name Sort Option
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedOrderBy = 'amenityName';
                                selectedOrder = selectedOrder == 'asc'
                                    ? 'desc'
                                    : 'asc';
                              });
                            },
                            child: Container(
                              width: 370.w,
                              height: isTablet ? 28.h : 35.h,
                              padding: EdgeInsets.only(left: 0.w, right: 8.w),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: selectedOrderBy == 'amenityName'
                                      ? const Color(0xFF75985E)
                                      : Colors.transparent,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(left: 10.w),
                                    child: Text(
                                      "Name",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        color: const Color(0xFF121319),
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        selectedOrderBy == 'amenityName' &&
                                                selectedOrder == 'desc'
                                            ? "Z to A"
                                            : "A to Z",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          fontWeight: FontWeight.w400,
                                          color: const Color(0xFF90929E),
                                          height: 1.1,
                                        ),
                                      ),
                                      SizedBox(width: 4.w),
                                      Icon(
                                        selectedOrderBy == 'amenityName' &&
                                                selectedOrder == 'desc'
                                            ? Icons.arrow_downward_rounded
                                            : Icons.arrow_upward_rounded,
                                        size: isTablet ? 10.sp : 14.sp,
                                        color: const Color(0xFF90929E),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 10.h),
                          // Date Sort Option
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedOrderBy = 'createdDate';
                                selectedOrder = selectedOrder == 'asc'
                                    ? 'desc'
                                    : 'asc';
                              });
                            },
                            child: Container(
                              width: 370.w,
                              height: isTablet ? 28.h : 35.h,
                              padding: EdgeInsets.only(left: 0.w, right: 8.w),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: selectedOrderBy == 'createdDate'
                                      ? const Color(0xFF75985E)
                                      : Colors.transparent,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(left: 10.w),
                                    child: Text(
                                      "Date",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        color: const Color(0xFF121319),
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        selectedOrderBy == 'createdDate' &&
                                                selectedOrder == 'desc'
                                            ? "New to Old"
                                            : "Old to New",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          fontWeight: FontWeight.w400,
                                          color: const Color(0xFF90929E),
                                          height: 1.1,
                                        ),
                                      ),
                                      SizedBox(width: 4.w),
                                      Icon(
                                        selectedOrderBy == 'createdDate' &&
                                                selectedOrder == 'desc'
                                            ? Icons.arrow_downward_rounded
                                            : Icons.arrow_upward_rounded,
                                        size: isTablet ? 10.sp : 14.sp,
                                        color: const Color(0xFF90929E),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 18.h),
                          Container(
                            width: double.infinity,
                            height: 1.5.h,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black12.withOpacity(0.15),
                                  blurRadius: 5,
                                  offset: const Offset(0, -2),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Selected Sorting",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: const Color(0xFF90929E),
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  Text(
                                    selectedOrderBy == null
                                        ? "None"
                                        : selectedOrderBy == 'amenityName'
                                        ? "Name ${selectedOrder == 'asc' ? 'A-Z' : 'Z-A'}"
                                        : "Date ${selectedOrder == 'asc' ? 'Oldest to Newest' : 'Newest to Oldest'}",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              GestureDetector(
                                onTap: () {
                                  provider.setSorting(
                                    selectedOrderBy ?? 'name',
                                    selectedOrder ?? 'asc',
                                  );
                                  provider.fetchAmenities(context: context);
                                  Navigator.pop(bottomSheetContext);
                                },
                                child: Container(
                                  width: isTablet ? 80.w : 105.w,
                                  height: 30.h,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF75985E),
                                    borderRadius: BorderRadius.circular(5.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(
                                          0xFF75985E,
                                        ).withOpacity(0.35),
                                        blurRadius: 30,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      "Apply",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _emptyStateWidget(String message) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/amenities.png',
              width: isTablet ? 150.w : 200.w,
              height: isTablet ? 100.h : 150.h,
            ),
            SizedBox(height: 12.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              'Manage hotel amenities and services to enhance guest experience. Add amenities like pool, gym, spa, etc.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 14.sp,
                color: const Color(0xff606A77),
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
