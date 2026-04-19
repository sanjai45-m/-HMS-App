import 'dart:math' as math;

import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:hms_backoffice/views/room_rate/room_rate_details.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/permission_helper.dart';
import '../../models/updaterate/update_rate_model.dart';
import '../../providers/updaterate/update_rate_provider.dart';
import '../../widgets/room_rate/hotel_room_rate_card.dart';
import '../menu/menu_screen.dart';
import 'bulk_room_update.dart';

class HotelRoomRateScreen extends StatefulWidget {
  final bool fromFrontDesk;

  const HotelRoomRateScreen({super.key, this.fromFrontDesk = false});

  @override
  State<HotelRoomRateScreen> createState() => _HotelRoomRateScreenState();
}

class _HotelRoomRateScreenState extends State<HotelRoomRateScreen> {
  final Map<DateTime, bool> _isExpanded = {};
  String selectedRoomType = 'All Room Types';
  List<DateTime?> selectedDates = [
    DateTime.now(),
    DateTime.now().add(const Duration(days: 6)),
  ];
  final ScrollController _scrollController = ScrollController();
  double _headerTitleOpacity = 1.0;
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    final dates = _getDatesInRange(selectedDates[0], selectedDates[1]);
    for (var date in dates) {
      _isExpanded[date] = true;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      bool isTablet = ScreenUtil().screenWidth > 600;
      _scrollController.addListener(_scrollListener);
      context.read<UpdateRateProvider>().fetchAllUpdateRates();
    });
    _loadPermissions();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _scrollController.removeListener(_scrollListener);
    super.dispose();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("roomrate");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  String formatDate(DateTime date) {
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }

  void _openCalendarDialog(BuildContext context) async {
    List<DateTime?> tempSelectedDates = List.from(selectedDates);
    bool isTablet = ScreenUtil().screenWidth > 600;

    final result = await showDialog<List<DateTime?>>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            List<DateTime?> localDates = List.from(tempSelectedDates);

            return AlertDialog(
              insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
              title: const Text('Select Date Range'),
              titleTextStyle: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontSize: isTablet ? 8.sp : 16.sp,
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 4.w,
                vertical: 8.h,
              ),
              content: SizedBox(
                width: isTablet ? 300.w : MediaQuery.of(context).size.width,
                height: isTablet ? 220.h : 320.h,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Expanded(
                      child: CalendarDatePicker2(
                        config: CalendarDatePicker2Config(
                          calendarType: CalendarDatePicker2Type.range,
                          firstDate: DateTime.now(),
                          selectedDayHighlightColor: const Color(0xFF75985E),
                          dayTextStyle: const TextStyle(color: Colors.black),
                          weekdayLabelTextStyle: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                          controlsTextStyle: TextStyle(
                            color: Colors.black,
                            fontSize: isTablet ? 8.sp : 10.sp,
                            fontWeight: FontWeight.bold,
                          ),
                          lastMonthIcon: Icon(
                            Icons.keyboard_arrow_left,
                            size: isTablet ? 16.sp : 16.sp,
                            color: Colors.black,
                          ),
                          nextMonthIcon: Icon(
                            Icons.keyboard_arrow_right,
                            size: isTablet ? 16.sp : 16.sp,
                            color: Colors.black,
                          ),
                        ),
                        value: localDates,
                        onValueChanged: (dates) {
                          if (dates.length == 2) {
                            final startDate = dates[0];
                            final endDate = dates[1];
                            if (startDate != null && endDate != null) {
                              final difference = endDate
                                  .difference(startDate)
                                  .inDays;
                              if (difference >= 8) {
                                ToastService.showError(
                                  context,
                                  'Maximum date range is 7 days. Please select a valid range.',
                                );
                                // ScaffoldMessenger.of(context).showSnackBar(
                                //   const SnackBar(
                                //     content: Text(
                                //       'Maximum date range is 7 days. Please select a valid range.',
                                //     ),
                                //   ),
                                // );
                                setState(() {});
                                return;
                              }
                            }
                          }
                          setState(() => tempSelectedDates = dates);
                        },
                      ),
                    ),

                    Align(
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text(
                              'CANCEL',
                              style: TextStyle(color: Color(0xFF75985E)),
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(context, tempSelectedDates),
                            child: const Text(
                              'OK',
                              style: TextStyle(color: Color(0xFF75985E)),
                            ),
                          ),
                        ],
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

    if (result != null) {
      _handleDateSelection(result);
      if (kDebugMode) {
        print('OK clicked. Selected dates: $result');
      }
    }
    // If result is null, user pressed Cancel or back — do nothing
  }

  void _handleDateSelection(List<DateTime?> selectedDatesFromDialog) {
    // Validate and adjust date range
    List<DateTime?> adjustedDates = List.from(selectedDatesFromDialog);

    if (adjustedDates.length > 1 &&
        adjustedDates[0] != null &&
        adjustedDates[1] != null) {
      final difference = adjustedDates[1]!
          .difference(adjustedDates[0]!)
          .inDays
          .abs();
      if (difference >= 7) {
        adjustedDates[1] = adjustedDates[0]!.add(const Duration(days: 6));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('The date range cannot exceed 7 days.'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } else if (adjustedDates.length == 1 && adjustedDates[0] != null) {
      adjustedDates.add(adjustedDates[0]!.add(const Duration(days: 6)));
    }

    setState(() {
      selectedDates = adjustedDates;
      _isExpanded.clear();

      // Safe date range calculation
      final startDate = selectedDates.isNotEmpty ? selectedDates[0] : null;
      final endDate = selectedDates.length > 1 ? selectedDates[1] : null;

      if (startDate != null && endDate != null) {
        final dates = _getDatesInRange(startDate, endDate);
        for (var date in dates) {
          _isExpanded[date] = true;
        }
      }
    });

    // Call API with new dates
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<UpdateRateProvider>().fetchAllUpdateRates();
      }
    });
  }

  List<String> _getRoomTypes(UpdateRateProvider provider) {
    final roomTypes = ['All Room Types'];
    if (provider.updateRates.isNotEmpty) {
      roomTypes.addAll(
        provider.updateRates.map((room) => room.roomTypeName).toSet().toList(),
      );
    }
    return roomTypes;
  }

  // Filter rooms based on selected room type
  List<UpdateRateResponse> _getFilteredRooms(UpdateRateProvider provider) {
    if (selectedRoomType == 'All Room Types') {
      return provider.updateRates;
    } else {
      return provider.updateRates
          .where((room) => room.roomTypeName == selectedRoomType)
          .toList();
    }
  }

  void _scrollListener() {
    if (!_scrollController.hasClients) return;

    final maxScroll = 180.h - kToolbarHeight;
    final offset = _scrollController.offset;
    final newOpacity = (1.0 - (offset / maxScroll)).clamp(0.0, 1.0);

    if (newOpacity != _headerTitleOpacity && mounted) {
      setState(() => _headerTitleOpacity = newOpacity);
    }
  }

  @override
  Widget build(BuildContext context) {
    final updateRateProvider = context.watch<UpdateRateProvider>();
    final startDate = selectedDates.isNotEmpty ? selectedDates[0] : null;
    final endDate = selectedDates.length > 1 ? selectedDates[1] : null;
    final validStartDate = startDate ?? DateUtils.dateOnly(DateTime.now());
    final validEndDate = endDate ?? validStartDate.add(const Duration(days: 6));

    final List<DateTime> datesInRange = _getDatesInRange(
      validStartDate,
      validEndDate,
    );
    final List<String> roomTypes = _getRoomTypes(updateRateProvider);
    final List<UpdateRateResponse> filteredRooms = _getFilteredRooms(
      updateRateProvider,
    );

    if (selectedRoomType != 'All Room Types' &&
        !updateRateProvider.updateRates.any(
          (room) => room.roomTypeName == selectedRoomType,
        )) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            selectedRoomType = 'All Room Types';
          });
        }
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        for (var date in datesInRange) {
          if (!_isExpanded.containsKey(date)) {
            _isExpanded[date] = true;
          }
        }
      }
    });

    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        final headerHeight = isTablet ? 200.h : 180.h;

        return Scaffold(
          backgroundColor: const Color(0xFF75985E),
          body: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFE4F2FD),
                  Color(0xFFF1F0D1),
                  Color(0xFFD7F8D7),
                ],
              ),
            ),
            child: updateRateProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : updateRateProvider.errorMessage != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Error: ${updateRateProvider.errorMessage}',
                          style: TextStyle(fontSize: isTablet ? 8.sp : 14.sp),
                        ),
                        SizedBox(height: 16.h),
                        ElevatedButton(
                          onPressed: () =>
                              updateRateProvider.fetchAllUpdateRates(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverAppBar(
                        backgroundColor: const Color(0xFF75985E),
                        expandedHeight: headerHeight,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(16.r),
                          ),
                        ),
                        pinned: true,
                        floating: false,
                        automaticallyImplyLeading: false,
                        snap: false,
                        leadingWidth: 50.w,
                        leading: Align(
                          alignment: Alignment.center,
                          child: GestureDetector(
                            onTap: () => {
                              if (widget.fromFrontDesk)
                                {
                                  pushFast(
                                    context,
                                    MenuScreen(),
                                    ms: 100,
                                    useRootNavigator: true,
                                  ),
                                }
                              else
                                {Navigator.pop(context)},
                            },
                            child: widget.fromFrontDesk
                                ? Container(
                                    height: isTablet ? 20.h : 34.h,
                                    width: isTablet ? 20.w : 34.w,
                                    child: Image.asset(
                                      'assets/images/menu.png',
                                      fit: BoxFit.contain,
                                    ),
                                  )
                                : Container(
                                    width: isTablet ? 20.w : 33.w,
                                    height: isTablet ? 20.h : 33.w,
                                    margin: EdgeInsets.only(left: 10.w),
                                    decoration: BoxDecoration(
                                      color: const Color(0x26FFFFFF),
                                      borderRadius: BorderRadius.circular(5.r),
                                    ),
                                    child: Center(
                                      child: Image.asset(
                                        'assets/images/arrow.png',
                                        width: isTablet ? 6.w : 6.w,
                                        height: isTablet ? 8.h : 12.h,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        centerTitle: true,
                        title: Text(
                          'Update Hotel Room Rate',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 14.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        flexibleSpace: FlexibleSpaceBar(
                          collapseMode: CollapseMode.pin,
                          background: Container(
                            color: const Color(0xFF75985E),
                            child: Stack(
                              children: [
                                Positioned(
                                  top: isTablet ? 90.h : 120.h,
                                  right: -5.w,
                                  child: AnimatedOpacity(
                                    duration: const Duration(milliseconds: 100),
                                    opacity: _headerTitleOpacity,
                                    child: Image.asset(
                                      'assets/images/update_hotel_header.png',
                                      width: 218.5.w,
                                      height: 102.h,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),

                                _buildFlexibleSpaceContent(filteredRooms),
                              ],
                            ),
                          ),
                        ),
                      ),

                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _FilterRowDelegate(
                          selectedRoomType: selectedRoomType,
                          roomTypes: roomTypes,
                          startDate: validStartDate,
                          endDate: validEndDate,
                          onRoomTypeChanged: (value) {
                            if (value != null && mounted) {
                              setState(() => selectedRoomType = value);
                            }
                          },
                          onCalendarTapped: () => _openCalendarDialog(context),
                          formatDate: formatDate,
                        ),
                      ),

                      if (filteredRooms.isNotEmpty && datesInRange.isNotEmpty)
                        SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final date = datesInRange[index];
                            final isExpanded = _isExpanded[date] ?? true;

                            return Column(
                              children: [
                                // DATE HEADING
                                GestureDetector(
                                  onTap: () {
                                    if (mounted) {
                                      setState(() {
                                        _isExpanded[date] = !isExpanded;
                                      });
                                    }
                                  },
                                  child: Container(
                                    color: Colors.transparent,
                                    padding: EdgeInsets.only(
                                      left: 16.w,
                                      right: 16.w,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Container(
                                          margin: EdgeInsets.symmetric(
                                            vertical: 5.h,
                                          ),
                                          width: isTablet ? 22.w : 30.w,
                                          height: isTablet ? 22.w : 30.w,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              5.r,
                                            ),
                                          ),
                                          child: AnimatedSwitcher(
                                            duration: const Duration(
                                              milliseconds: 300,
                                            ),
                                            transitionBuilder: (child, anim) =>
                                                RotationTransition(
                                                  turns:
                                                      child.key ==
                                                          const ValueKey(
                                                            'icon1',
                                                          )
                                                      ? Tween<double>(
                                                          begin: 0.75,
                                                          end: 1.0,
                                                        ).animate(anim)
                                                      : Tween<double>(
                                                          begin: 1.25,
                                                          end: 1.0,
                                                        ).animate(anim),
                                                  child: child,
                                                ),
                                            child: isExpanded
                                                ? const Icon(
                                                    Icons
                                                        .keyboard_arrow_down_outlined,
                                                    key: ValueKey('icon1'),
                                                  )
                                                : const Icon(
                                                    Icons
                                                        .keyboard_arrow_right_outlined,
                                                    key: ValueKey('icon2'),
                                                  ),
                                          ),
                                        ),
                                        SizedBox(width: 5.w),
                                        Text(
                                          formatDate(date),
                                          style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            fontSize: isTablet ? 8.sp : 13.sp,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                AnimatedSize(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                  child: isExpanded
                                      ? _buildRoomRateCardsForDate(
                                          updateRateProvider,
                                          date,
                                          filteredRooms,
                                          isTablet,
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            );
                          }, childCount: datesInRange.length),
                        )
                      else
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(20.h),
                            child: Center(
                              child: Text(
                                filteredRooms.isEmpty
                                    ? 'No rooms found for the selected filter'
                                    : 'No dates available in the selected range',
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 14.sp,
                                  color: Colors.grey[600],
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
  }

  Widget _buildFlexibleSpaceContent(List<UpdateRateResponse> filteredRooms) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 100),
      opacity: _headerTitleOpacity,
      child: Stack(
        children: [
          Positioned(
            top: 86.h,
            left: 21.w,
            child: Text(
              'Hotel Rate',
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            top: 107.h,
            left: 21.w,
            child: SizedBox(
              width: 206.w,
              height: 30.h,
              child: Text(
                'Manage rates across all room types \nand dates',
                textAlign: TextAlign.left,
                maxLines: 2,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w400,
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          if (_canCreate)
            Positioned(
              bottom: 25.h,
              left: 21.w,
              right: 21.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 28.h,
                    width: 90.w,
                    child: ElevatedButton(
                      onPressed: () {
                        if (filteredRooms.isNotEmpty) {
                          pushFast(
                            context,
                            ApplyBulkRoomRateUpdate(
                              updateRateResponse: filteredRooms,
                            ),
                            ms: 100,
                            useRootNavigator: true,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF9F9F9),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5.r),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: Text(
                        'Bulk Update',
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 11.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  // SizedBox(
                  //   height: 28.h,
                  //   width: 90.w,
                  //   child: OutlinedButton(
                  //     onPressed: () {},
                  //     style: OutlinedButton.styleFrom(
                  //       backgroundColor: const Color(0xFFEB9C25),
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.circular(5.r),
                  //       ),
                  //       side: BorderSide.none,
                  //       padding: EdgeInsets.zero,
                  //     ),
                  //     child: Text(
                  //       'View Log',
                  //       style: TextStyle(
                  //         fontSize: isTablet ? 7.sp : 11.sp,
                  //         fontWeight: FontWeight.w600,
                  //         color: Colors.white,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<DateTime> _getDatesInRange(DateTime? start, DateTime? end) {
    if (start == null || end == null) {
      return [DateTime.now()];
    }
    final List<DateTime> dates = [];
    DateTime currentDate = DateUtils.dateOnly(start);
    final endDate = DateUtils.dateOnly(end);

    while (currentDate.isBefore(endDate) ||
        currentDate.isAtSameMomentAs(endDate)) {
      dates.add(DateUtils.dateOnly(currentDate));
      currentDate = currentDate.add(const Duration(days: 1));
    }
    return dates;
  }

  Widget _buildRoomRateCardsForDate(
    UpdateRateProvider provider,
    DateTime date,
    List<UpdateRateResponse> rooms,
    bool isTablet,
  ) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        // gradient: LinearGradient(
        //   begin: Alignment.topCenter,
        //   end: Alignment.bottomCenter,
        //   colors: [Color(0xFFE4F2FD), Color(0xFFF1F0D1), Color(0xFFD7F8D7)],
        // ),
      ),
      child: ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        children: rooms.map((room) {
          final price = provider.getPriceForRoomTypeAndDate(
            room.roomTypeId,
            date,
          );
          final discount = provider.getDiscountForRoomTypeAndDate(
            room.roomTypeId,
            date,
          );
          final basePrice = provider.getBasePriceForDisplay(
            room.roomTypeId,
            date,
          );

          return Column(
            children: [
              GestureDetector(
                onTap: () {
                  if (!_canCreate) {
                    return;
                  }
                  pushFast(
                    context,
                    RoomRateDetails(room: room, selectedDate: date),
                    useRootNavigator: true,
                  );
                },
                child: HotelRoomRateCard(
                  isTablet: isTablet,
                  roomType: room.roomTypeName,
                  basePrice: 'Base Price : ₹ ${room.defaultprice}',
                  discount: 'Discount : ${discount.toStringAsFixed(0)}%',
                  price: '₹ ${price.toStringAsFixed(0)}',
                ),
              ),
              SizedBox(height: 10.h),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _FilterRowDelegate extends SliverPersistentHeaderDelegate {
  final String selectedRoomType;
  final List<String> roomTypes;
  final DateTime startDate;
  final DateTime endDate;
  final Function(String?) onRoomTypeChanged;
  final VoidCallback onCalendarTapped;
  final String Function(DateTime) formatDate;

  _FilterRowDelegate({
    required this.selectedRoomType,
    required this.roomTypes,
    required this.startDate,
    required this.endDate,
    required this.onRoomTypeChanged,
    required this.onCalendarTapped,
    required this.formatDate,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: 10.h,
        left: 16.w,
        right: 16.w,
        bottom: 10.h,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16.r),
          bottomRight: Radius.circular(16.r),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 111.w,
            height: isTablet ? 60.h : 36.h,
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: const Color(0xFFF3F3F3)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedRoomType,
                isExpanded: true,
                icon: Transform.rotate(
                  angle: 90 * math.pi / 180,
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: isTablet ? 10.w : 16.w,
                    color: Colors.black54,
                  ),
                ),
                dropdownColor: Colors.white,
                menuMaxHeight: 250.h,
                elevation: 3,
                onTap: () => FocusScope.of(context).unfocus(),
                items: roomTypes.map((type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(
                      type,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 10.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: onRoomTypeChanged,
              ),
            ),
          ),

          GestureDetector(
            onTap: onCalendarTapped,
            child: Container(
              width: 192.w,
              height: isTablet ? 60.h : 36.h,
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: const Color(0xFFF3F3F3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Image.asset(
                    'assets/images/calender.png',
                    width: isTablet ? 12.w : 15.w,
                    height: isTablet ? 12.h : 15.h,
                  ),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${formatDate(startDate)} - ${formatDate(endDate)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: isTablet ? 8.sp : 13.sp,
                          color: Colors.black,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  double get maxExtent {
    bool isTablet = ScreenUtil().screenWidth > 600;
    final calculatedHeight = isTablet
        ? (10.h + 60.h + 10.h)
        : (10.h + 36.h + 10.h);
    return calculatedHeight.clamp(56.0, 80.0);
  }

  @override
  double get minExtent {
    bool isTablet = ScreenUtil().screenWidth > 600;
    final calculatedHeight = isTablet
        ? (10.h + 60.h + 10.h)
        : (10.h + 36.h + 10.h);
    return calculatedHeight.clamp(56.0, 80.0);
  }

  @override
  bool shouldRebuild(covariant _FilterRowDelegate oldDelegate) {
    return selectedRoomType != oldDelegate.selectedRoomType ||
        startDate != oldDelegate.startDate ||
        endDate != oldDelegate.endDate ||
        !listEquals(roomTypes, oldDelegate.roomTypes);
  }
}
