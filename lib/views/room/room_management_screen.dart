import 'dart:async';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/room/room_management_detail_screen.dart';
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../providers/room/room_provider.dart';
import '../../widgets/room/room_card.dart';
import '../menu/menu_screen.dart';
import 'new_room_screen.dart';

class RoomManagementScreen extends StatefulWidget {
  const RoomManagementScreen({super.key});

  @override
  State<RoomManagementScreen> createState() => _RoomManagementScreenState();
}

class _RoomManagementScreenState extends State<RoomManagementScreen> {
  String _selectedStatus = "By Status";
  String _selectedType = "All Types";
  bool _showSearch = false;
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
      _applyFilters();
      _clearSearch();
    });
    _loadPermissions();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("rooms");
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
    final provider = Provider.of<RoomProvider>(context, listen: false);
    provider.fetchRooms(context: context);
  }

  void _applyFilters() {
    final provider = Provider.of<RoomProvider>(context, listen: false);

    bool? statusFilter;
    if (_selectedStatus == "Active") {
      statusFilter = true;
    } else if (_selectedStatus == "Inactive") {
      statusFilter = false;
    } else if (_selectedStatus == "By Status") {
      statusFilter = null;
    }

    int? roomTypeId;
    if (_selectedType != "All Types" &&
        !provider.availableRoomTypes.contains(_selectedType)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          _selectedType = "All Types";
        });
      });
    }
    provider.setStatusFilter(statusFilter);
    provider.setRoomTypeFilter(roomTypeId);
    provider.fetchRooms();
  }

  void _handleSearch(String term) {
    final provider = Provider.of<RoomProvider>(context, listen: false);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      provider.setSearchTerm(term);
      provider.fetchRooms(context: context);
    });
  }

  void _clearSearch() {
    setState(() {
      _showSearch = false;
      _searchController.clear();
    });
    final provider = Provider.of<RoomProvider>(context, listen: false);
    provider.setSearchTerm('');
    provider.fetchRooms(context: context);
  }

  void _showSortBottomSheet(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final provider = Provider.of<RoomProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (modalContext) {
        return SafeArea(
          top: false,
          child: Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: isTablet ? -35.h : -55.h,
                child: GestureDetector(
                  onTap: () => Navigator.pop(modalContext),
                  child: Container(
                    width: isTablet ? 30.w : 45.w,
                    height: isTablet ? 30.h : 45.h,
                    decoration: const BoxDecoration(
                      color: Color(0xFF484640),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: isTablet ? 12.sp : 18.sp,
                    ),
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 15.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(14.r),
                  ),
                ),
                child: StatefulBuilder(
                  builder: (context, setModalState) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/sort.png',
                              width: isTablet ? 13.w : 18.w,
                              height: isTablet ? 13.h : 18.h,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              "Sort By",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => Navigator.pop(modalContext),
                              child: Icon(
                                Icons.close,
                                size: isTablet ? 12.sp : 20.w,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20.h),
                        _buildSortOption(
                          setModalState,
                          provider: provider,
                          field: "Room Number",
                          value: "roomNumber",
                        ),
                        _buildSortOption(
                          setModalState,
                          provider: provider,
                          field: "Room Type",
                          value: "roomTypeName",
                        ),
                        _buildSortOption(
                          setModalState,
                          provider: provider,
                          field: "Created Date",
                          value: "createdDate",
                        ),

                        SizedBox(height: 12.h),
                        Divider(height: 1.h, color: Colors.grey.shade300),
                        SizedBox(height: 10.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Selected Sorting",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: const Color(0xFF90929E),
                                    ),
                                  ),
                                  Text(
                                    _getSelectedSortText(provider),
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                provider.fetchRooms();
                                Navigator.pop(modalContext);
                              },
                              child: Container(
                                width: isTablet ? 65.w : 70.w,
                                height: isTablet ? 25.h : 30.h,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF75985E),
                                  borderRadius: BorderRadius.circular(5.r),
                                ),
                                alignment: Alignment.center,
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
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSortOption(
      StateSetter setModalState, {
        required RoomProvider provider,
        required String field,
        required String value,
      }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final isSelected = provider.orderBy == value;
    String? displayOrder;

    if (value == "roomNumber" || value == "roomTypeName") {
      displayOrder = provider.order == 'desc' ? "Z to A" : "A to Z";
    } else if (value == "createdDate") {
      displayOrder = provider.order == 'desc' ? "Newest First" : "Oldest First";
    } else if (value == "basePrice") {
      displayOrder = provider.order == 'desc' ? "High to Low" : "Low to High";
    }

    return GestureDetector(
      onTap: () {
        setModalState(() {
          if (isSelected) {
            final newOrder = provider.order == 'asc' ? 'desc' : 'asc';
            provider.setSorting(orderBy: value, order: newOrder);
          } else {
            provider.setSorting(orderBy: value, order: 'asc');
          }
        });
      },
      child: Container(
        height: isTablet ? 29.h : 34.h,
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected ? const Color(0xFF75985E) : Colors.transparent,
            width: 1.3,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              field,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: isSelected ? Colors.black : const Color(0xFF6B6B6B),
              ),
            ),
            if (isSelected)
              Row(
                children: [
                  Text(
                    displayOrder ?? "",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      color: const Color(0xFF90929E),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    provider.order == 'desc'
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
    );
  }

  String _getSelectedSortText(RoomProvider provider) {
    if (provider.orderBy == null) return "None";

    switch (provider.orderBy) {
      case 'roomNumber':
        return provider.order == 'asc'
            ? 'Room Number (A to Z)'
            : 'Room Number (Z to A)';
      case 'roomType':
        return provider.order == 'asc'
            ? 'Room Type (A to Z)'
            : 'Room Type (Z to A)';
      case 'createdDate':
        return provider.order == 'asc'
            ? 'Created Date (Oldest First)'
            : 'Created Date (Newest First)';
      case 'rate':
        return provider.order == 'asc'
            ? 'Rate (Low to High)'
            : 'Rate (High to Low)';
      default:
        return "None";
    }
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
      child: Consumer<RoomProvider>(
        builder: (context, provider, child) {
          return ResponsiveBuilder(
            builder: (context, sizingInfo) {
              return Scaffold(
                backgroundColor: const Color(0xFFF4F5F4),
                resizeToAvoidBottomInset: false,
                appBar: PreferredSize(
                  preferredSize: Size.fromHeight(
                    sizingInfo.deviceScreenType == DeviceScreenType.tablet ? 120.h : 80.h,
                  ),
                  child: _buildAppBar(provider),
                ),
                body: SafeArea(
                  child: Stack(
                    children: [
                      Column(
                        children: [
                          _buildTopFilterSection(provider),
                          _buildRoomList(provider),
                        ],
                      ),
                      if (_canCreate)
                      Positioned(
                        bottom: 30.h,
                        left: 0,
                        right: 0,
                        child: Center(child: _buildAddButton(provider)),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildAppBar(RoomProvider provider) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {

                NavigationHelper.navigateToMasterControl(context);

            },
            child: Image.asset(
              'assets/images/white_back_button.png',
              width: isTablet ? 20.w : 26.w,
              height: isTablet ? 20.h : 26.h,
              fit: BoxFit.contain,
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) =>
                  FadeTransition(opacity: animation, child: child),
              child: _showSearch
                  ? _buildSearchBar(provider)
                  : Text(
                      "Room Management",
                      key: const ValueKey('title'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: isTablet ? 8.sp : 14.sp,
                      ),
                    ),
            ),
          ),
          GestureDetector(
            onTap: () {
              if (_showSearch) {
                _clearSearch();
              } else {
                setState(() => _showSearch = true);
              }
            },
            child: Image.asset(
              'assets/images/header_search.png',
              width: isTablet ? 20.w : 26.w,
              height: isTablet ? 20.h : 26.h,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(RoomProvider provider) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      key: const ValueKey('search'),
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
          hintText: "Search by room name or number...",
          hintStyle: TextStyle(
            color: Colors.white70,
            fontSize: isTablet ? 8.sp : 13.sp,
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          suffixIcon: _searchController.text.isNotEmpty
              ? GestureDetector(
                  onTap: _clearSearch,
                  child: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: isTablet ? 10.sp : 18,
                  ),
                )
              : null,
        ),
        onChanged: (value) {
          _handleSearch(value);
        },
        onSubmitted: (value) {
          _handleSearch(value);
        },
      ),
    );
  }

  Widget _buildTopFilterSection(RoomProvider provider) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(15.w, 12.h, 15.w, 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "Manage individual rooms, generate QR codes, and handle guest services.",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    color: const Color(0xFF303030),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              SizedBox(width: 2.w,),
              GestureDetector(
                onTap: () => _showSortBottomSheet(context),
                child: Container(
                  height: isTablet ? 20.h : 30.h,
                  width: isTablet ? 20.w : 34.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5.r),
                    border: Border.all(color: const Color(0xFFEDEDED)),
                  ),
                  padding: EdgeInsets.all(isTablet ? 4.w : 6.w),
                  child: Image.asset('assets/images/sort.png'),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              // _buildDropdownType(provider),
              SizedBox(width: 4.w),
              _buildDropdownStatus(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownStatus() {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return DropdownButtonHideUnderline(
    child: DropdownButton2<String>(
      isExpanded: true,
      value: _selectedStatus,
      items: [
        DropdownMenuItem(
          value: "By Status",
          child: Text(
            "By Status",
            style: TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: isTablet ? 7.sp :13.0,
              height: 20 / 13,
              color: const Color(0xFF303030),
              letterSpacing: 0,
            ),
          ),
        ),
        DropdownMenuItem(
          value: "Active",
          child: Text(
            "Active",
            style: TextStyle(
              fontWeight: FontWeight.w400,
              fontSize:isTablet ? 7.sp : 13.0,
              height: 20 / 13,
              color: const Color(0xFF303030),
              letterSpacing: 0,
            ),
          ),
        ),
        DropdownMenuItem(
          value: "Inactive",
          child: Text(
            "Inactive",
            style: TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: isTablet ? 7.sp :13.0,
              height: 20 / 13,
              color: const Color(0xFF303030),
              letterSpacing: 0,
            ),
          ),
        ),
      ],
      onChanged: (v) {
        if (v != null) {
          setState(() {
            _selectedStatus = v;
          });
          _applyFilters();
        }
      },
      buttonStyleData: ButtonStyleData(
        height: 30.h,
        width: 98.w,
        padding: EdgeInsets.fromLTRB(8.w, 5.h, 8.w, 5.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5.r),
          border: Border.all(color: const Color(0xFFF4F4F6), width: 1),
        ),
      ),
      iconStyleData: IconStyleData(
        icon:Icon(
          Icons.keyboard_arrow_down_rounded,
          color: Color(0xFF45474C),
        ),
        iconSize:isTablet ? 10.sp : 16.sp,
      ),
      dropdownStyleData: DropdownStyleData(
        maxHeight: 150.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5.r),
          color: Colors.white,
          border: Border.all(color: const Color(0xFFF4F4F6), width: 1),
        ),
      ),
    ),
  );}

  Widget _buildRoomList(RoomProvider provider) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    if (provider.isLoading && provider.roomList.isEmpty) {
      return Expanded(child: _buildLoadingWidget());
    }

    if (provider.roomList.isEmpty) {
      final hasSearchTerm = provider.searchTerm?.isNotEmpty ?? false;
      return Expanded(
        child: _emptyStateWidget(
          hasSearchTerm
              ? "No rooms found for '${provider.searchTerm}'"
              : "No Rooms Added Yet",
          hasSearchTerm
              ? "Try adjusting your search terms or filters to find what you're looking for."
              : "You haven't added any rooms yet. Create room entries to manage bookings efficiently.",
        ),
      );
    }

    return Expanded(
      child: NotificationListener<ScrollNotification>(
        onNotification: (scrollNotification) {
          if (scrollNotification is ScrollEndNotification &&
              provider.hasMore &&
              !provider.isLoading) {
            final metrics = scrollNotification.metrics;
            if (metrics.pixels >= metrics.maxScrollExtent - 50) {
              provider.fetchRooms(loadMore: true);
            }
          }
          return false;
        },
        child: ListView.builder(
          padding: EdgeInsets.fromLTRB(15.w, 10.h, 15.w, 90.h),
          itemCount: provider.roomList.length + (provider.hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index >= provider.roomList.length) {
              return _buildLoadingMoreWidget();
            }

            final room = provider.roomList[index];
            bool showDateHeader = true;
            if (index > 0) {
              final previousRoom = provider.roomList[index - 1];
              showDateHeader = _formatDate(room.createdDate) != _formatDate(previousRoom.createdDate);
            }

            return GestureDetector(
              onTap: () {
                pushFast(context, RoomManagementDetailScreen(roomData: room,canEditAndDelete: _canCreate,), ms: 100);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showDateHeader)
                    Padding(
                      padding: EdgeInsets.only(bottom: 4.h, top: 8.h),
                      child: Row(
                        children: [
                          Image.asset(
                            'assets/images/calender.png',
                            width: isTablet ? 11.w : 14.w,
                            height: isTablet ? 11.h : 14.h,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            _formatDate(room.createdDate),
                            style: TextStyle(
                              fontSize: isTablet ? 7.sp : 11.sp,
                              color: const Color(0xFF444444),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  RoomCard(
                    roomName: room.roomName,
                    roomNumber: room.roomNumber,
                    status: room.status,
                    description: room.description,
                    createdOn: _formatDate(room.createdDate),
                    imagePath: room.roomTypeDetails.images.isNotEmpty
                        ? room.roomTypeDetails.images.first.imagePath : '',
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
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

  Widget _buildLoadingWidget() =>
      const Center(child: CircularProgressIndicator());

  Widget _buildLoadingMoreWidget() => const Padding(
    padding: EdgeInsets.symmetric(vertical: 16.0),
    child: Center(child: CircularProgressIndicator()),
  );

  Widget _buildAddButton(RoomProvider provider) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final bool hasRooms = provider.roomList.isNotEmpty;
    return GestureDetector(
      onTap: () {
        pushFast(context, NewRoomScreen(), ms: 100);
      },
      child: Container(
        width: hasRooms
            ? (isTablet ? 100.w : 155.w)
            : (isTablet ? 110.w : 120.w),
        height: isTablet ? 30.h : 35.h,
        decoration: BoxDecoration(
          color: const Color(0xFF75985E),
          borderRadius: BorderRadius.circular(5.r),
          boxShadow: [
            BoxShadow(
              color: const Color(0x9575985E),
              blurRadius: 30,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/add_round.png',
              width: isTablet ? 10.w : 20.w,
              height: isTablet ? 10.h : 20.h,
            ),
            SizedBox(width: 5.w),
            Text(
              hasRooms ? "Add New Room" : "Add Room",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w400,
                fontSize: isTablet ? 8.sp : 12.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyStateWidget(String title, String description) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return IgnorePointer(
      ignoring: true,
      child: Padding(
        padding: EdgeInsets.only(top: 60.h, bottom: 180.h),
        child: Align(
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/emptyroom.png',
                width: isTablet ? 200.sp :200.w,
                height: isTablet ? 190.sp :200.h,
                fit: BoxFit.contain,
              ),
              SizedBox(height: 5.h),
              SizedBox(
                width: 346.w,
                child: Column(
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp :12.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                        height: 1.5,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      description,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp :11.sp,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.3,
                        height: 1.4,
                        color: const Color(0xff606A77),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
