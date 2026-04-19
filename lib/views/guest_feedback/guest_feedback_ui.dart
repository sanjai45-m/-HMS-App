import 'dart:async';
import 'dart:math';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shimmer/shimmer.dart';

import '../../models/reviews/review_model.dart';
import '../../providers/review/review_provider.dart';
import '../../providers/room_type/room_type_provider.dart';

class GuestFeedbackScreen extends StatefulWidget {
  const GuestFeedbackScreen({super.key});

  @override
  State<GuestFeedbackScreen> createState() => _GuestFeedbackScreenState();
}

class _GuestFeedbackScreenState extends State<GuestFeedbackScreen> {
  String _selectedStatusFilter = "By Rating";
  String _selectedRoomTypeFilter = "By RoomType";
  bool _isSearching = false;
  Random random = Random();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _setupSearchListener();
    _loadInitialData();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    final reviewProvider = Provider.of<ReviewProvider>(context, listen: false);
    final roomTypeProvider = Provider.of<RoomTypeWithPaginationProvider>(
      context,
      listen: false,
    );
    await reviewProvider.fetchReviews();
    await Future.wait([
      reviewProvider.fetchReviews(),
      roomTypeProvider.fetchRoomTypesForFilter(context),
    ]);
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
      final reviewProvider = Provider.of<ReviewProvider>(
        context,
        listen: false,
      );
      reviewProvider.setSearchTerm(_searchController.text);
      reviewProvider.fetchReviews();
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
        final reviewProvider = Provider.of<ReviewProvider>(
          context,
          listen: false,
        );
        reviewProvider.setSearchTerm('');
        reviewProvider.fetchReviews();
      }
    });
  }

  List<String> _getUniqueSentiments() {
    final sentiments = <String>{'All Sentiments'};
    final reviewProvider = Provider.of<ReviewProvider>(context, listen: false);
    for (final feedback in reviewProvider.feedbackList) {
      if (feedback.sentiment.isNotEmpty) {
        sentiments.add(feedback.sentiment);
      }
    }
    return sentiments.toList();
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
            onTap: () => Navigator.of(context).pop(),
            child: Image.asset(
              'assets/images/white_back_button.png',
              width: isTablet ? 20.w : 26.w,
              height: isTablet ? 20.h : 26.h,
              fit: BoxFit.contain,
            ),
          ),
          Expanded(
            child: Text(
              "Guest Feedback",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: isTablet ? 8.sp : 13.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          GestureDetector(
            onTap: _toggleSearch,
            child: Image.asset(
              'assets/images/header_search.png',
              width: isTablet ? 20.w : 26.w,
              height: isTablet ? 20.h : 26.h,
              fit: BoxFit.contain,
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
            child: Icon(
              Icons.arrow_back,
              color: Colors.white,
              size: isTablet ? 20 : 24,
            ),
          ),
          Expanded(
            child: Container(
              height: isTablet ? 26.h : 28.h,
              margin: EdgeInsets.symmetric(horizontal: 10.w),
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8.r),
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
                  hintText: "Search feedback...",
                  hintStyle: TextStyle(
                    color: Colors.white70,
                    fontSize: isTablet ? 7.sp : 11.sp,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 8.h),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? GestureDetector(
                          onTap: () => _searchController.clear(),
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 2.h),
                            child: Icon(
                              Icons.close,
                              color: Colors.white,
                              size: isTablet ? 14 : 18,
                            ),
                          ),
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

        return Scaffold(
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(120.h),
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
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) =>
                    FadeTransition(opacity: animation, child: child),
                child: _isSearching
                    ? _buildSearchAppBar()
                    : _buildDefaultAppBar(),
              ),
            ),
          ),
          backgroundColor: const Color(0xFFF4F5F4),
          body: Consumer<ReviewProvider>(
            builder: (context, reviewProvider, child) {
              final filteredFeedback = reviewProvider.feedbackList;

              return Stack(
                children: [
                  RefreshIndicator(
                    onRefresh: () async {
                      await reviewProvider.refreshReviews();
                    },
                    child: GestureDetector(
                      onTap: () => FocusScope.of(context).unfocus(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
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
                                        "View and manage guest reviews collected during checkout.",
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
                                      width: isTablet ? 85.w : 110.w,
                                      child: SizedBox(
                                        height: isTablet ? 25.h : 30.h,
                                        child: _buildFilterDropdown(
                                          items: reviewProvider
                                              .getUniqueRatings(),
                                          currentValue: _selectedStatusFilter,
                                          onChanged: (val) {
                                            setState(
                                              () => _selectedStatusFilter = val,
                                            );
                                            reviewProvider.setRatingFilter(val);
                                            reviewProvider.fetchReviews();
                                          },
                                          isTablet: isTablet,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 5.w),
                                    // Consumer<RoomTypeWithPaginationProvider>(
                                    //   builder: (context, roomTypeProvider, child) {
                                    //     List<String> roomTypeOptions = [
                                    //       "By RoomType",
                                    //     ];
                                    //     roomTypeOptions.addAll(
                                    //       roomTypeProvider.roomTypes
                                    //           .map((e) => e.roomTypeName)
                                    //           .toList(),
                                    //     );
                                    //
                                    //     return SizedBox(
                                    //       width: isTablet ? 100.w : 130.w,
                                    //       child: SizedBox(
                                    //         height: isTablet ? 25.h : 30.h,
                                    //         child: _buildFilterDropdown(
                                    //           items:
                                    //               roomTypeOptions, // Dynamic list from API
                                    //           currentValue:
                                    //               _selectedRoomTypeFilter,
                                    //           onChanged: (val) {
                                    //             setState(
                                    //               () =>
                                    //                   _selectedRoomTypeFilter =
                                    //                       val,
                                    //             );
                                    //             reviewProvider
                                    //                 .setRoomTypeFilter(val);
                                    //             reviewProvider.fetchReviews();
                                    //           },
                                    //           isTablet: isTablet,
                                    //         ),
                                    //       ),
                                    //     );
                                    //   },
                                    // ),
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
                                  if (reviewProvider.isLoading &&
                                      filteredFeedback.isEmpty) {
                                    return _buildShimmerLoading(isTablet);
                                  }

                                  if (filteredFeedback.isEmpty &&
                                      _isSearching) {
                                    return _emptyStateWidget(
                                      "No feedback found for '${_searchController.text}'",
                                    );
                                  }

                                  if (filteredFeedback.isEmpty) {
                                    return _emptyStateWidget(
                                      "No Guest Feedback Received Yet",
                                    );
                                  }

                                  return ListView.separated(
                                    padding: EdgeInsets.only(
                                      top: 8.h,
                                      bottom: 80.h,
                                    ),
                                    itemCount: filteredFeedback.length,
                                    separatorBuilder: (_, __) =>
                                        SizedBox(height: isTablet ? 5.h : 8.h),
                                    itemBuilder: (context, index) {
                                      final feedback = filteredFeedback[index];
                                      final bool showDate;
                                      if (index == 0) {
                                        showDate = true;
                                      } else {
                                        final prevFeedback =
                                            filteredFeedback[index - 1];
                                        showDate =
                                            feedback.date?.day !=
                                                prevFeedback.date?.day ||
                                            feedback.date?.month !=
                                                prevFeedback.date?.month ||
                                            feedback.date?.year !=
                                                prevFeedback.date?.year;
                                      }

                                      return _buildFeedbackCard(
                                        showDate,
                                        feedback,
                                        isTablet,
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
                  if (reviewProvider.isLoading && filteredFeedback.isNotEmpty)
                    Positioned(
                      bottom: 20.h,
                      left: 0,
                      right: 0,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  GestureDetector _buildFeedbackCard(
    bool showDate,
    FeedbackModel feedback,
    bool isTablet,
  ) {
    final List<Color> avatarColors = [
      Colors.red,
      Colors.orange,
      Colors.blue,
      Colors.green,
      Colors.purple,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
      Colors.amber,
      Colors.cyan,
    ];

    final random = Random(feedback.guestName.hashCode);
    final color = avatarColors[random.nextInt(avatarColors.length)];
    final int ratingValue = feedback.rating ?? random.nextInt(5) + 1;

    return GestureDetector(
      onTap: () =>
          _showFeedbackSummary(context, feedback, isTablet, color, ratingValue),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showDate && feedback.date != null)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 5.h),
              child: Row(
                children: [
                  Image.asset(
                    "assets/images/date.png",
                    height: 15.h,
                    width: 15.w,
                  ),
                  SizedBox(width: 5.w),
                  Text(
                    '${feedback.date!.day}/${feedback.date!.month}/${feedback.date!.year}',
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
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? 8.w : 12.w,
              vertical: isTablet ? 6.h : 12.w,
            ),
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
                  height: isTablet ? 30.r : 36.r,
                  width: isTablet ? 30.r : 36.r,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      feedback.guestName.isNotEmpty
                          ? feedback.guestName[0].toUpperCase()
                          : '',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: isTablet ? 10.sp : 16.sp,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        feedback.guestName,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Padding(
                        padding: EdgeInsets.only(top: 2.h),
                        child: Text(
                          DateFormat('dd MMM, yyyy').format(feedback.date!),
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: isTablet ? 7.sp : 11.sp,
                            color: Colors.black,
                          ),
                        ),
                      ),

                      SizedBox(height: 4.h),
                      Text(
                        feedback.feedbackText,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          color: const Color(0xFF6B6E7B),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 10.w),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 7.w,
                    vertical: isTablet ? 3.h : 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: _getSentimentBackgroundColor(ratingValue),
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.star,
                        color: _getSentimentTextColor(ratingValue),
                        size: isTablet ? 12.sp : 16.sp,
                      ),
                      SizedBox(width: 5.w),
                      Text(
                        "$ratingValue/5",
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 11.sp,
                          color: _getSentimentTextColor(ratingValue),
                          fontWeight: FontWeight.w500,
                        ),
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
    return SizedBox(
      height: isTablet ? 25.h : 30.h,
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
            height: isTablet ? 25.h : 30.h,
            width: isTablet ? 85.w : 110.w,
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

  Color _getSentimentBackgroundColor(int rating) {
    if (rating >= 4) {
      return const Color(0xFFE6F5E3); // Green background
    } else if (rating >= 3) {
      return const Color(0xFFE9F2FD); // Blue background
    } else if (rating >= 1) {
      return const Color(0xFFFFF3E0); // Orange background
    } else {
      return Colors.grey.shade200; // Default Grey background
    }
  }

  Color _getSentimentTextColor(int rating) {
    if (rating >= 4) {
      return const Color(0xFF1E8D44); // Green text
    } else if (rating >= 3) {
      return const Color(0xFF2D6DD9); // Blue text
    } else if (rating >= 1) {
      return const Color(0xFFE65100); // A darker orange
    } else {
      return Colors.grey.shade700; // Grey text
    }
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        String? selectedOrderBy;
        String? selectedOrder;

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            final bool isTablet = ScreenUtil().screenWidth > 600;
            return Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned(
                  top: -55.h,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: isTablet ? 35.w : 45.w,
                      height: isTablet ? 35.h : 45.h,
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
                    height: isTablet ? 160.h : 210.h,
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
                          SizedBox(height: isTablet ? 6.h : 10.h),
                          // Name Sort Option
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedOrderBy = 'customerName';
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
                                  color: selectedOrderBy == 'customerName'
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
                                        selectedOrderBy == 'customerName' &&
                                                selectedOrder == 'desc'
                                            ? "Z to A"
                                            : "A to Z",
                                        style: TextStyle(
                                          fontSize: isTablet ? 7.sp : 12.sp,
                                          fontWeight: FontWeight.w400,
                                          color: const Color(0xFF90929E),
                                          height: 1.1,
                                        ),
                                      ),
                                      SizedBox(width: isTablet ? 2.w : 4.w),
                                      Icon(
                                        selectedOrderBy == 'customerName' &&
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
                          SizedBox(height: isTablet ? 6.h : 8.h),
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
                              height: isTablet ? 28.h : 35.h,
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
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        color: const Color(0xFF121319),
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        selectedOrderBy == 'date' &&
                                                selectedOrder == 'desc'
                                            ? "New to Old"
                                            : "Old to New",
                                        style: TextStyle(
                                          fontSize: isTablet ? 7.sp : 12.sp,
                                          fontWeight: FontWeight.w400,
                                          color: const Color(0xFF90929E),
                                          height: 1.1,
                                        ),
                                      ),
                                      SizedBox(width: isTablet ? 2.w : 4.w),
                                      Icon(
                                        selectedOrderBy == 'date' &&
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
                          SizedBox(height: isTablet ? 10.h : 18.h),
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
                          SizedBox(height: isTablet ? 8.h : 12.h),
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
                                        : selectedOrderBy == 'name'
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
                                  _applySorting(selectedOrderBy, selectedOrder);
                                },
                                child: Container(
                                  width: isTablet ? 80.w : 105.w,
                                  height: isTablet ? 24.h : 30.h,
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

  void _applySorting(String? orderBy, String? order) {
    final reviewProvider = Provider.of<ReviewProvider>(context, listen: false);

    if (orderBy != null && order != null) {
      reviewProvider.setSorting(orderBy, order);
      reviewProvider.fetchReviews();
    }

    setState(() {});
    Navigator.pop(context);
  }

  void _showFeedbackSummary(
    BuildContext context,
    FeedbackModel feedback,
    bool isTablet,
    Color color,
    int ratingValue,
  ) {
    showModalBottomSheet(
      context: context,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned(
              top: -55.h,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: isTablet ? 35.w : 45.w,
                  height: isTablet ? 35.h : 45.h,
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
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.r),
                  topRight: Radius.circular(20.r),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "Feedback Summary",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 14.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          height: isTablet ? 30.r : 40.r,
                          width: isTablet ? 30.r : 40.r,
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              feedback.guestName.isNotEmpty
                                  ? feedback.guestName[0].toUpperCase()
                                  : '',
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.bold,
                                fontSize: isTablet ? 7.sp : 18.sp,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              feedback.guestName,
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              DateFormat('dd MMM, yyyy').format(feedback.date!),
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: isTablet ? 8.sp : 12.sp,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        Spacer(),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 5.w : 6.w,
                            vertical: isTablet ? 4.h : 5.h,
                          ),
                          decoration: BoxDecoration(
                            color: _getSentimentBackgroundColor(ratingValue),
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star,
                                color: _getSentimentTextColor(ratingValue),
                                size: isTablet ? 10.sp : 18.sp,
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                "$ratingValue/5",
                                style: TextStyle(
                                  fontSize: isTablet ? 9.sp : 12.sp,
                                  color: _getSentimentTextColor(ratingValue),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16.h),
                      ],
                    ),
                    SizedBox(height: 16.h),

                    Text(
                      feedback.feedbackText,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: const Color(0xFF6B6E7B),
                        height: 1.5,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 11.sp,
                          color: Colors.black,
                        ),
                        children: <TextSpan>[
                          const TextSpan(
                            text: 'Submitted on: ',
                            style: TextStyle(color: Colors.black),
                          ),
                          TextSpan(
                            text:
                                '${feedback.date!.day}/${feedback.date!.month}/${feedback.date!.year}',
                            style: const TextStyle(color: Color(0xFF6B6E7B)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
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
              'assets/images/no_feedback.png',
              width: isTablet ? 150.w : 200.w,
              height: isTablet ? 100.h : 150.h,
            ),
            SizedBox(height: 12.h),
            Text(
              "No Guest Feedback Available",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              'When guests leave feedback, you will see it here. Review comments to improve your service.',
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
