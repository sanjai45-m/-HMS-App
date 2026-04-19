import 'dart:async';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/room_type/room_details_pageui.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/room_type/room_type_response_models.dart';
import '../../providers/room_type/room_type_provider.dart';
import '../menu/menu_screen.dart';
import 'create_room_type.dart';

class RoomTypeManagement extends StatefulWidget {
  const RoomTypeManagement({super.key});

  @override
  State<RoomTypeManagement> createState() => _RoomTypeManagementState();
}

class _RoomTypeManagementState extends State<RoomTypeManagement> {
  String _selectedStatusFilter = "By Status";
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;
  bool _canCreate = false;

  String? _orderBy;
  String? _order;

  @override
  void initState() {
    super.initState();
    _setupSearchListener();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<RoomTypeWithPaginationProvider>(
        context,
        listen: false,
      );
      if (provider.roomTypes.isNotEmpty &&
          provider.roomTypes.first.images.isNotEmpty) {
        print("Image Path: ${provider.roomTypes.first.images.first.imagePath}");
      } else {
        print("No image path available on init.");
      }
    });
    _loadPermissions();
    _loadRoomTypes();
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
      final canWrite = await PermissionHelper.canWrite("roomtype");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  void _loadRoomTypes() {
    final provider = Provider.of<RoomTypeWithPaginationProvider>(context, listen: false,);
    bool? statusFilter;
    if (_selectedStatusFilter == "Active") {
      statusFilter = true;
    } else if (_selectedStatusFilter == "Inactive") {
      statusFilter = false;
    }

    provider.fetchAllRoomTypesWithContext(
      context: context,
      status: statusFilter,
      searchTerm: _isSearching ? _searchController.text : '',
      orderBy: _orderBy,
      order: _order,
    );
  }

  Widget _buildShimmerLoading(bool isTablet) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: GradientAppBar(title: "Room Type Management",),
      body: Container(
        margin: EdgeInsets.only(top: 60.h),
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: ListView.separated(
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
        ),
      ),
    );
  }

  void _setupSearchListener() {
    _searchController.addListener(() {
      if (_isSearching) {
        _debounceSearch();
      }
    });
  }

  bool? _getStatusFilter() {
    if (_selectedStatusFilter == "Active") return true;
    if (_selectedStatusFilter == "Inactive") return false;
    return null;
  }

  void _debounceSearch() {
    _debounceTimer?.cancel();

    _debounceTimer = Timer(const Duration(milliseconds: 800), () {
      final provider = Provider.of<RoomTypeWithPaginationProvider>(
        context,
        listen: false,
      );

      final searchTerm = _searchController.text.trim();

      if (searchTerm.isNotEmpty) {
        provider.searchRoomTypes(
          context: context,
          searchTerm: searchTerm,
          status: _getStatusFilter(),
          orderBy: _orderBy,
          order: _order,
        );
      } else if (provider.roomTypes.isNotEmpty) {
        provider.resetPagination();
        _loadRoomTypes();
      }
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
        final provider = Provider.of<RoomTypeWithPaginationProvider>(
          context,
          listen: false,
        );
        provider.resetPagination();
        _loadRoomTypes();
      }
    });
  }


  List<RoomTypeModel> _getFilteredRoomTypes(List<RoomType> apiRoomTypes) {
    return apiRoomTypes.map((roomType) {
      return RoomTypeModel(
        id: roomType.roomTypeId,
        name: roomType.roomTypeName,
        status: roomType.status,
        price: roomType.totalAmount.toStringAsFixed(2),
        adults: roomType.adultCount,
        children: roomType.childCount,
        description: roomType.description,
        date: DateTime.tryParse(roomType.createdDate) ?? DateTime.now(),
        baseprice: roomType.basePrice,
      );
    }).toList();
  }

  void _applySorting(String? orderBy, String? order) {
    setState(() {
      _orderBy = orderBy;
      _order = order;
    });
    Navigator.pop(context);
    _loadRoomTypes();
  }
  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return "${date.day} ${_getMonthName(date.month)} ${date.year}";
    } catch (e) {
      return dateString;
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
  Widget _buildRoomTypeHeroImage(RoomType roomType) {
    final heroTag = 'roomTypeImage_${roomType.roomTypeId}';

    if (roomType.images.isEmpty) {
      return Hero(
        tag: heroTag,
        child: Image.asset("assets/images/rooms.png", fit: BoxFit.cover,
        ),
      );
    }

    return Hero(
      tag: heroTag,
      child: _buildRoomTypeImage(roomType.images.first),
    );
  }

  Widget _buildDefaultAppBar() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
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
              "Room Type Management",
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
                  hintText: "Search room types...",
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

  Widget _buildRoomTypeImage(RoomTypeImage roomImage) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    String baseUrl = BaseUrl.imageUrl.trim();
    String imagePath = roomImage.imagePath.trim();

    if (baseUrl.endsWith('/')) {
      baseUrl = baseUrl.substring(0, baseUrl.length - 1);
    }

    if (imagePath.startsWith('/')) {
      imagePath = imagePath.substring(1);
    }

    final String imageUrl = '$baseUrl/$imagePath';

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,

      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: Colors.grey[200],
          child: const Center(
            child: SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.grey[200],
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.broken_image_outlined,
                color: Colors.grey[400],
                size: isTablet ? 18.sp : 24.sp,
              ),
            ],
          ),
        );
      },
    );
  }

  void _loadMoreRoomTypes() {
    final provider = Provider.of<RoomTypeWithPaginationProvider>(
      context,
      listen: false,
    );

    bool? statusFilter;
    if (_selectedStatusFilter == "Active") {
      statusFilter = true;
    } else if (_selectedStatusFilter == "Inactive") {
      statusFilter = false;
    }

    provider.fetchAllRoomTypes(
      context: context,
      status: statusFilter,
      searchTerm: _isSearching ? _searchController.text : '',
      orderBy: _orderBy,
      order: _order,
      loadMore: true,
    );
  }

  Widget _buildLoadingIndicator(bool isTablet) {
    return Container(
      padding: EdgeInsets.all(16.h),
      child: Center(
        child: SizedBox(
          height: 24.h,
          width: 24.h,
          child: CircularProgressIndicator(
            strokeWidth: 2.0,
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF75985E)),
          ),
        ),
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
      child: Consumer<RoomTypeWithPaginationProvider>(
        builder: (context, roomTypeProvider, child) {
          return ResponsiveBuilder(
            builder: (context, sizingInfo) {
              final isTablet =
                  sizingInfo.deviceScreenType == DeviceScreenType.tablet;
      
              final filteredRoomTypes = _getFilteredRoomTypes(
                roomTypeProvider.roomTypes,
              );
              return Scaffold(
                appBar: PreferredSize(
                  preferredSize: Size.fromHeight(120.h),
                  child: Container(
                    decoration: const BoxDecoration(color: Color(0xFF75985E)),
                    padding: EdgeInsets.only(
                      top: 45.h,
                      left: 12.w,
                      right: 12.w,
                      bottom: 5.h,
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _isSearching
                          ? _buildSearchAppBar()
                          : _buildDefaultAppBar(),
                    ),
                  ),
                ),
                backgroundColor: Color(0xFFF4F5F4),
                body: Stack(
                  children: [
                    RefreshIndicator(
                      onRefresh: () async {
                        _loadRoomTypes();
                      },
                      child: GestureDetector(
                        onTap: () => FocusScope.of(context).unfocus(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: EdgeInsets.all(10.w),
                              decoration: BoxDecoration(color: Colors.white),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          "Grouping similar services for easy navigation and customer access.",
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 11.sp,
                                            color: Colors.black,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 2.w,),
                                      GestureDetector(
                                        onTap: _showSortBottomSheet,
                                        child: Image.asset(
                                          "assets/images/filter_img.png",
                                          height: isTablet ? 22.h : 34.h,
                                          width: isTablet ? 25.w : 32.w,
                                        ),
                                      ),
                                      SizedBox(width: 4.w,),
                                    ],
                                  ),
                                  SizedBox(height: 10.h),
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: isTablet ? 90.w : 110.w,
                                        child: _buildFilterDropdown(
                                          items: const ["By Status", "Active", "Inactive",],
                                          currentValue: _selectedStatusFilter,
                                          onChanged: (val) {
                                            setState(
                                              () => _selectedStatusFilter = val,
                                            );
                                            final provider = Provider.of<RoomTypeWithPaginationProvider>(context, listen: false);
                                            provider.resetPagination();
                                            _loadRoomTypes();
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
                                padding: EdgeInsets.symmetric(horizontal: 10.w),
                                child: Builder(
                                  builder: (context) {
                                    if (roomTypeProvider.errorMessage != null) {
                                      return Center(
                                        child: Text(
                                          roomTypeProvider.errorMessage!,
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            color: Colors.red,
                                          ),
                                        ),
                                      );
                                    }
      
                                    if (roomTypeProvider.isLoading &&
                                        filteredRoomTypes.isEmpty) {
                                      return Center(
                                        child: _buildLoadingIndicator(isTablet),
                                      );
                                    }
      
                                    if (filteredRoomTypes.isEmpty &&
                                        _isSearching) {
                                      return _emptyStateWidget(
                                        "No room types found for '${_searchController.text}'",
                                      );
                                    }
      
                                    if (filteredRoomTypes.isEmpty) {
                                      String emptyMessage;
                                      if (_selectedStatusFilter == "Active") {
                                        emptyMessage = "No Active Room Types";
                                      } else if (_selectedStatusFilter == "Inactive") {
                                        emptyMessage = "No Inactive Room Types";
                                      } else {
                                        emptyMessage = "No Room Types Have Been Created";
                                      }
                                      return _emptyStateWidget(emptyMessage);
                                    }
      
                                    return NotificationListener<
                                      ScrollNotification
                                    >(
                                      onNotification:
                                          (ScrollNotification scrollInfo) {
                                            if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent &&
                                                roomTypeProvider.hasMore &&
                                                !roomTypeProvider.isLoading) {
                                              _loadMoreRoomTypes();
                                            }
                                            return false;
                                          },
                                      child: ListView.separated(
                                        padding: EdgeInsets.only(top: 2.h, bottom: 80.h,),
                                        itemCount: filteredRoomTypes.length + (roomTypeProvider.hasMore && !roomTypeProvider.isLoading ? 1 : 0),
                                        separatorBuilder: (_, __) => SizedBox(
                                          height: isTablet ? 5.h : 5.h,
                                        ),
                                        itemBuilder: (context, index) {
                                          if (index >= filteredRoomTypes.length) {
                                            return _buildLoadingIndicator(
                                              isTablet,
                                            );
                                          }
      
                                          final roomType = filteredRoomTypes[index];
                                          bool showDate = false;
                                          if (index == 0) {
                                            showDate = true;
                                          } else {
                                            final prevRoomType = filteredRoomTypes[index - 1];
                                            if (roomType.date != null &&
                                                prevRoomType.date != null &&
                                                (roomType.date!.year != prevRoomType.date!.year ||
                                                    roomType.date!.month != prevRoomType.date!.month ||
                                                    roomType.date!.day != prevRoomType.date!.day)) {
                                              showDate = true;
                                            }
                                          }
      
                                          final roomTypeModel = filteredRoomTypes[index];
                                          final fullRoomTypeForDetails = roomTypeProvider.roomTypes.firstWhere((rt) => rt.roomTypeId == roomTypeModel.id,);
                                          return buildGestureDetector(
                                            showDate, roomType,
                                            fullRoomTypeForDetails, isTablet,
                                          );
                                        },
                                      ),
                                    );
                                  },
                                ),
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
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.r),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x5975985E),
                                blurRadius: 30.0,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed:() {
                              pushFast(context, CreateRoomType(), ms: 100);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF75985E),
                              padding: EdgeInsets.symmetric(
                                horizontal: isTablet ? 10.w : 12.w,
                                vertical: isTablet ? 6.h : 8.h,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(isTablet ? 4.r : 8.r),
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
                                    color: Color(0xFF75985E),
                                    size: isTablet ? 8.sp : 12.sp,
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  "Add New Room Type",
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
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  GestureDetector buildGestureDetector(
    bool showDate,
    RoomTypeModel roomType,
    RoomType fullRoomType,
    bool isTablet,
  ) {
    return GestureDetector(
      onTap: () {
        pushFast(context,RoomTypeDetailsPage(roomType: fullRoomType,canEditAndDelete: _canCreate,), ms: 100);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showDate && roomType.date != null)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 5.h),
              child: Row(
                children: [
                  Image.asset(
                    "assets/images/date.png",
                    height: isTablet ? 10.h : 15.h,
                    color: const Color(0xFF6B6E7B),
                    width: isTablet ? 10.w : 15.w,
                  ),
                  SizedBox(width: 5.w),
                  Text(
                  _formatDate(roomType.date.toString()),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF6B6E7B),
                      fontSize: isTablet ? 8.sp : 12.sp,
                    ),
                  ),
                ],
              ),
            ),
          Container(
            padding: EdgeInsets.all(5.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10.r),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(7.r),
                  child: SizedBox(
                    width: isTablet ? 75.w : 80.w,
                    height: isTablet ? 75.h : 65.h,
                    child: _buildRoomTypeHeroImage(fullRoomType),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              roomType.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: isTablet ? 8.sp : 12.sp,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 3.h,
                            ),
                            decoration: BoxDecoration(
                              color: roomType.status
                                  ? const Color(0xFFDFF6E3)
                                  : const Color(0xFFFDECEA),
                              borderRadius: BorderRadius.circular(5.r),
                            ),
                            child: Text(
                              roomType.status ? 'Active' : 'Inactive',
                              style: TextStyle(
                                color: roomType.status
                                    ? const Color(0xFF1E8D44)
                                    : const Color(0xFFD92D20),
                                fontSize: isTablet ? 7.sp : 9.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 4.h),
                      Text(
                        '₹ ${roomType.baseprice ?? "0"}',
                        style: TextStyle(
                          color: const Color(0xFF1E8D44),
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      SizedBox(height: 6.h),
                      Row(
                        children: [
                          Image.asset(
                            'assets/images/dirper.png',
                            height: isTablet ? 10.sp : 15.sp,
                            width: isTablet ? 10.sp : 15.sp,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            "Adult - ${roomType.adults}",
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 10.sp,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Image.asset(
                            'assets/images/baby_image.png',
                            height: isTablet ? 10.sp : 15.sp,
                            width: isTablet ? 10.sp : 15.sp,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            "Children - ${roomType.children}",
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 10.sp,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: isTablet ? 3.h : 6.h),
                      Text(
                        roomType.description,
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 10.sp,
                          color: const Color(0xFF6B6E7B),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown({
    required List<String> items,
    required String currentValue,
    required Function(String) onChanged,
    required bool isTablet,
  }) {
    return Container(
      height: isTablet ? 24.h : 30.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5.r),
        border: Border.all(color: const Color(0xFFD0D5DD)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton2<String>(
          value: currentValue,
          isExpanded: true,
          dropdownStyleData: DropdownStyleData(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              color: Colors.white,
              border: Border.all(color: const Color(0xFFD0D5DD)),
            ),
            elevation: 2,
            offset: const Offset(0, -2),
          ),
          buttonStyleData: ButtonStyleData(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            height: isTablet ? 24.h : 30.h,
            width: double.infinity,
          ),
          iconStyleData: IconStyleData(
            icon: Icon(
              Icons.keyboard_arrow_down_outlined,
              size: isTablet ? 16.sp : 20.sp,
              color: const Color(0xFF667085),
            ),
          ),
          items: items.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 12.sp,
                  color: Colors.black,
                ),
              ),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              onChanged(newValue);
            }
          },
        ),
      ),
    );
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (_) {
        String? selectedOrderBy = _orderBy;
        String? selectedOrder = _order;
        final bool isTablet = ScreenUtil().screenWidth > 600;
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned(
                  top: -55.h,
                  child: GestureDetector(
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
                          size:isTablet ? 12.sp :  16.sp,
                          weight: 700,
                        ),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Container(
                    width: double.infinity,
                    height: isTablet ? 230.h : 250.h,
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
                                    height:isTablet ? 12.h :  18.h,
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
                                onTap: () => Navigator.pop(context),
                                child: Icon(Icons.close),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          // Name Sort Option
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedOrderBy = 'roomTypeName';
                                selectedOrder = selectedOrder == 'asc'
                                    ? 'desc'
                                    : 'asc';
                              });
                            },
                            child: Container(
                              width: 370.w,
                              height: 35.h,
                              padding: EdgeInsets.only(left: 0.w, right: 8.w),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: selectedOrderBy == 'roomTypeName'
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
                                        fontSize:isTablet ? 8.sp :  12.sp,
                                        color: const Color(0xFF121319),
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        selectedOrderBy == 'roomTypeName' &&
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
                                        selectedOrderBy == 'roomTypeName' &&
                                                selectedOrder == 'desc'
                                            ? Icons.arrow_downward_rounded
                                            : Icons.arrow_upward_rounded,
                                        size: 14.sp,
                                        color: const Color(0xFF90929E),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 6.h),
                          // Price Sort Option
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedOrderBy = 'basePrice';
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
                                  color: selectedOrderBy == 'basePrice'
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
                                      "Rate",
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
                                        selectedOrderBy == 'basePrice' &&
                                                selectedOrder == 'desc'
                                            ? "High to Low"
                                            : "Low to High",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          fontWeight: FontWeight.w400,
                                          color: const Color(0xFF90929E),
                                          height: 1.1,
                                        ),
                                      ),
                                      SizedBox(width: 4.w),
                                      Icon(
                                        selectedOrderBy == 'basePrice' &&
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
                              height: 35.h,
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
                                        fontSize:isTablet ? 8.sp :  12.sp,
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
                                            ? "Newest to Oldest"
                                            : "Oldest to Newest",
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
                                        ? "Default (Newest First)"
                                        : selectedOrderBy == 'roomTypeName'
                                        ? "Name (${selectedOrder == 'asc' ? 'A-Z' : 'Z-A'})"
                                        : selectedOrderBy == 'basePrice'
                                        ? "Rate (${selectedOrder == 'asc' ? 'Low to High' : 'High to Low'})"
                                        : selectedOrderBy == 'squareFeet'
                                        ? "Capacity (${selectedOrder == 'asc' ? 'Low to High' : 'High to Low'})"
                                        : "Created Date (${selectedOrder == 'asc' ? 'Oldest to Newest' : 'Newest to Oldest'})",
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: true,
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
                                  _applySorting(selectedOrderBy, selectedOrder);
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
              'assets/images/room_type.png',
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
              'You haven’t created any room types yet. Add types to organize your rooms effectively',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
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

class RoomTypeModel {
  final int id;
  final String name;
  final bool status;
  final String? price;
  final int? adults;
  final int? children;
  final String description;
  final DateTime? date;
  final double? baseprice;

  RoomTypeModel({
    required this.id,
    required this.name,
    required this.status,
    this.price,
    this.adults,
    this.children,
    required this.description,
    this.date,
    this.baseprice,
  });
}
