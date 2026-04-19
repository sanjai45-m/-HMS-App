import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../../models/branch/branch_list_response_model.dart';
import '../../providers/branch/branch_list_provider.dart';
import '../../widgets/filterdropdown/filter_dropdown.dart';
import 'add_branch.dart';
import 'branch_details_screen.dart';

class BranchManagementScreen extends StatefulWidget {
  const BranchManagementScreen({super.key});

  @override
  State<BranchManagementScreen> createState() => _BranchManagementScreenState();
}

class _BranchManagementScreenState extends State<BranchManagementScreen> {
  String _selectedStatusFilter = "By Status";
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;
  final ScrollController _scrollController = ScrollController();
  String _currentStatusType = "all";
  String? _currentSortBy;
  bool? _isAscending;
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    _setupSearchListener();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<BranchListProvider>();
      provider.fetchBranchList(statusType: "all");
    });

    _scrollController.addListener(() {
      final provider = context.read<BranchListProvider>();
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 100) {
        final provider = context.read<BranchListProvider>();
        if (_currentStatusType == "active" &&
            !provider.isActiveLoading &&
            provider.hasMoreActive) {
          provider.fetchBranchList(statusType: "active", loadMore: true);
        } else if (_currentStatusType == "inactive" &&
            !provider.isInactiveLoading &&
            provider.hasMoreInactive) {
          provider.fetchBranchList(statusType: "inactive", loadMore: true);
        } else if (_currentStatusType == "all" &&
            !provider.isAllStatusLoading &&
            provider.hasMoreAllStatus) {
          provider.fetchBranchList(statusType: "all", loadMore: true);
        }
      }
    });
    _loadPermissions();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _setupSearchListener() {
    _searchController.addListener(() {
      if (_isSearching) {
        _debounceSearch();
      }
    });
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("branch");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }


  void _debounceSearch() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 600), () {
      final provider = context.read<BranchListProvider>();
      provider.fetchBranchList(
        statusType: _currentStatusType,
        searchTerm: _searchController.text.trim(),
      );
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
        final provider = context.read<BranchListProvider>();
        provider.fetchBranchList(statusType: "all");
      }
    });
  }


  Widget build(BuildContext context) {
    return
      PopScope(
        canPop: false,
        onPopInvoked: (didPop) async {
          if (!didPop) {
            await NavigationHelper.navigateToMasterControl(context);
          }
        },
        child: ResponsiveBuilder(
        builder: (context, sizingInfo) {
          return Consumer<BranchListProvider>(
            builder: (context, provider, _) {
              List<BranchItem> filteredBranch;

              switch (_currentStatusType) {
                case "active":
                  filteredBranch = provider.activeBranches;
                  break;
                case "inactive":
                  filteredBranch = provider.inactiveBranches;
                  break;
                default:
                  filteredBranch = provider.allStatusBranches;
              }
              final isTablet =
                  getDeviceType(MediaQuery.of(context).size) ==
                      DeviceScreenType.tablet;

              return Scaffold(
                appBar: PreferredSize(
                  preferredSize: Size.fromHeight(isTablet ? 120.h : 80.h),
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
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: ()=>NavigationHelper.navigateToMasterControl(context),
                          child: Image.asset(
                            'assets/images/green_back.png',
                            width: isTablet ? 20.w : 26.w,
                            height: isTablet ? 20.h : 26.h,
                            fit: BoxFit.contain,
                          ),
                        ),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            transitionBuilder: (child, animation) =>
                                FadeTransition(
                                  opacity: animation,
                                  child: child,
                                ),
                            child: _isSearching
                                ? Container(
                              key: const ValueKey('search'),
                              height: isTablet ? 26.h : 28.h,
                              margin: EdgeInsets.symmetric(
                                horizontal: 10.w,
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(
                                  8.r,
                                ),
                              ),
                              child: TextField(
                                controller: _searchController,
                                focusNode: _searchFocusNode,
                                autofocus: true,
                                cursorColor: Colors.white,
                                textAlign: TextAlign.start,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isTablet ? 8.sp : 14.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                                decoration: InputDecoration(
                                  hintText: "Search Branch...",
                                  hintStyle: TextStyle(
                                    color: Colors.white70,
                                    fontSize: isTablet ? 7.sp : 11.sp,
                                  ),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 8.h,
                                  ),
                                  suffixIcon: _searchController
                                      .text.isNotEmpty
                                      ? GestureDetector(
                                    onTap: _toggleSearch, // _toggleSearch handles clear and fetch
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                          bottom: 2.h),
                                      child: Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: isTablet ? 15 : 18,
                                      ),
                                    ),
                                  )
                                      : null,
                                ),
                              ),
                            )
                                : Text(
                              "Branch Management",
                              key: const ValueKey('title'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: isTablet ? 8.sp : 13.sp,
                              ),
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
                  ),
                ),
                backgroundColor: Color(0xFFF4F5F4),
                body: Stack(
                  children: [
                    RefreshIndicator(
                      onRefresh: () async {
                        provider.setAllStatusSorting(orderBy: "", order: "");
                        await provider.fetchBranchList(statusType: "all");
                      },
                      child: GestureDetector(
                        onTap: () {
                          if (_isSearching) {
                            _toggleSearch();
                          }
                          FocusScope.of(context).unfocus();
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: isTablet
                                    ? 5.h
                                    : 10.w,
                              ),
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
                                          "Manage all branch locations and their details",
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            color: Colors.black,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () async {
                                          final result = await showSortBySheet(
                                            context,
                                            currentSortBy: _currentSortBy,
                                            currentAscending: _isAscending,
                                            isFilterApplied:
                                            _currentSortBy != null,
                                          );

                                          if (result != null &&
                                              result['reset'] != true) {
                                            final sortBy =
                                                result['sortBy'] ?? "Branch Name";
                                            final ascending =
                                                result['ascending'] ?? true;

                                            setState(() {
                                              _currentSortBy = sortBy;
                                              _isAscending = ascending;
                                            });

                                            String orderBy =
                                            sortBy == "Branch Name"
                                                ? "branchName"
                                                : "createdDate";
                                            String order = ascending
                                                ? "asc"
                                                : "desc";

                                            final provider = context
                                                .read<BranchListProvider>();
                                            provider.setAllStatusSorting(
                                              orderBy: orderBy,
                                              order: order,
                                            );

                                            await provider.fetchBranchList(
                                              statusType: _currentStatusType,
                                            );
                                          } else if (result != null &&
                                              result['reset'] == true) {
                                            setState(() {
                                              _currentSortBy = null;
                                              _isAscending = null;
                                            });

                                            final provider = context
                                                .read<BranchListProvider>();
                                            provider.setAllStatusSorting(
                                              orderBy: "",
                                              order: "",
                                            );
                                            await provider.fetchBranchList(
                                              statusType: _currentStatusType,
                                            );
                                          }
                                        },
                                        child: Container(
                                          height: isTablet ? 20.h : 28.h,
                                          width: isTablet ? 20.w : 28.h,
                                          decoration: BoxDecoration(
                                            color: const Color(0xffF9F9F9),
                                            borderRadius: BorderRadius.circular(
                                              6.r,
                                            ),
                                            border: Border.all(
                                              color: _currentSortBy != null
                                                  ? const Color(0xFF75985E)
                                                  : const Color(0xffF4F4F6),
                                              width: 1.2,
                                            ),
                                          ),
                                          child: Center(
                                            child: Image.asset(
                                              "assets/images/sort1.png",
                                              height: isTablet ? 10.h : 14.h,
                                              width: isTablet ? 10.w : 14.w,
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 5.w),
                                    ],
                                  ),
                                  SizedBox(height: isTablet ? 8.h : 10.h),
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: isTablet ? 90.w : 110.w,
                                        height: isTablet ? 26.h : 40.h,
                                        child: FilterDropdown(
                                          isTablet: isTablet,
                                          items: const [
                                            "All",
                                            "Active",
                                            "Inactive",
                                          ],
                                          currentValue: _selectedStatusFilter,
                                          onChanged: (v) async {
                                            if (v == null) return;
                                            setState(() {
                                              _selectedStatusFilter = v;
                                              _currentStatusType = v
                                                  .toLowerCase();
                                            });

                                            final provider = context
                                                .read<BranchListProvider>();
                                            await provider.fetchBranchList(
                                              statusType: _currentStatusType,
                                            );
                                          },

                                          dropdownWidth:
                                          MediaQuery.of(context).size.width *
                                              (isTablet ? 0.25 : 0.35),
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
                                child: Builder(
                                  builder: (context) {
                                    final isLoading =
                                    _currentStatusType == "active"
                                        ? provider.isActiveLoading
                                        : _currentStatusType == "inactive"
                                        ? provider.isInactiveLoading
                                        : provider.isAllStatusLoading;

                                    if (isLoading && filteredBranch.isEmpty) {
                                      return const Center(
                                        child: CircularProgressIndicator(),
                                      );
                                    }

                                    if (provider.errorMessage != null &&
                                        filteredBranch.isEmpty) {
                                      return Center(
                                        child: Text(
                                          provider.errorMessage!,
                                          style: const TextStyle(
                                            color: Colors.red,
                                          ),
                                        ),
                                      );
                                    }

                                    if (!isLoading && filteredBranch.isEmpty) {
                                      return _emptyStateWidget("No Branch Found");
                                    }

                                    return ListView.separated(
                                      controller: _scrollController,
                                      padding: EdgeInsets.only(
                                        top: 5.h,
                                        bottom: 80.h,
                                      ),
                                      itemCount:
                                      filteredBranch.length +
                                          (provider.isAllStatusLoading ? 1 : 0),
                                      separatorBuilder: (_, __) =>
                                          SizedBox(height: 5.h),
                                      itemBuilder: (context, index) {
                                        if (index == filteredBranch.length) {
                                          return const Padding(
                                            padding: EdgeInsets.all(8.0),
                                            child: Center(
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            ),
                                          );
                                        }

                                        final item = filteredBranch[index];
                                        bool showDate = true;

                                        if (index > 0) {
                                          final prevItem =
                                          filteredBranch[index - 1];
                                          final prevDate = _parseDate(
                                            prevItem.createdDate,
                                          );
                                          final currentDate = _parseDate(
                                            item.createdDate,
                                          );

                                          if (prevDate != null &&
                                              currentDate != null &&
                                              prevDate.year == currentDate.year &&
                                              prevDate.month ==
                                                  currentDate.month &&
                                              prevDate.day == currentDate.day) {
                                            showDate = false;
                                          }
                                        }
                                        return buildBranchCard(
                                          context,
                                          item,
                                          showDate,
                                        );
                                      },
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
                            onPressed: () async {
                              final result = await pushFast(
                                context,
                                AddBranchScreen(),
                                ms: 100,
                              );
                              if (result == true) {
                                final provider = Provider.of<BranchListProvider>(
                                  context,
                                  listen: false,
                                );
                                provider.fetchBranchList(statusType: "all");
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF75985E),
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: isTablet
                                    ? 4.h
                                    : 8.h,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  'assets/images/add.png',
                                  width: isTablet ? 20.w : 18.w,
                                  height: isTablet ? 17.h : 18.h,

                                  fit: BoxFit.contain,
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  "Add Branch",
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

  Widget buildBranchCard(
      BuildContext context,
      BranchItem branch,
      bool showDate,
      ) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    Color getStatusBackground() => branch.branchIsActive
        ? const Color(0xFFE9F9E5)
        : const Color(0xFFFFE5E5);
    Color getStatusBorder() => branch.branchIsActive
        ? const Color(0xFFB7E5AF)
        : const Color(0xFFF2CDCD);
    Color getStatusText() => branch.branchIsActive
        ? const Color(0xFF2E7D32)
        : const Color(0xFFB3261E);

    final textTheme = Theme.of(context).textTheme;

    DateTime? date = _parseDate(branch.createdDate);

    String formattedDate(DateTime? date) {
      if (date == null) return "N/A";
      return '${date.day} ${_getMonthName(date.month)} ${date.year}';
    }

    return GestureDetector(
      onTap: () {
        pushFast(context, BranchDetailScreen(branchItem: branch,canEditAndDelete: _canCreate,), ms: 100);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showDate && date != null)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 5.h),
              child: Row(
                children: [
                  Image.asset(
                    "assets/images/date.png",
                    height: isTablet ? 12.h :15.h,
                    color: const Color(0xFF6B6E7B),
                    width: 15.w,
                  ),
                  SizedBox(width: 5.w),
                  Text(
                    formattedDate(date),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF6B6E7B),
                      fontSize: isTablet ? 6.sp : 12.sp,
                    ),
                  ),
                ],
              ),
            ),
          Container(
            width: 382.w,
            margin: EdgeInsets.only(bottom: 8.h),
            padding: EdgeInsets.all(isTablet ? 6.w : 10.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 25,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 2.h),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5.r),
                    child:
                    branch.hotelImageUrl != null &&
                        branch.hotelImageUrl!.isNotEmpty
                        ? Image.network(
                      branch.hotelImageUrl!,
                      width: isTablet ? 35.w :50.w,
                      height: isTablet ? 45.h :50.h,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Image.asset(
                        'assets/images/branch_hotel.png',
                        width:isTablet ? 35.w : 50.w,
                        height: isTablet ? 45.h :50.h,
                        fit: BoxFit.cover,
                      ),
                    )
                        : Image.asset(
                      'assets/images/branch_hotel.png',
                      width:isTablet ? 35.w : 50.w,
                      height:isTablet ? 45.h : 50.w,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              branch.branchName,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize:  isTablet ? 7.sp :13.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF000000),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isTablet ? 6.w : 10.w,
                              vertical: isTablet ? 1.h : 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: getStatusBackground(),
                              borderRadius: BorderRadius.circular(4.r),
                              border: Border.all(
                                color: getStatusBorder(),
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              branch.branchIsActive ? "Active" : "Inactive",
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: isTablet ? 6.sp : 10.sp,
                                fontWeight: FontWeight.w500,
                                color: getStatusText(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        "${branch.branchCode}  |  ${branch.roomCount} Rooms",
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6B6E7B),
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Row(
                        children: [
                          Image.asset(
                            'assets/images/adds.png',
                            width: isTablet ? 10.w : 16.w,
                            height: isTablet ? 10.h : 16.h,
                          ),
                          SizedBox(width: 4.w),
                          Expanded(
                            child: Text(
                              branch.address?.cityName.isNotEmpty == true
                                  ? branch.address!.cityName
                                  : "N/A",
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: isTablet ? 7.sp : 12.sp,
                                color: const Color(0xFF666666),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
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

  DateTime? _parseDate(String dateStr) {
    try {
      return DateTime.parse(dateStr);
    } catch (_) {
      return null;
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

  Widget _emptyStateWidget(String message) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/branch_empty.png',
              width: isTablet ? 150.w : 200.w,
              height: isTablet ? 180.h : 150.h,
            ),
            SizedBox(height: 3.h),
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
              'Add your first hotel branch to start managing rooms, employees, and performance reports across locations.',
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

  Future<Map<String, dynamic>?> showSortBySheet(
      BuildContext context, {
        String? currentSortBy,
        bool? currentAscending,
        bool isFilterApplied = false,
      }) async {
    String selectedSort = currentSortBy ?? 'Branch Name';
    bool isAscending = currentAscending ?? true;

    return await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            String getSortLabel(String title) {
              if (title == "Branch Name") {
                return isAscending ? "A to Z" : "Z to A";
              } else {
                return isAscending ? "Old to New" : "New to Old";
              }
            }

            Widget buildSortOption(String title) {
              final isTablet = ScreenUtil().screenWidth > 600;
              bool isSelected = selectedSort == title;
              return InkWell(
                onTap: () {
                  setState(() {
                    if (selectedSort == title) {
                      isAscending = !isAscending;
                    } else {
                      selectedSort = title;
                      isAscending = true;
                    }
                  });
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    vertical: 6.h,
                    horizontal: 12.w,
                  ),
                  decoration: BoxDecoration(
                    border: isSelected
                        ? Border.all(
                      color: const Color(0xff75985E),
                      width: isTablet ? 0.7.sp : 1.5.w,
                    )
                        : null,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.baseTextStyle().copyWith(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: Colors.black,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      if (isSelected)
                        Row(
                          children: [
                            Text(
                              getSortLabel(title),
                              style: AppTextStyles.baseTextStyle().copyWith(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                color: const Color(0xff90929E),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Icon(
                              isAscending
                                  ? Icons.arrow_upward
                                  : Icons.arrow_downward,
                              color: const Color(0xff75985E),
                              size: 15.sp,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            }

            final isTablet = ScreenUtil().screenWidth > 600;
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(10.r)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 10.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  "assets/images/sort1.png",
                                  height: isTablet ? 15.h : 20.h,
                                  width: isTablet ? 15.w : 20.w,
                                  fit: BoxFit.contain,
                                  color: Colors.black,
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  "Sort By",
                                  style: AppTextStyles.baseTextStyle().copyWith(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () =>
                                  Navigator.pop(context, {'reset': true}),
                              child: Image.asset(
                                'assets/images/close.png',
                                width: isTablet ? 15.w : 21.w,
                                height: isTablet ? 15.h : 21.h,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 18.h),
                        buildSortOption("Branch Name"),
                        buildSortOption("Created Date"),
                        SizedBox(height: 7.h),
                      ],
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 6,
                          offset: Offset(0, -2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Selected Sorting",
                                style: AppTextStyles.baseTextStyle().copyWith(
                                  color: Colors.grey,
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                "$selectedSort (${getSortLabel(selectedSort)})",
                                style: AppTextStyles.baseTextStyle().copyWith(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 12.w),
                        SizedBox(
                          height: isTablet ? 24.h : 34.h,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff75985E),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              elevation: 0,
                              padding: EdgeInsets.symmetric(
                                horizontal: isTablet ? 20.w : 30.w,
                              ),
                            ),
                            onPressed: () {

                                Navigator.pop(context, {
                                  'sortBy': selectedSort,
                                  'ascending': isAscending,
                                });

                            },
                            child: Text(
                               "Apply Filter",
                              style: AppTextStyles.baseTextStyle().copyWith(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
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
      },
    );
  }
}
