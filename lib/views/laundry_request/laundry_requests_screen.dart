import 'dart:async';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/laundry_request/laundry_request_card.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/widget/calendar_widget.dart';
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shimmer/shimmer.dart';

import '../../providers/laundry_request/laundry_request_list_provider.dart';
import 'add_laundry_request_screen.dart';
import 'laundry_request_model.dart';

class LaundryRequestsScreen extends StatefulWidget {
  const LaundryRequestsScreen({super.key});

  @override
  State<LaundryRequestsScreen> createState() => _LaundryRequestsScreenState();
}

class _LaundryRequestsScreenState extends State<LaundryRequestsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounceTimer;

  bool _isSearching = false;
  String? _selectedStatus = "By Status";
  LaundryRequestListProvider? _laundryProvider;

  @override
  void initState() {
    super.initState();
    _setupSearchListener();
    _setupScrollListener();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      _fetchLaundryRequests();
      _laundryProvider?.setSorting(orderBy: 'createdDate',order: 'desc');
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _laundryProvider = Provider.of<LaundryRequestListProvider>(
      context,
      listen: false,
    );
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
      final text = _searchController.text.trim();
      _debounceTimer?.cancel();

      if (text.isNotEmpty) {
        _debounceTimer = Timer(const Duration(milliseconds: 450), () {
          if (mounted) {
            // ✅ Clear any existing data and reset pagination
            // _laundryProvider?.reset();
            _laundryProvider?.setSearchQuery(text);
            _fetchLaundryRequests();
          }
        });
      } else {
        // When search is cleared, reset and fetch all
        _debounceTimer = Timer(const Duration(milliseconds: 100), () {
          if (mounted) {
            // _laundryProvider?.reset();
            _laundryProvider?.setSearchQuery('');
            _fetchLaundryRequests();
          }
        });
      }
    });
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
              _scrollController.position.maxScrollExtent &&
          !(_laundryProvider?.isLoadingMore ?? false) &&
          (_laundryProvider?.hasMore ?? false)) {
        _fetchLaundryRequests(loadMore: true);
      }
    });
  }

  Future<void> _fetchLaundryRequests({bool loadMore = false}) async {
    if (_laundryProvider == null) return;

    _laundryProvider?.setStatusFilter(_selectedStatus);

    if (!loadMore || _laundryProvider!.hasMore) {
      final success = await _laundryProvider!.fetchLaundryRequests(
        loadMore: loadMore,
      );

    }
  }

  void _toggleSearch() {
    setState(() => _isSearching = !_isSearching);

    if (_isSearching) {
      _searchFocusNode.requestFocus();
    } else {
      _searchController.clear();
      _searchFocusNode.unfocus();
      _laundryProvider?.setSearchQuery("");
      _fetchLaundryRequests();
    }
  }

  void _handleRequestUpdate(LaundryRequestModel updatedRequest) {
    _fetchLaundryRequests();
  }

  Future<void> _openAddLaundryRequest() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddLaundryRequestScreen()),
    );

    if (result == true && mounted) {
      _fetchLaundryRequests();
    }
  }

  Widget _buildShimmer(bool isTablet) {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(15.w, 10.h, 15.w, 90.h),
      physics: const BouncingScrollPhysics(),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.only(bottom: isTablet ? 12.h : 10.h),
          child: Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              width: isTablet ? 480.w : 382.w,
              height: isTablet ? 110.h : 106.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _emptyState(String message, bool isTablet) {
    return Padding(
      padding: EdgeInsets.only(top: 60.h, bottom: 180.h),
      child: Align(
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/laundry_request_empty.png',
              width: isTablet ? 150.w : 200.w,
              height: isTablet ? 150.h : 200.h,
              fit: BoxFit.contain,
            ),
            SizedBox(height: 5.h),
            SizedBox(
              width: 320.w,
              child: Column(
                children: [
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                      height: 1.5,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    'No laundry requests yet. Tap below to create your first one!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 11.sp,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
        NavigationHelper.navigateToMasterControl(context);
        }
      },
      child: Consumer<LaundryRequestListProvider>(
        builder: (context, provider, child) {
          return ResponsiveBuilder(
            builder: (context, sizing) {
              final bool isTablet =
                  sizing.deviceScreenType == DeviceScreenType.tablet;

              final TextStyle ddHint = TextStyle(
                fontSize: isTablet ? 8.sp : 13.sp,
                color: const Color(0xFF121319),
                height: isTablet ? 18 / 8 : 20 / 13,
                fontWeight: FontWeight.w400,
              );

              final TextStyle ddItem = TextStyle(
                fontSize: isTablet ? 8.sp : 13.sp,
                color: const Color(0xFF121319),
                fontWeight: FontWeight.w400,
                height: isTablet ? 18 / 8 : 20 / 13,
              );

              final bool hasActiveFilterOrSearch =
                  (_selectedStatus != null && _selectedStatus != "By Status") ||
                  _searchController.text.trim().isNotEmpty;

              final groupedRequests = provider.getGroupedRequests();
              final bool isEmpty = groupedRequests.isEmpty && !provider.isLoading;

              return Scaffold(
                backgroundColor: const Color(0xFFF4F5F4),
                resizeToAvoidBottomInset: false,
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
                          onTap: () {
                            if (_isSearching) {
                              _searchController.clear();
                              _laundryProvider?.reset();
                              _laundryProvider?.setSearchQuery('');
                              _fetchLaundryRequests();
                              _toggleSearch();
                            } else {
                              NavigationHelper.navigateToMasterControl(context);
                            }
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
                                FadeTransition(
                                  opacity: animation,
                                  child: child,
                                ),
                            child: _isSearching
                                ? Container(
                                    key: const ValueKey('search'),
                                    height: isTablet ? 24.h : 34.h,
                                    margin: EdgeInsets.symmetric(
                                      horizontal: 10.w,
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isTablet ? 16.w : 20.w,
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
                                        hintText: "Search Laundry Requests",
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
                                                onTap: () {
                                                  _searchController.clear();
                                                  _laundryProvider?.reset();
                                                  _laundryProvider
                                                      ?.setSearchQuery('');
                                                  _fetchLaundryRequests();
                                                },
                                                child: Padding(
                                                  padding: EdgeInsets.only(
                                                      bottom: 2.h),
                                                  child: Icon(
                                                    Icons.close,
                                                    color: Colors.white,
                                                    size: isTablet ? 10 : 18,
                                                  ),
                                                ),
                                              )
                                            : null,
                                      ),
                                    ),
                                  )
                                : Text(
                                    "Laundry Requests",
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
                            'assets/images/header_search.png',
                            width: isTablet ? 20.w : 26.w,
                            height: isTablet ? 20.h : 26.h,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                body: GestureDetector(
                  onTap: () {
                    if (_isSearching) {
                      _toggleSearch();
                      FocusScope.of(context).unfocus();
                    }
                  },
                  behavior: HitTestBehavior.translucent,
                  child: Stack(
                    children: [
                      RefreshIndicator(
                        onRefresh: () async {
                          provider.reset();
                          await _fetchLaundryRequests();
                        },
                        child: Column(
                          children: [
                            _buildFilterArea(ddHint, ddItem, isTablet, provider),
                            Expanded(
                              child: provider.isLoading && !provider.isLoadingMore
                                  ? _buildShimmer(isTablet)
                                  : isEmpty
                                  ? _emptyState(
                                      hasActiveFilterOrSearch
                                          ? "No matching laundry requests for the current search / filters."
                                          : "No Laundry Requests Found",
                                      isTablet,
                                    )
                                  : _buildRequestList(
                                      isTablet,
                                      groupedRequests,
                                      provider,
                                    ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: SafeArea(
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 20.h),
                            child: Center(
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(5.r),
                                  onTap: _openAddLaundryRequest,
                                  child: Ink(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 10.h,
                                      horizontal: 10.w,
                                    ),
                                    height: isTablet ? 35.h : 40.h,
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
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        CircleAvatar(
                                          radius: isTablet ? 7.r : 8.r,
                                          backgroundColor: Colors.white,
                                          child: Icon(
                                            Icons.add,
                                            size: isTablet ? 7.sp : 12.sp,
                                            color: const Color(0xFF75985E),
                                          ),
                                        ),
                                        SizedBox(width: 6.w),
                                        Text(
                                          "Add Laundry Request",
                                          style: TextStyle(
                                            fontSize: isTablet ? 7.sp : 11.sp,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.white,
                                            height: 1.0,
                                          ),
                                        ),
                                      ],
                                    ),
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
      ),
    );
  }

  Widget _buildFilterArea(
    TextStyle ddHint,
    TextStyle ddItem,
    bool isTablet,
    LaundryRequestListProvider provider,
  ) {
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
                  "View and manage all laundry requests, track their progress, and review totals.",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    color: const Color(0xFF303030),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              GestureDetector(
                onTap: _showSortBottomSheet,
                child: Container(
                  height: isTablet ? 20.h : 30.h,
                  width: isTablet ? 20.w : 30.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5.r),
                    border: Border.all(color: const Color(0xFFEDEDED)),
                  ),
                  padding: EdgeInsets.all(isTablet ? 3.w : 6.w),
                  child: Image.asset('assets/images/sort.png'),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              SizedBox(
                height: isTablet ? 28.h : 30.h,
                width: isTablet ? 90.w : 110.w,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton2<String>(
                    isExpanded: true,
                    value: _selectedStatus,
                    hint: Text("By Status", style: ddHint),
                    selectedItemBuilder: (context) {
                      return _statusOptions
                          .map(
                            (item) => Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                item,
                                overflow: TextOverflow.ellipsis,
                                style: ddItem,
                              ),
                            ),
                          )
                          .toList();
                    },
                    items: _statusOptions
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text(s, style: ddItem),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      setState(() => _selectedStatus = v);
                      _fetchLaundryRequests();
                    },
                    buttonStyleData: ButtonStyleData(
                      height: isTablet ? 28.h : 30.h,
                      width: isTablet ? 120.w : 140.w,
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9F9F9),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: const Color(0xFFE3E3E3),
                          width: 1,
                        ),
                      ),
                    ),
                    iconStyleData: IconStyleData(
                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: isTablet ? 14.sp : 18.sp,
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
              ),
              if (provider.isLoadingMore)
                Padding(
                  padding: EdgeInsets.only(left: 10.w),
                  child: SizedBox(
                    width: 20.w,
                    height: 20.h,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        const Color(0xFF75985E),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRequestList(
    bool isTablet,
    Map<String, List<LaundryRequestModel>> groupedRequests,
    LaundryRequestListProvider provider,
  ) {
    final entries = groupedRequests.entries.toList();

    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.fromLTRB(15.w, 10.h, 15.w, 90.h),
      itemCount: entries.length + (provider.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (provider.isLoadingMore && index == entries.length) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  const Color(0xFF75985E),
                ),
              ),
            ),
          );
        }

        final entry = entries[index];
        final dateKey = entry.key;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            calendarwidget(dateKey),
            SizedBox(height: 5.h),

            ...entry.value.map(
              (req) => LaundryRequestCard(
                request: req,
                margin: EdgeInsets.only(bottom: 10.h),
                onUpdated: _handleRequestUpdate,
              ),
            ),
          ],
        );
      },
    );
  }

  static const List<String> _statusOptions = <String>[
    'By Status',
    'Pending',
    'Delivered',
    'Posted to Bill',
  ];

  void _showSortBottomSheet() {
    final isTablet = MediaQuery.of(context).size.shortestSide >= 600;

    // Use the public getters instead of accessing private fields
    String? selectedOrderBy =
        _laundryProvider?.orderBy; // Changed from _orderBy
    String? selectedOrder = _laundryProvider?.order; // Changed from _order

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width,
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: -55.h,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22.5.r),
                      onTap: () => Navigator.pop(context),
                      child: Container(
                         width: isTablet ? 32.w : 45.w,
                         height: isTablet ? 32.h : 45.h,
                        decoration: const BoxDecoration(
                          color: Color(0xFF484640),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Icon(
                            Icons.close,
                            color: Colors.white,
                            size: isTablet ? 10.sp : 16.sp,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(13.r),
                          ),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 12.w : 18.w,
                          vertical: isTablet ? 8.h : 15.h,
                        ),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                       Image.asset(
                                         'assets/images/sort.png',
                                         width: isTablet ? 12.w : 18.w,
                                         height: isTablet ? 12.h : 18.h,
                                       ),
                                      SizedBox(width: 6.w),
                                      Text(
                                        "Sort By",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 14.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(6.r),
                                    onTap: () => Navigator.pop(context),
                                    child: Padding(
                                      padding: EdgeInsets.all(6.w),
                                      child: Icon(
                                        Icons.close,
                                        size: isTablet ? 14.w : 20.w,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: isTablet ? 8.h : 12.h),
                              _buildSortRow(
                                title: "Request Date",
                                field: "createdDate",
                                ascText: "Old to New",
                                descText: "New to Old",
                                selectedOrderBy: selectedOrderBy,
                                selectedOrder: selectedOrder,
                                isTablet: isTablet,
                                onChanged: (by, ord) {
                                  setModalState(() {
                                    selectedOrderBy = by;
                                    selectedOrder = ord;
                                  });
                                },
                              ),
                              SizedBox(height: isTablet ? 8.h : 12.h),
                              _buildSortRow(
                                title: "Room Number",
                                field: "roomNo",
                                ascText: "Low to High",
                                descText: "High to Low",
                                selectedOrderBy: selectedOrderBy,
                                selectedOrder: selectedOrder,
                                isTablet: isTablet,
                                onChanged: (by, ord) {
                                  setModalState(() {
                                    selectedOrderBy = by;
                                    selectedOrder = ord;
                                  });
                                },
                              ),
                              SizedBox(height: isTablet ? 14.h : 20.h),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.fromLTRB(
                          isTablet ? 12.w : 18.w,
                          isTablet ? 6.h : 10.h,
                          isTablet ? 12.w : 18.w,
                          isTablet ? 8.h : 12.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.zero,
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x22000000),
                              offset: Offset(0, -3),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Row(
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
                                SizedBox(height: isTablet ? 1.h : 3.h),
                                Row(
                                  children: [
                                    Text(
                                      selectedOrderBy == 'guestName'
                                          ? "Guest Name"
                                          : selectedOrderBy == 'createdDate'
                                          ? "Request Date"
                                          : selectedOrderBy == 'roomNo'
                                          ? "Room Number"
                                          : "None",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    if (selectedOrderBy != null)
                                      Text(
                                        selectedOrder == 'asc'
                                            ? (selectedOrderBy == 'guestName'
                                                  ? "A–Z"
                                                  : selectedOrderBy == 'createdDate'
                                                  ? "Old–New"
                                                  : "Low–High")
                                            : (selectedOrderBy == 'guestName'
                                                  ? "Z–A"
                                                  : selectedOrderBy == 'createdDate'
                                                  ? "New–Old"
                                                  : "High–Low"),
                                        style: TextStyle(
                                          fontSize: isTablet ? 7.sp : 12.sp,
                                          color: Colors.black.withOpacity(0.6),
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () {
                                _laundryProvider?.setSorting(
                                  orderBy: selectedOrderBy,
                                  order: selectedOrder,
                                );
                                _fetchLaundryRequests();
                                Navigator.pop(context);
                              },
                              child: Container(
                                height: isTablet ? 26.h : 34.h,
                                padding: EdgeInsets.symmetric(
                                  horizontal: isTablet ? 14.w : 20.w,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF75985E),
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  "Apply",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSortRow({
    required String title,
    required String field,
    required String ascText,
    required String descText,
    required String? selectedOrderBy,
    required String? selectedOrder,
    required bool isTablet,
    required void Function(String by, String ord) onChanged,
  }) {
    final isSelected = selectedOrderBy == field;
    final nextOrder = isSelected
        ? (selectedOrder == 'asc' ? 'desc' : 'asc')
        : 'asc';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8.r),
        onTap: () => onChanged(field, nextOrder),
        child: Ink(
          width: isTablet ? 320.w : 370.w,
          height: isTablet ? 30.h : 35.h,
          padding: EdgeInsets.only(left: 10.w, right: 8.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: isSelected ? const Color(0xFF75985E) : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: isTablet ? 7.sp : 12.sp,
                  color: const Color(0xFF121319),
                  fontWeight: FontWeight.w400,
                ),
              ),
              Row(
                children: [
                  Text(
                    isSelected
                        ? (selectedOrder == 'desc' ? descText : ascText)
                        : "",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF90929E),
                      height: 1.1,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  if (isSelected)
                    Icon(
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
    );
  }
}
