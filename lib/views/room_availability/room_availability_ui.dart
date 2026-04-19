import 'dart:math' as math;

import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:hms_backoffice/views/room_availability/room_availability_card.dart';
import 'package:hms_backoffice/views/room_availability/update_ota_inventory.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/permission_helper.dart';
import '../../models/room_availability/get_all_room_availability_model.dart';
import '../../providers/room_availability/get_all_roomavailability_provider.dart';
import '../menu/menu_screen.dart';

class RoomAvailabilityUi extends StatefulWidget {
  final bool fromFrontDesk;

  const RoomAvailabilityUi({super.key, this.fromFrontDesk = false});

  @override
  State<RoomAvailabilityUi> createState() => _RoomAvailabilityUiState();
}

class _RoomAvailabilityUiState extends State<RoomAvailabilityUi> {
  final Map<DateTime, bool> _isExpanded = {};
  String selectedRoomType = 'Room Types';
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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<GetAllRoomAvailabilityProvider>();
      final start = DateUtils.dateOnly(selectedDates[0]!);
      final end = DateUtils.dateOnly(selectedDates[1]!);
      provider.getAllRoomAvailability(checkInDate: start, checkOutDate: end);
    });
    _loadPermissions();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("roomavailability");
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

    final result = await showDialog<List<DateTime?>>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            List<DateTime?> localDates = List.from(tempSelectedDates);

            final isTablet = ScreenUtil().screenWidth > 600;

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
                fontSize: isTablet ? 8.sp : 15.sp,
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 4.w,
                vertical: isTablet ? 4.h : 8.h,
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
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Maximum date range is 7 days. Please select a valid range.',
                                    ),
                                  ),
                                );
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
  }

  void _handleDateSelection(List<DateTime?> selectedDatesFromDialog) {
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

      final startDate = selectedDates.isNotEmpty ? selectedDates[0] : null;
      final endDate = selectedDates.length > 1 ? selectedDates[1] : null;

      if (startDate != null && endDate != null) {
        final dates = _getDatesInRange(startDate, endDate);
        for (var date in dates) {
          _isExpanded[date] = true;
        }
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final provider = context.read<GetAllRoomAvailabilityProvider>();
        final start = DateUtils.dateOnly(selectedDates[0]!);
        final end = DateUtils.dateOnly(selectedDates[1]!);
        provider.getAllRoomAvailability(checkInDate: start, checkOutDate: end);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GetAllRoomAvailabilityProvider>();
    final startDate = selectedDates.isNotEmpty ? selectedDates[0] : null;
    final endDate = selectedDates.length > 1 ? selectedDates[1] : null;
    final validStartDate = startDate ?? DateUtils.dateOnly(DateTime.now());
    final validEndDate = endDate ?? validStartDate.add(const Duration(days: 6));

    final List<DateTime> datesInRange = _getDatesInRange(
      validStartDate,
      validEndDate,
    );

    final allRooms = provider.getRoomTypeAvailabilityData ?? [];
    final roomTypes = <String>[
      'Room Types',
      ...{for (var r in allRooms) r.roomTypeName},
    ];

    final filteredRooms = selectedRoomType == 'Room Types'
        ? allRooms
        : allRooms.where((r) => r.roomTypeName == selectedRoomType).toList();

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
        final headerHeight = isTablet ? 180.h : 140.h;

        return Scaffold(
          backgroundColor: const Color(0xFF75985E),
          body: Container(
            width: double.infinity,
            decoration: BoxDecoration(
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
            child: CustomScrollView(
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
                              height: isTablet ? 20.w : 33.w,
                              margin: EdgeInsets.only(left: 10.w),
                              decoration: BoxDecoration(
                                color: const Color(0x26FFFFFF),
                                borderRadius: BorderRadius.circular(5.r),
                              ),
                              child: Center(
                                child: Image.asset(
                                  'assets/images/arrow.png',
                                  width: isTablet ? 5.w : 6.w,
                                  height: isTablet ? 10.h : 12.h,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                    ),
                  ),
                  centerTitle: true,
                  title: Text(
                    'Room Availability',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 14.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  flexibleSpace: ClipRRect(
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(16.r),
                      bottomRight: Radius.circular(16.r),
                    ),
                    child: FlexibleSpaceBar(
                      collapseMode: CollapseMode.pin,
                      background: Container(
                        color: const Color(0xFF75985E),
                        child: Stack(
                          children: [_buildFlexibleSpaceContent(filteredRooms)],
                        ),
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
                if (provider.isLoading)
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 150.h,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                  )
                else if (provider.errorMessage != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(20.h),
                      child: Center(
                        child: Text(
                          provider.errorMessage!,
                          style: TextStyle(fontSize: isTablet ? 8.sp : 14.sp, color: Colors.red),
                        ),
                      ),
                    ),
                  )
                else if (filteredRooms.isNotEmpty && datesInRange.isNotEmpty)
                  SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final date = datesInRange[index];
                      final isExpanded = _isExpanded[date] ?? true;

                      return Column(
                        children: [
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
                              padding: EdgeInsets.only(left: 10.w, right: 10.w),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    margin: EdgeInsets.symmetric(vertical: 7.h),
                                    width: isTablet ? 26.w : 30.w,
                                    height: isTablet ? 25.h : 25.h,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(5.r),
                                    ),
                                    child: AnimatedSwitcher(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      transitionBuilder: (child, anim) =>
                                          RotationTransition(
                                            turns:
                                                child.key ==
                                                    const ValueKey('icon1')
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
                                  SizedBox(width: 8.w),
                                  Text(
                                    formatDate(date),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: isTablet ? 7.sp : 12.sp,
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
                                    provider,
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

  Widget _buildFlexibleSpaceContent(
    List<RoomTypeAvailabilityModel> filteredRooms,
  ) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 100),
      opacity: _headerTitleOpacity,
      child: Stack(
        children: [
          Positioned(
            top: 80.h,
            left: 15.w,
            child: Text(
              'Hotel Inventory',
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 14.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            top: 100.h,
            left: 15.w,
            child: SizedBox(
              height: 30.h,
              child: Column(
                children: [
                  Text(
                    'Manage room inventory for Website, Mobile App, and OTAs',
                    textAlign: TextAlign.left,
                    maxLines: 2,
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: isTablet ? 8.sp : 11.sp,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_canCreate)
            Positioned(
              bottom: 15.h,
              left: 15.w,
              right: 21.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    child: ElevatedButton(
                      onPressed: () {
                        if (filteredRooms.isNotEmpty) {
                          pushFast(
                            context, UpdateOtaInventory(rooms: filteredRooms), ms: 100,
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
                        padding: EdgeInsets.all(isTablet ? 6.r : 10.r),
                      ),
                      child: FittedBox(
                        child: Text(
                          'Update OTA Inventory',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 11.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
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

  int _getAvailableForDate(
      RoomTypeAvailabilityModel room,
      DateTime date,
      ) {
    try {
      final targetDate = DateUtils.dateOnly(date);

      for (final item in room.availabilityModified) {
        final parsedDate = DateUtils.dateOnly(DateTime.parse(item.date));
        if (parsedDate.isAtSameMomentAs(targetDate)) {
          return item.availableRooms;
        }
      }
    } catch (_) {}

    return room.totalAvailableRooms;
  }


  Widget _buildRoomRateCardsForDate(
    GetAllRoomAvailabilityProvider provider,
    DateTime date,
    List<RoomTypeAvailabilityModel> rooms,
    bool isTablet,
  ) {
    return Container(
      width: double.infinity,
      child: ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: 8.w,
          vertical: isTablet ? 4.h : 8.h,
        ),
        children: rooms.map((room) {
          final available = _getAvailableForDate(room, date);
          return Column(
            children: [
              GestureDetector(
                onTap: () {},
                child: RoomAvailabilityCard(
                  isTablet: isTablet,
                  roomType: room.roomTypeName,
                  basePrice: 'Total Room: ${room.totalRooms}',
                  discount: '$available',
                  price: room.totalAvailableRooms.toString(),
                ),
              ),
              SizedBox(height: isTablet ? 6.h : 10.h),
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
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5.r),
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
                    size: isTablet ? 10.w : 14.w,
                    color: Colors.black,
                  ),
                ),
                dropdownColor: Colors.white,
                menuMaxHeight: 230.h,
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
                        fontFamily: 'Inter',
                        fontSize: isTablet ? 7.sp : 12.sp,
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
              height: 36.h,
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
    final isTablet = ScreenUtil().screenWidth > 600;
    return isTablet ? 70.0 : 60.0;
  }

  @override
  double get minExtent {
    final isTablet = ScreenUtil().screenWidth > 600;
    return isTablet ? 70.0 : 60.0;
  }

  @override
  bool shouldRebuild(covariant _FilterRowDelegate oldDelegate) {
    return selectedRoomType != oldDelegate.selectedRoomType ||
        startDate != oldDelegate.startDate ||
        endDate != oldDelegate.endDate ||
        !listEquals(roomTypes, oldDelegate.roomTypes);
  }
}
