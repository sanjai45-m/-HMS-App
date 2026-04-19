import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shimmer/shimmer.dart';

class TemplateListViewScreen extends StatefulWidget {
  final String screenTitle;
  final String description;
  final String buttonText;
  final String emptyStateImage;
  final String emptyStateTitle;
  final String emptyStateDescription;
  final List<TemplateItemModel> items;
  final Function()? onAddButtonPressed;
  final Function(TemplateItemModel)? onItemTap;
  final Function(TemplateItemModel, String)? onMoreSelected;

  const TemplateListViewScreen({
    super.key,
    required this.screenTitle,
    required this.description,
    required this.buttonText,
    required this.emptyStateImage,
    required this.emptyStateTitle,
    required this.emptyStateDescription,
    required this.items,
    this.onAddButtonPressed,
    this.onItemTap,
    this.onMoreSelected,
  });

  @override
  State<TemplateListViewScreen> createState() => _TemplateListViewScreenState();
}

class _TemplateListViewScreenState extends State<TemplateListViewScreen> {
  String _selectedStatusFilter = "All Status";
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _setupSearchListener();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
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
      setState(() {});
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
        setState(() {});
      }
    });
  }

  Future<void> _navigateToCreateItem() async {
    if (_isSearching) {
      _searchFocusNode.unfocus();
    }
    if (widget.onAddButtonPressed != null) {
      widget.onAddButtonPressed!();
    }
  }

  void _onMoreSelected(TemplateItemModel item, String value) {
    if (widget.onMoreSelected != null) {
      widget.onMoreSelected!(item, value);
    }
  }

  List<TemplateItemModel> _getFilteredItems() {
    List<TemplateItemModel> filtered = List.from(widget.items);

    // Apply search filter
    if (_isSearching && _searchController.text.isNotEmpty) {
      final searchTerm = _searchController.text.toLowerCase();
      filtered = filtered
          .where(
            (item) =>
                item.name.toLowerCase().contains(searchTerm) ||
                item.category?.toLowerCase().contains(searchTerm) == true ||
                item.description?.toLowerCase().contains(searchTerm) == true ||
                (item.roomNumber?.toLowerCase().contains(searchTerm) == true),
          )
          .toList();
    }

    // Apply status filter
    if (_selectedStatusFilter == "Active") {
      filtered = filtered.where((item) => item.status).toList();
    } else if (_selectedStatusFilter == "Inactive") {
      filtered = filtered.where((item) => !item.status).toList();
    }

    // Sort by date in descending order (newest first)
    filtered.sort((a, b) {
      if (a.date == null && b.date == null) return 0;
      if (a.date == null) return 1;
      if (b.date == null) return -1;
      return b.date!.compareTo(a.date!);
    });
    return filtered;
  }

  void _applySorting(String? orderBy, String? order) {
    // Implement custom sorting logic in the parent widget
    setState(() {});
    Navigator.pop(context);
  }

  Widget _buildDefaultAppBar() {
    return Container(
      key: const ValueKey('defaultAppBar'),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              height: 30.h,
              width: 29.w,
              child: Image.asset('assets/images/green_back.png'),
            ),
          ),
          Expanded(
            child: Text(
              widget.screenTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          GestureDetector(
            onTap: _toggleSearch,
            child: Container(
              height: 30.h,
              width: 29.w,
              child: Image.asset('assets/images/search_image.png'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAppBar() {
    return Container(
      key: const ValueKey('searchAppBar'),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: _toggleSearch,
            child: Container(
              height: 30.h,
              width: 29.w,
              padding: const EdgeInsets.all(4.0),
              child: const Icon(Icons.arrow_back, color: Colors.white),
            ),
          ),
          Expanded(
            child: Container(
              height: 40.h,
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                autofocus: true,
                style: const TextStyle(color: Colors.black, fontSize: 14),
                cursorColor: Colors.black,
                decoration: InputDecoration(
                  fillColor: Colors.white,
                  filled: true,
                  hintText: "Search ${widget.screenTitle.toLowerCase()}...",
                  hintStyle: TextStyle(color: Colors.black),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 15.w,
                    vertical: 10.h,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: const BorderSide(color: Colors.white),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: const BorderSide(color: Colors.white),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: const BorderSide(
                      color: Colors.white,
                      width: 2.0,
                    ),
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: Colors.black,
                            size: 20,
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
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        final filteredItems = _getFilteredItems();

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
                transitionBuilder: (child, animation) =>
                    FadeTransition(opacity: animation, child: child),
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
                  setState(() {});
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    widget.description,
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: _showSortBottomSheet,
                                  child: Image.asset(
                                    "assets/images/filter_img.png",
                                    height: 36.h,
                                    width: 36.w,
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
                                    currentValue: _selectedStatusFilter,
                                    onChanged: (val) {
                                      setState(
                                        () => _selectedStatusFilter = val,
                                      );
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
                          child: Builder(
                            builder: (context) {
                              if (filteredItems.isEmpty && _isSearching) {
                                return _emptyStateWidget(
                                  "No ${widget.screenTitle.toLowerCase()} found for '${_searchController.text}'",
                                );
                              }

                              if (filteredItems.isEmpty) {
                                return _emptyStateWidget(
                                  widget.emptyStateTitle,
                                );
                              }

                              return ListView.separated(
                                padding: EdgeInsets.only(
                                  top: 2.h,
                                  bottom: 80.h,
                                ),
                                itemCount: filteredItems.length,
                                separatorBuilder: (_, __) =>
                                    SizedBox(height: isTablet ? 5.h : 5.h),
                                itemBuilder: (context, index) {
                                  final item = filteredItems[index];
                                  bool showDate = true;
                                  if (index > 0) {
                                    final prevItem = filteredItems[index - 1];
                                    if (item.date != null &&
                                        prevItem.date != null &&
                                        item.date!.year ==
                                            prevItem.date!.year &&
                                        item.date!.month ==
                                            prevItem.date!.month &&
                                        item.date!.day == prevItem.date!.day) {
                                      showDate = false;
                                    }
                                  }

                                  return GestureDetector(
                                    onTap: () {
                                      if (widget.onItemTap != null) {
                                        widget.onItemTap!(item);
                                      }
                                    },
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (showDate && item.date != null)
                                          Padding(
                                            padding: EdgeInsets.symmetric(
                                              vertical: 5.h,
                                            ),
                                            child: Row(
                                              children: [
                                                Image.asset(
                                                  "assets/images/date.png",
                                                  height: 15.h,
                                                  color: Color(0xFF6B6E7B),
                                                  width: 15.w,
                                                ),
                                                SizedBox(width: 5.w),
                                                Text(
                                                  '${item.date!.day}/${item.date!.month}/${item.date!.year}',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFF6B6E7B),
                                                    fontSize: 12.sp,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        Container(
                                          padding: EdgeInsets.all(
                                            isTablet ? 8.w : 12.w,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              5.r,
                                            ),
                                            border: Border.all(
                                              color: const Color(0xFFF4F4F6),
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.grey.withOpacity(
                                                  0.1,
                                                ),
                                                spreadRadius: 1,
                                                blurRadius: 3,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                height: isTablet ? 30.r : 36.r,
                                                width: isTablet ? 30.r : 36.r,
                                                decoration: BoxDecoration(
                                                  color: const Color(
                                                    0xFFF1FFF2,
                                                  ),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Icon(
                                                  item.icon ??
                                                      Icons.emoji_objects,
                                                  color: const Color(
                                                    0xFF75985E,
                                                  ),
                                                  size: isTablet
                                                      ? 14.sp
                                                      : 18.sp,
                                                ),
                                              ),
                                              SizedBox(width: 12.w),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      item.name,
                                                      style: TextStyle(
                                                        fontSize: isTablet
                                                            ? 8.sp
                                                            : 12.sp,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                    SizedBox(height: 2.h),
                                                    if (item.roomNumber != null)
                                                      Row(
                                                        children: [
                                                          Container(
                                                            padding:
                                                                EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      5.w,
                                                                  vertical: 2.h,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    5.r,
                                                                  ),
                                                              color:
                                                                  const Color(
                                                                    0xFFB6BBD0,
                                                                  ),
                                                            ),
                                                            child: Text(
                                                              item.roomNumber!,
                                                              style: TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize:
                                                                    isTablet
                                                                    ? 8.sp
                                                                    : 11.sp,
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    if (item.category != null)
                                                      Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                              top: 4.h,
                                                            ),
                                                        child: Text(
                                                          item.category!,
                                                          style: TextStyle(
                                                            fontSize: isTablet
                                                                ? 7.sp
                                                                : 10.sp,
                                                            color: const Color(
                                                              0xFF6B6E7B,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    if (item.description !=
                                                        null)
                                                      Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                              top: 4.h,
                                                            ),
                                                        child: Text(
                                                          item.description!,
                                                          style: TextStyle(
                                                            fontSize: isTablet
                                                                ? 7.sp
                                                                : 10.sp,
                                                            color: const Color(
                                                              0xFF6B6E7B,
                                                            ),
                                                          ),
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 7.w,
                                                  vertical: isTablet
                                                      ? 2.h
                                                      : 2.h,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: item.status
                                                      ? const Color(0xFFE6F5E3)
                                                      : const Color(0xFFFDE9E9),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        5.r,
                                                      ),
                                                  border: Border.all(
                                                    color: item.status
                                                        ? const Color(
                                                            0xFFB4DDB8,
                                                          )
                                                        : const Color(
                                                            0xFFF4C5C5,
                                                          ),
                                                  ),
                                                ),
                                                child: Text(
                                                  item.status
                                                      ? "Active"
                                                      : "Inactive",
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 9.sp,
                                                    color: item.status
                                                        ? const Color(
                                                            0xFF1E8D44,
                                                          )
                                                        : const Color(
                                                            0xFFD92D20,
                                                          ),
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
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
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.only(bottom: 30.h),
                  child: ElevatedButton(
                    onPressed: _navigateToCreateItem,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF75985E),
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 8.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: isTablet ? 10.r : 8.r,
                          child: Icon(
                            Icons.add,
                            color: Color(0xFF75985E),
                            size: isTablet ? 12.sp : 12.sp,
                          ),
                          backgroundColor: Colors.white,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          widget.buttonText,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isTablet ? 10.sp : 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterDropdown({
    required List<String> items,
    required String currentValue,
    required Function(String) onChanged,
    required bool isTablet,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color(0xFFD0D5DD)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: DropdownButton<String>(
        value: currentValue,
        isExpanded: true,
        underline: const SizedBox(),
        icon: Icon(Icons.arrow_drop_down, size: isTablet ? 16.sp : 20.sp),
        items: items.map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(
              value,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: const Color(0xFF667085),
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
    );
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        String? selectedOrderBy;
        String? selectedOrder;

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
                      width: 45.w,
                      height: 45.h,
                      decoration: const BoxDecoration(
                        color: Color(0xFF484640),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 16.sp,
                          weight: 700,
                        ),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Container(
                    width: 402.w,
                    height: 250.h,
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
                                    width: 18.w,
                                    height: 18.h,
                                    fit: BoxFit.contain,
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    "Sort By",
                                    style: TextStyle(
                                      fontSize: 14.sp,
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
                          SizedBox(height: 26.h),
                          // Name Sort Option
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedOrderBy = 'name';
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
                                  color: selectedOrderBy == 'name'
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
                                        fontSize: 12.sp,
                                        color: const Color(0xFF121319),
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        selectedOrderBy == 'name' &&
                                                selectedOrder == 'desc'
                                            ? "Z to A"
                                            : "A to Z",
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w400,
                                          color: const Color(0xFF90929E),
                                          height: 1.1,
                                        ),
                                      ),
                                      SizedBox(width: 4.w),
                                      Icon(
                                        selectedOrderBy == 'name' &&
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
                          SizedBox(height: 10.h),
                          // Date Sort Option
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedOrderBy = 'date';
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
                                  color: selectedOrderBy == 'date'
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
                                        fontSize: 12.sp,
                                        color: const Color(0xFF121319),
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Icon(
                                        selectedOrderBy == 'date' &&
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
                                      fontSize: 12.sp,
                                      color: const Color(0xFF90929E),
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  Text(
                                    selectedOrderBy == null
                                        ? "None"
                                        : selectedOrderBy == 'name'
                                        ? "Name ${selectedOrder == 'asc' ? 'A-Z' : 'Z-A'}"
                                        : "Date ${selectedOrder == 'asc' ? 'Oldest to Newest' : 'Newest to Oldest'}",
                                    style: TextStyle(
                                      fontSize: 12.sp,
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
                                  width: 105.w,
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
                                        fontSize: 12.sp,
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
              widget.emptyStateImage,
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
              widget.emptyStateDescription,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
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

class TemplateItemModel {
  final int id;
  final String name;
  final String? category;
  final String? roomNumber;
  final bool status;
  final String? description;
  final DateTime? date;
  final IconData? icon;

  TemplateItemModel({
    required this.id,
    required this.name,
    this.category,
    this.roomNumber,
    required this.status,
    this.description,
    this.date,
    this.icon,
  });
}
