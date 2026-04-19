import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/stay_view/stay_view_model.dart';
import '../../providers/stay_view/stay_view_provider.dart';
import '../new_label_fields.dart';

class RoomGuestSection extends StatefulWidget {
  final Function(
    String roomNumber,
    String guestName,
    String? mobileNumber,
    int bookRoomMapId,
  )?
  onRoomSelected;

  const RoomGuestSection({super.key, this.onRoomSelected});

  @override
  State<RoomGuestSection> createState() => _RoomGuestSectionState();
}

class _RoomGuestSectionState extends State<RoomGuestSection> {
  String? _selectedRoomNumber;
  String? _guestName;
  bool _isInitialized = false;
  String? mobileNumber;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<StayViewProvider>(context, listen: false);
      provider.fetchStayView();
    });
  }

  String? get selectedRoomNumber => _selectedRoomNumber;
  String? get guestName => _guestName;

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width > 600;

    return Consumer<StayViewProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }

        if (provider.errorMessage != null) {
          return Center(
            child: Column(
              children: [
                Center(
                  child: Text(
                    provider.errorMessage!,
                    style: const TextStyle(color: Color(0xff4B5563)),
                  ),
                ),
                // TextButton(
                //   onPressed: () => provider.fetchStayView(),
                //   child: const Text("Retry"),
                // ),
              ],
            ),
          );
        }

        final stayViewData = provider.roomTypes;
        if (stayViewData == null) {
          return const SizedBox();
        }

        final List<RoomDetail> occupiedRooms = stayViewData
            .expand((roomType) => roomType.styViwRoomDetails)
            .where(
              (room) =>
                  room.isCheckedIn == true &&
                  room.roomStatus.toLowerCase() == "occupied",
            )
            .toList();

        final List<String> roomNumbers = occupiedRooms
            .map((r) => r.roomNumber)
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bill To',
              style: GoogleFonts.inter(
                fontSize: isTablet ? 8.sp : 14.sp,
                fontWeight: FontWeight.w500,
                height: 1.0,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 10.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.r),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0D000000),
                    blurRadius: 66,
                    offset: Offset(0, 4),
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Room No.', isTablet),
                  SizedBox(height: 6.h),
                  buildCommonDropdown<String>(
                    hint: "Select Room Number",
                    value: _selectedRoomNumber,
                    items: roomNumbers,
                    isRequired: false,
                    getItemLabel: (s) => s,
                    onChanged: (val) {
                      setState(() {
                        _selectedRoomNumber = val;
                        final selectedRoom = occupiedRooms.firstWhere(
                          (room) => room.roomNumber == val,
                          orElse: () => occupiedRooms.first,
                        );
                        final bookRoomMapId =
                            selectedRoom
                                .reservation
                                ?.roomDetail
                                .bookRoomMapId ??
                            0;

                        final guest =
                            selectedRoom
                                .reservation
                                ?.customerDetailDto
                                .customerName ??
                            '';

                        _guestName = guest;

                        final mobileNumber =
                            selectedRoom.reservation?.customerDetailDto.mobile;

                        widget.onRoomSelected?.call(
                          val!,
                          guest,
                          mobileNumber?.toString(),
                          bookRoomMapId,
                        );
                      });
                    },
                    context: context,
                  ),
                  SizedBox(height: 10.h),
                  _label('Guest Name', isTablet),
                  SizedBox(height: 6.h),
                  _box(
                    value: _guestName ?? 'Select a room first',
                    bg: const Color(0xFFF5F5F5),
                    iconPath: 'assets/images/per.png',
                    isTablet: isTablet,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _label(String text, bool isTablet) => Text(
    text,
    style: GoogleFonts.inter(
      fontSize: isTablet ? 8.sp : 14.sp,
      fontWeight: FontWeight.w400,
      height: 1.0,
      color: const Color(0xFF4B5563),
    ),
  );

  Widget _box({
    required String value,
    required Color bg,
    required String iconPath,
    required bool isTablet,
  }) {
    return Container(
      width: double.infinity,
      height: isTablet ? 25.h : 35.h,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Image.asset(
            iconPath,
            width: isTablet ? 12.w : 18.w,
            height: isTablet ? 12.w : 18.w,
            fit: BoxFit.contain,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(
                fontSize: isTablet ? 7.sp : 14.sp,
                fontWeight: FontWeight.w500,
                height: 1.0,
                color: Colors.black,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
