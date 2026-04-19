import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as path;
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/helpers.dart';
import '../../models/booking/get_all_booking_model.dart';
import '../../providers/city/getall_cities_provider.dart';
import '../../providers/country/getall_country_provider.dart';
import '../../providers/state/getall_state_provider.dart';
import '../../widgets/addreservation/steps_indicator_card.dart';
import '../../widgets/new_label_fields.dart';
import 'add_reservation_screen.dart';
import 'confirmation_screen.dart';

class AddReservationGuestScreen extends StatefulWidget {
  final Map<String, dynamic> reservationData;
  final List<Map<String, dynamic>> prefillGuestDetails;
  final List<Map<String, dynamic>> prefillRoomDetails;
  final Booking? existingBooking;

  const AddReservationGuestScreen({
    super.key,
    required this.reservationData,
    this.prefillGuestDetails = const [],
    this.prefillRoomDetails = const [],
    this.existingBooking,
  });

  @override
  State<AddReservationGuestScreen> createState() =>
      _AddReservationGuestScreenState();
}

class _AddReservationGuestScreenState extends State<AddReservationGuestScreen> {
  List<Map<String, dynamic>> guests = [];
  List<Map<String, dynamic>> availableRooms = [];
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _idNumberController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  File? selectedFile;

  String? _selectedCountry;
  String? _selectedState;
  String? _selectedCity;
  String? _selectedIdentityType;
  final List<String> _identityTypes = [
    'Aadhar Card',
    'Passport',
    'Driver License',
    'Voter ID',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _initializeAvailableRooms();
    _initializeGuestDetails();

    Future.microtask(() {
      final countryProvider = context.read<GetAllCountriesProvider>();
      final stateProvider = context.read<GetAllStatesProvider>();
      final cityProvider = context.read<GetAllCitiesProvider>();

      if (countryProvider.countries.isEmpty) {
        countryProvider.fetchAllCountries();
      }
      if (stateProvider.states.isEmpty) {
        stateProvider.fetchAllStates();
      }
      if (cityProvider.cities.isEmpty) {
        cityProvider.fetchAllCities();
      }
    });

    final checkIn = widget.reservationData['checkInDate'] as DateTime?;
    final checkOut = widget.reservationData['checkOutDate'] as DateTime?;
    final nights = widget.reservationData['lengthOfStayNights'] as int?;

    // Better debug prints for existing booking
    if (widget.existingBooking != null) {
      print('=== EXISTING BOOKING DEBUG INFO ===');
      print('Booking ID: ${widget.existingBooking!.bookingId}');
      print('Booking Code: ${widget.existingBooking!.bookingCode}');
      print('Total Guests: ${widget.existingBooking!.customerDetails.length}');

      // Print each customer detail
      for (int i = 0; i < widget.existingBooking!.customerDetails.length; i++) {
        final customer = widget.existingBooking!.customerDetails[i];
        print('Guest ${i + 1}:');
        print('  - Name: ${customer.name}');
        print('  - Email: ${customer.email}');
        print('  - Mobile: ${customer.mobile}');
        print('  - Primary: ${customer.primaryGuest}');
        print('  - Documents: ${customer.documents.length}');

        // Print document details
        // Print document details
        for (int j = 0; j < customer.documents.length; j++) {
          final doc = customer.documents[j];
          print('    Document ${j + 1}:');
          print('      - Type: ${doc.documentType}');
          print('      - ID Number: ${doc.idNumber}');
          print('      - Raw URL: ${doc.documentUrl}'); // Add this line
          print(
            '      - Formatted URL: ${BaseUrl.imageUrl}/${doc.documentUrl}',
          );
        }
      }
      print('==================================');
    } else {
      print('No existing booking provided');
    }

    print('DEBUG - Check-in: $checkIn');
    print('DEBUG - Check-out: $checkOut');
    print('DEBUG - Nights: $nights');
  }

  void _initializeGuestDetails() {
    if (widget.prefillGuestDetails.isNotEmpty) {
      setState(() {
        guests = List.from(widget.prefillGuestDetails);
      });
    }
  }

  void _initializeAvailableRooms() {
    if (widget.prefillRoomDetails.isNotEmpty) {
      availableRooms = List.from(widget.prefillRoomDetails);
    } else {
      final roomSelections =
          widget.reservationData['roomSelections']
              as List<RoomSelectionCardData>;
      availableRooms.clear();

      for (int cardIndex = 0; cardIndex < roomSelections.length; cardIndex++) {
        final card = roomSelections[cardIndex];
        final roomType = card.selectedRoom;

        for (int roomIndex = 0; roomIndex < card.rooms.length; roomIndex++) {
          final room = card.rooms[roomIndex];
          if (room.roomNumber != null) {
            availableRooms.add({
              'roomNumber': room.roomNumber,
              'roomId': room.roomId,
              'roomType': roomType?.title ?? 'Unknown Type',
              'roomTypeId': roomType?.id,
              'adults': room.adults,
              'children': room.children,
              'extra': room.extra,
              'selectedAddons': room.selectedAddons,
              'cardIndex': cardIndex,
              'roomIndex': roomIndex,
              'roomTypeDetails': roomType?.apiRoomType,
            });
          }
        }
      }
    }

    // Validate room assignments
    _validateAndUpdateRoomAssignments();
  }

  void _validateAndUpdateRoomAssignments() {
    if (widget.prefillGuestDetails.isNotEmpty) {
      final allAvailableRoomNumbers = availableRooms
          .map((r) => r['roomNumber'] as String)
          .toSet();

      for (final guest in guests) {
        final assignedRooms =
            (guest['rooms'] as List<dynamic>?)?.cast<String>() ?? [];

        // Remove any room assignments that aren't in available rooms
        final validRooms = assignedRooms
            .where((room) => allAvailableRoomNumbers.contains(room))
            .toList();

        if (validRooms.length != assignedRooms.length) {
          guest['rooms'] = validRooms;
        }
      }
    }
  }

  List<Map<String, dynamic>> _getAvailableRoomsForGuest(
    int? editingGuestIndex,
  ) {
    final assignedRooms = <String>{};
    for (int i = 0; i < guests.length; i++) {
      if (editingGuestIndex != null && i == editingGuestIndex) {
        continue; // Skip current guest if editing
      }
      final guest = guests[i];
      final rooms = guest['rooms'] as List?;
      if (rooms != null) {
        assignedRooms.addAll(rooms.cast<String>());
      }
    }
    return availableRooms.where((room) {
      return !assignedRooms.contains(room['roomNumber']);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(kToolbarHeight),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    offset: const Offset(0, 4),
                    blurRadius: 10.0,
                  ),
                ],
              ),
              child: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios_new,
                    size: isTablet ? 10.sp : 18.w,
                    color: Colors.black,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                title: Column(
                  children: [
                    Text(
                      widget.prefillGuestDetails.isNotEmpty
                          ? 'Check-In Reservation'
                          : 'Create Reservation',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 14.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    // Show selected branch
                    Text(
                      widget.reservationData['selectedBranch']?.branchName ??
                          'Select Branch',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 14.sp,
                        color: Colors.black,
                      ),
                    ),
                    // if (widget.prefillGuestDetails.isNotEmpty)
                    //   Text(
                    //     'Guest details pre-filled from booking',
                    //     style: TextStyle(
                    //       fontSize: isTablet ? 6.sp : 10.sp,
                    //       color: Colors.green,
                    //       fontStyle: FontStyle.italic,
                    //     ),
                    //   ),
                  ],
                ),
                centerTitle: true,
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StepsIndicatorCard(currentStep: 2),
                Container(
                  margin: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 12.h,
                  ),
                  padding: EdgeInsets.only(bottom: 12.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 2,
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Guest Details Title
                      Container(
                        margin: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 0),
                        padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 0),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          // boxShadow: [
                          //   BoxShadow(
                          //     color: Colors.black.withOpacity(0.05),
                          //     blurRadius: 6,
                          //     offset: const Offset(0, 3),
                          //   ),
                          // ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Guests",
                              style: TextStyle(
                                fontSize: isTablet ? 10.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Enter the guest information",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 10.sp,
                                    color: Color(0xFF4B5563),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 3.w),
                                if (guests.isEmpty)
                                  InkWell(
                                    onTap: () async {
                                      final filteredAvailableRooms =
                                          _getAvailableRoomsForGuest(null);
                                      final result =
                                          await showAddExpenseCategorySheet(
                                            context,
                                            availableRooms:
                                                filteredAvailableRooms,
                                          );

                                      if (result != null) {
                                        setState(() {
                                          guests.add(result);
                                        });
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(8.r),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 1.w,
                                        vertical: 10.h,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Color(0xFF2EB590),
                                            ),
                                            child: Icon(
                                              Icons.add,
                                              color: Colors.white,
                                              size: 18.sp,
                                            ),
                                          ),
                                          SizedBox(width: 6.w),
                                          Text(
                                            "Add Guest",
                                            style: TextStyle(
                                              color: Colors.black,
                                              fontWeight: FontWeight.w600,
                                              fontSize: isTablet ? 9.sp : 12.sp,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // SizedBox(height: 8.h),

                      // Guest list
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Column(
                          children: [
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: guests.length,
                              itemBuilder: (context, index) {
                                final guest = guests[index];
                                return _buildGuestCard(guest, index);
                              },
                            ),

                            // Add new guest card
                            if (guests.isEmpty)
                              Container(
                                margin: EdgeInsets.only(bottom: 12.h),
                                padding: EdgeInsets.all(16.w),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12.r),
                                  // boxShadow: [
                                  //   BoxShadow(
                                  //     color: Colors.black.withOpacity(0.05),
                                  //     blurRadius: 6,
                                  //     offset: const Offset(0, 3),
                                  //   ),
                                  // ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (guests.isEmpty &&
                                        widget.prefillGuestDetails.isEmpty)
                                      Container(
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: Color(0xFFEBEBEB),
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            Center(
                                              child: SizedBox(
                                                height: 100.h,
                                                child: Image.asset(
                                                  'assets/images/empty_room.png',
                                                  fit: BoxFit.contain,
                                                ),
                                              ),
                                            ),
                                            SizedBox(height: 16.h),
                                            Center(
                                              child: Text(
                                                "No guest details added yet",
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 10.sp
                                                      : 12.sp,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                            SizedBox(height: 2.h),
                                            Center(
                                              child: Text(
                                                "Start by adding guest information",
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 10.sp,
                                                  color: Color(0xFF4B5563),
                                                ),
                                              ),
                                            ),
                                            SizedBox(height: 20.h),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            color: Colors.white,
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: isTablet ? 33.h : 37.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF75985E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(isTablet ? 5.r : 8.r),
                    ),
                  ),
                  // In the bottomNavigationBar onPressed method, update the navigation:
                  onPressed: () {
                    if (guests.isEmpty) {
                      ToastService.showError(
                        context,
                        "Please add at least one guest to proceed.",
                      );

                      return;
                    }

                    for (var guest in guests) {
                      if ((guest['name'] as String?)?.isEmpty ?? true) {
                        ToastService.showError(
                          context,
                          "Please fill in all guest details.",
                        );

                        return;
                      }
                    }

                    final confirmationData = {
                      'reservationData': widget.reservationData,
                      'guestDetails': guests,
                    };
                    double totalPaidAmount = 0.0;
                    String specialRequest = '';
                    if (widget.existingBooking != null) {
                      totalPaidAmount = widget.existingBooking!.totalPaidAmount;
                    }
                    if (widget.existingBooking != null) {
                      specialRequest = widget.existingBooking!.specialRequest;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ConfirmationScreen(
                          reservationData: widget.reservationData,
                          guestDetails: guests,
                          existingBooking: widget.existingBooking,
                          totalPaidAmount: totalPaidAmount,
                          specialRequest: specialRequest,
                        ),
                      ),
                    );
                  },
                  child: Text(
                    "Next",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 14.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _getRoomDisplayText(String roomNumber) {
    final room = availableRooms.firstWhere(
      (r) => r['roomNumber'] == roomNumber,
      orElse: () => {'roomType': 'Unknown Type'},
    );
    final roomType = room['roomType'] ?? 'Unknown Type';
    final adults = room['adults'] ?? 0;
    final children = room['children'] ?? 0;

    return '$roomNumber ($roomType) - $adults Adults, $children Children';
  }

  Widget _buildGuestCard(Map<String, dynamic> guest, int index) {
    final mobile = guest['mobile'] ?? 'No mobile';
    final guestName = guest['name'] ?? 'No Name';
    final roomsList = guest['rooms'] as List?;
    final String? _guestImage = guest['imagePath'];
    final isTablet = ScreenUtil().screenWidth > 600;

    final roomDisplay = roomsList?.isNotEmpty == true
        ? roomsList!
              .map((roomNumber) {
                return _getRoomDisplayText(roomNumber as String);
              })
              .join('\n')
        : 'No room assigned';

    final isPrimaryGuest = guest['primaryGuest'] == true;

    return InkWell(
      onTap: () async {
        final filteredAvailableRooms = _getAvailableRoomsForGuest(index);
        final result = await showAddExpenseCategorySheet(
          context,
          availableRooms: filteredAvailableRooms,
          existingGuest: guest, // Pass the existing guest data
        );

        if (result != null) {
          setState(() {
            guests[index] = result;
          });
        }
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Color(0xFFF9F9F9),
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Room section
            Container(
              color: Color(0xFFF9F9F9),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Row(
                          children: [
                            Image.asset(
                              "assets/images/room_red.png",
                              width: isTablet ? 20.w : 15.w,
                              height: isTablet ? 20.w : 15.w,
                            ),
                            SizedBox(width: 5.w),
                            Text(
                              "Assigned Room(s)",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (isPrimaryGuest)
                              Container(
                                margin: EdgeInsets.only(left: 8.w),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 6.w,
                                  vertical: 2.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                                child: Text(
                                  "Primary",
                                  style: TextStyle(
                                    fontSize: isTablet ? 6.sp : 10.sp,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(right: 12.w),
                        child: Image.asset(
                          "assets/images/edit_green.png",
                          width: isTablet ? 20.w : 15.w,
                          height: isTablet ? 20.w : 15.w,
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 35.w, top: 4.h),
                    child: Text(
                      roomDisplay,
                      style: TextStyle(
                        fontSize: isTablet ? 7.sp : 10.sp,
                        color: const Color(0xFFF47676),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(height: 5.h),
                ],
              ),
            ),

            // Guest info section
            Container(
              padding: EdgeInsets.only(left: 5.sp),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(10),
                  bottomRight: Radius.circular(10),
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: isTablet ? 28.w : 30.w,
                    height: isTablet ? 28.w : 30.w,
                    decoration: BoxDecoration(
                      color: _guestImage == null
                          ? Colors.grey
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: _guestImage != null
                        ? ClipOval(
                            child: Image.file(
                              File(_guestImage),
                              width: isTablet ? 30.w : 30.w,
                              height: isTablet ? 30.w : 30.h,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(
                                    Icons.person_outline,
                                    color: Colors.black54,
                                  ),
                            ),
                          )
                        : const Icon(
                            Icons.person_outline,
                            color: Colors.black54,
                          ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          guestName,
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          "Mobile: $mobile",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (guest['email'] != null &&
                            (guest['email'] as String).isNotEmpty)
                          Padding(
                            padding: EdgeInsets.only(top: 2.h),
                            child: Text(
                              "Email: ${guest['email']}",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        SizedBox(height: 5.h),
                      ],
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

  Future<Map<String, dynamic>?> showAddExpenseCategorySheet(
    BuildContext context, {
    List<Map<String, dynamic>> availableRooms = const [],
    Map<String, dynamic>? existingGuest,
  }) async {
    // Move controllers and state variables OUTSIDE the builder
    final TextEditingController _nameController = TextEditingController();
    final TextEditingController _emailController = TextEditingController();
    final TextEditingController _idNumberController = TextEditingController();
    final TextEditingController _mobileController = TextEditingController();
    final TextEditingController _dobController = TextEditingController();
    final TextEditingController _addressController = TextEditingController();

    String? _selectedCountry;
    String? _selectedState;
    String? _selectedCity;
    String? _selectedIdentityType;
    File? selectedFile;

    // Initialize with existing data if provided
    if (existingGuest != null) {
      _nameController.text = existingGuest['name'] ?? '';
      _emailController.text = existingGuest['email'] ?? '';
      _mobileController.text = existingGuest['mobile'] ?? '';
      _dobController.text = existingGuest['dob'] ?? '';
      _addressController.text = existingGuest['address'] ?? '';
      _selectedCountry = existingGuest['country'];
      _selectedState = existingGuest['state'];
      _selectedCity = existingGuest['city'];

      // Pre-fill ID document information from BookingGuestDocument
      final dynamicDocs = existingGuest['documents'];
      final List<BookingGuestDocument>? documents = dynamicDocs is List
          ? dynamicDocs
                .map(
                  (doc) => doc is BookingGuestDocument
                      ? doc
                      : BookingGuestDocument.fromJson(
                          doc as Map<String, dynamic>,
                        ),
                )
                .toList()
          : null;

      if (documents != null && documents.isNotEmpty) {
        // Use the first document (you can modify this logic if there are multiple documents)
        final document = documents.first;
        _selectedIdentityType = document.documentType;
        _idNumberController.text = document.idNumber;

        // Format document URL with base URL
        if (document.documentUrl.isNotEmpty) {
          final formattedDocumentUrl =
              "${BaseUrl.imageUrl}/${document.documentUrl}";
          // You can add logic here to download and set the selectedFile
          // For now, we'll just note that the document exists with proper URL
        }
      } else {
        // Fallback to existing guest data if no documents
        _selectedIdentityType = existingGuest['identityType'];
        _idNumberController.text = existingGuest['idNumber'] ?? '';
      }

      if (existingGuest['imagePath'] != null) {
        selectedFile = File(existingGuest['imagePath']);
      }
    }

    void _viewDocument(String documentUrl) async {
      if (documentUrl.isEmpty) {
        ToastService.showError(context, "Document URL is empty.");

        return;
      }

      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            contentPadding: EdgeInsets.zero,
            content: InteractiveViewer(
              child: Image.network(
                documentUrl,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                          : null,
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.error, color: Colors.red, size: 50);
                },
              ),
            ),
          );
        },
      );
    }

    return await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final isTablet = MediaQuery.of(context).size.shortestSide >= 600;
        String? nameError;
        String? mobileError;
        String? idError;

        // Get existing rooms if editing
        List<String> existingRooms =
            (existingGuest?['rooms'] as List<dynamic>?)?.cast<String>() ?? [];

        List<TextInputFormatter>? _getIdFormatters(String? type) {
          if (type == "Aadhar Card") {
            return [FilteringTextInputFormatter.digitsOnly];
          } else if (type == "PAN Card" ||
              type == "Passport" ||
              type == "Driving License") {
            return [FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9]'))];
          }
          return null;
        }

        int? _getIdMaxLength(String? type) {
          switch (type) {
            case "Aadhar Card":
              return 12;
            case "PAN Card":
              return 10;
            case "Passport":
              return 8;
            case "Driving License":
              return 16;
            default:
              return null;
          }
        }

        return StatefulBuilder(
          builder: (context, setModalState) {
            const double heightFactor = 0.80;

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: FractionallySizedBox(
                heightFactor: heightFactor,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 26.w,
                    vertical: 16.h,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row - Update title based on mode
                      Row(
                        children: [
                          Image.asset(
                            'assets/images/frame.png',
                            width: isTablet ? 10.w : 22.w,
                            height: isTablet ? 10.h : 20.h,
                            fit: BoxFit.contain,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            existingGuest != null
                                ? "Edit Guest Information"
                                : "Add Guest Information",
                            style: AppTextStyles.baseTextStyle().copyWith(
                              fontSize: isTablet ? 8.sp : 13.sp,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xff1E2022),
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () {
                              // Clear controllers when closing
                              _nameController.clear();
                              _mobileController.clear();
                              _emailController.clear();
                              _dobController.clear();
                              _addressController.clear();
                              _idNumberController.clear();
                              Navigator.pop(context, null);
                            },
                            child: Image.asset(
                              'assets/images/close.png',
                              width: 20.w,
                              height: 20.h,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 18.h),

                      // Room Selection (only show if editing and rooms need to be changed)
                      if (existingGuest != null) ...[
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Assigned Rooms",
                              style: AppTextStyles.baseTextStyle().copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: isTablet ? 10.sp : 13.sp,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            ...existingRooms.map((roomNumber) {
                              return Padding(
                                padding: EdgeInsets.only(bottom: 4.h),
                                child: Text(
                                  _getRoomDisplayText(roomNumber),
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    color: Colors.green,
                                  ),
                                ),
                              );
                            }).toList(),
                            SizedBox(height: 12.h),
                          ],
                        ),
                      ],

                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              buildLabelField(
                                label: "Full Name",
                                hint: "e.g., Anil Verma",
                                controller: _nameController,
                                keyboardType: TextInputType.name,
                                errorText: nameError,
                                onChanged: (value) {
                                  if (nameError != null) {
                                    setModalState(() => nameError = null);
                                  }
                                },
                              ),
                              SizedBox(height: 12.h),
                              buildLabelField(
                                label: "Phone Number",
                                hint: "+91 94585 45546",
                                controller: _mobileController,
                                keyboardType: TextInputType.phone,
                                length: 15,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                errorText: mobileError,
                                onChanged: (value) {
                                  if (mobileError != null) {
                                    setModalState(() => mobileError = null);
                                  }
                                },
                              ),
                              SizedBox(height: 12.h),
                              buildDateField(
                                context,
                                label: ' DOB',
                                controller: _dobController,
                                isRequired: false,
                              ),
                              SizedBox(height: 12.h),
                              buildLabelField(
                                label: "Email Address",
                                hint: "Tap to Enter Email",
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                isRequired: false,
                              ),
                              SizedBox(height: 12.h),
                              buildLabelField(
                                label: "Address",
                                hint: "Write Address",
                                controller: _addressController,
                                maxLines: 3,
                                isRequired: false,
                              ),
                              SizedBox(height: 12.h),
                              buildCommonDropdown<String>(
                                label: "ID Document Type",
                                hint: "Select ID Proof",
                                value: _selectedIdentityType,
                                items: _identityTypes,
                                isRequired: false,
                                getItemLabel: (s) => s,
                                onChanged: (val) {
                                  setModalState(() {
                                    _selectedIdentityType = val;
                                    // Only clear ID number if changing from existing value
                                    if (val != _selectedIdentityType) {
                                      _idNumberController.clear();
                                    }
                                  });
                                },
                                context: context,
                              ),
                              SizedBox(height: 12.h),
                              buildLabelField(
                                label: "ID Number",
                                hint: "Enter ID Number",
                                controller: _idNumberController,
                                keyboardType:
                                    _selectedIdentityType == "Aadhar Card"
                                    ? TextInputType.number
                                    : TextInputType.text,
                                inputFormatters: _getIdFormatters(
                                  _selectedIdentityType,
                                ),
                                length: _getIdMaxLength(_selectedIdentityType),
                                enabled: _selectedIdentityType != null,
                                isRequired: false,
                                errorText: idError,
                                onChanged: (val) {
                                  if (idError != null)
                                    setModalState(() => idError = null);
                                },
                              ),
                              SizedBox(height: 12.h),

                              // COUNTRIES DROPDOWN - FIXED
                              Consumer<GetAllCountriesProvider>(
                                builder: (context, provider, _) {
                                  final countries = provider.countries;

                                  // Remove duplicate country names and ensure unique values
                                  final seen = <String>{};
                                  final uniqueCountryNames = countries
                                      .map((e) => e.countryName)
                                      .where((name) => seen.add(name))
                                      .toList();

                                  // Ensure the current value exists in the unique list
                                  final currentValue =
                                      uniqueCountryNames.contains(
                                        _selectedCountry,
                                      )
                                      ? _selectedCountry
                                      : null;

                                  return buildCommonDropdown<String>(
                                    label: "Country of Residence",
                                    hint: "Select Country",
                                    value: currentValue,
                                    items: uniqueCountryNames,
                                    isRequired: false,
                                    getItemLabel: (s) => s,
                                    onChanged: (val) {
                                      setModalState(() {
                                        _selectedCountry = val;
                                        // Reset state and city when country changes
                                        _selectedState = null;
                                        _selectedCity = null;
                                      });
                                    },
                                    context: context,
                                  );
                                },
                              ),
                              SizedBox(height: 12.h),

                              // STATES DROPDOWN - FIXED
                              Consumer<GetAllStatesProvider>(
                                builder: (context, provider, _) {
                                  final states = provider.states;

                                  // Remove duplicate state names and ensure unique values
                                  final seen = <String>{};
                                  final uniqueStateNames = states
                                      .map((e) => e.stateName)
                                      .where((name) => seen.add(name))
                                      .toList();

                                  // Ensure the current value exists in the unique list
                                  final currentValue =
                                      uniqueStateNames.contains(_selectedState)
                                      ? _selectedState
                                      : null;

                                  return buildCommonDropdown<String>(
                                    label: "State",
                                    hint: "Select State",
                                    value: currentValue,
                                    items: uniqueStateNames,
                                    isRequired: false,
                                    getItemLabel: (s) => s,
                                    onChanged: (val) {
                                      setModalState(() {
                                        _selectedState = val;
                                        // Reset city when state changes
                                        _selectedCity = null;
                                      });
                                    },
                                    context: context,
                                  );
                                },
                              ),
                              SizedBox(height: 12.h),

                              // CITIES DROPDOWN - FIXED
                              Consumer<GetAllCitiesProvider>(
                                builder: (context, provider, _) {
                                  final cities = provider.cities;

                                  // Remove duplicate city names and ensure unique values
                                  final seen = <String>{};
                                  final uniqueCityNames = cities
                                      .map((e) => e.cityName)
                                      .where((name) => seen.add(name))
                                      .toList();

                                  // Ensure the current value exists in the unique list
                                  final currentValue =
                                      uniqueCityNames.contains(_selectedCity)
                                      ? _selectedCity
                                      : null;

                                  return buildCommonDropdown<String>(
                                    label: "City",
                                    hint: "Select City",
                                    value: currentValue,
                                    items: uniqueCityNames,
                                    isRequired: false,
                                    getItemLabel: (s) => s,
                                    onChanged: (val) {
                                      setModalState(() {
                                        _selectedCity = val;
                                      });
                                    },
                                    context: context,
                                  );
                                },
                              ),
                              SizedBox(height: 12.h),

                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Upload ID Scan (Optional)",
                                    style: AppTextStyles.baseTextStyle()
                                        .copyWith(
                                          fontWeight: FontWeight.bold,
                                          fontSize: isTablet ? 10.sp : 13.sp,
                                        ),
                                  ),
                                  SizedBox(height: 4.h),

                                  // File upload section
                                  GestureDetector(
                                    onTap: () async {
                                      // Prevent upload if ID type and number are not entered
                                      if (_selectedIdentityType == null ||
                                          _idNumberController.text
                                              .trim()
                                              .isEmpty) {
                                        ToastService.showError(
                                          context,
                                          "Please select document type and number.",
                                        );

                                        return;
                                      }

                                      FilePickerResult? result =
                                          await FilePicker.platform.pickFiles(
                                            type: FileType.custom,
                                            allowMultiple: false,
                                            allowedExtensions: [
                                              'pdf',
                                              'doc',
                                              'docx',
                                              'jpg',
                                              'jpeg',
                                              'png',
                                            ],
                                          );

                                      if (result != null &&
                                          result.files.single.path != null) {
                                        setModalState(() {
                                          selectedFile = File(
                                            result.files.single.path!,
                                          );
                                        });
                                      }
                                    },
                                    child: CustomPaint(
                                      foregroundPainter: DashedRRectPainter(
                                        color: const Color(0xffEBEBEB),
                                        strokeWidth: 1,
                                        dashLength: 7,
                                        gapLength: 4,
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                      ),
                                      child: Container(
                                        width: double.infinity,
                                        height: 80.h,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            8.r,
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              "Upload a file or drag and drop",
                                              style:
                                                  AppTextStyles.baseTextStyle()
                                                      .copyWith(
                                                        fontSize: isTablet
                                                            ? 8.sp
                                                            : 12.sp,
                                                      ),
                                            ),
                                            SizedBox(height: 4.h),
                                            Text(
                                              "PNG, JPG, PDF up to 200KB",
                                              style:
                                                  AppTextStyles.baseTextStyle()
                                                      .copyWith(
                                                        fontSize: isTablet
                                                            ? 6.sp
                                                            : 11.sp,
                                                        color: Colors.grey,
                                                      ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Show validation message if ID type/number are missing
                                  if (_selectedIdentityType == null ||
                                      _idNumberController.text
                                          .trim()
                                          .isEmpty) ...[
                                    SizedBox(height: 4.h),
                                    Text(
                                      'Please select document type and number',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontSize: isTablet ? 7.sp : 11.sp,
                                      ),
                                    ),
                                  ],

                                  // Show newly selected file OR existing API documents
                                  if (selectedFile != null ||
                                      (existingGuest != null &&
                                          existingGuest['documents'] != null &&
                                          (existingGuest['documents'] as List)
                                              .isNotEmpty &&
                                          selectedFile == null)) ...[
                                    SizedBox(height: 8.h),
                                    Padding(
                                      padding: EdgeInsets.only(bottom: 10.h),
                                      child: Container(
                                        padding: EdgeInsets.all(12.w),
                                        decoration: BoxDecoration(
                                          color: const Color(0xffF9F9F9),
                                          borderRadius: BorderRadius.circular(
                                            8.r,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xffE9E9E9),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Image.asset(
                                                  'assets/images/file.png',
                                                  width: 24.w,
                                                  height: 24.h,
                                                ),
                                                SizedBox(width: 12.w),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      if (selectedFile != null)
                                                        Text(
                                                          path.basename(
                                                            selectedFile!.path,
                                                          ),
                                                          style: AppTextStyles.baseTextStyle()
                                                              .copyWith(
                                                                fontSize:
                                                                    isTablet
                                                                    ? 8.sp
                                                                    : 13.sp,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                              ),
                                                        )
                                                      else if (existingGuest !=
                                                              null &&
                                                          existingGuest['documents'] !=
                                                              null &&
                                                          (existingGuest['documents']
                                                                  as List)
                                                              .isNotEmpty)
                                                        Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                              "${(existingGuest['documents'] as List<BookingGuestDocument>).first.documentType} Document",
                                                              style: AppTextStyles.baseTextStyle()
                                                                  .copyWith(
                                                                    fontSize:
                                                                        isTablet
                                                                        ? 8.sp
                                                                        : 13.sp,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w500,
                                                                  ),
                                                            ),
                                                            SizedBox(
                                                              height: 2.h,
                                                            ),
                                                            Text(
                                                              "ID: ${(existingGuest['documents'] as List<BookingGuestDocument>).first.idNumber}",
                                                              style: TextStyle(
                                                                fontSize:
                                                                    isTablet
                                                                    ? 7.sp
                                                                    : 11.sp,
                                                                color: Colors
                                                                    .grey[600],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                    ],
                                                  ),
                                                ),
                                                // Only show delete for newly selected files, not for existing API documents
                                                if (selectedFile != null ||
                                                    (existingGuest != null &&
                                                        existingGuest['documents'] !=
                                                            null &&
                                                        (existingGuest['documents']
                                                                as List<
                                                                  BookingGuestDocument
                                                                >)
                                                            .isNotEmpty &&
                                                        (existingGuest['documents']
                                                                as List<
                                                                  BookingGuestDocument
                                                                >)
                                                            .first
                                                            .documentUrl
                                                            .isNotEmpty))
                                                  GestureDetector(
                                                    onTap: () {
                                                      setModalState(() {
                                                        selectedFile = null;
                                                        // Also clear the documents from existing guest data to signify removal
                                                        if (existingGuest !=
                                                                null &&
                                                            existingGuest['documents'] !=
                                                                null) {
                                                          existingGuest['documents'] =
                                                              [];
                                                        }
                                                      });
                                                    },
                                                    child: Image.asset(
                                                      'assets/images/trash.png',
                                                      width: 24.w,
                                                      height: 24.h,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            SizedBox(height: 4.h),
                                            Padding(
                                              padding: EdgeInsets.only(
                                                left: 36.w,
                                              ),
                                              child: InkWell(
                                                onTap: () {
                                                  if (selectedFile != null &&
                                                      selectedFile!
                                                          .existsSync()) {
                                                    // Open local file
                                                    OpenFile.open(
                                                      selectedFile!.path,
                                                    );
                                                  } else if (existingGuest !=
                                                          null &&
                                                      existingGuest['documents'] !=
                                                          null &&
                                                      (existingGuest['documents']
                                                              as List)
                                                          .isNotEmpty) {
                                                    // Open existing API document
                                                    final document =
                                                        (existingGuest['documents']
                                                                as List<
                                                                  BookingGuestDocument
                                                                >)
                                                            .first;
                                                    final documentUrl =
                                                        "${BaseUrl.imageUrl}/${document.documentUrl}";
                                                    _viewDocument(documentUrl);
                                                  }
                                                },
                                                child: Text(
                                                  "Click to view",
                                                  style:
                                                      AppTextStyles.baseTextStyle()
                                                          .copyWith(
                                                            fontSize: isTablet
                                                                ? 8.sp
                                                                : 12.sp,
                                                            color: const Color(
                                                              0xffE85829,
                                                            ),
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              SizedBox(height: 20.h),
                              SizedBox(
                                width: double.infinity,
                                height: isTablet ? 33.h : 37.h,
                                child: ElevatedButton(
                                  onPressed: () {
                                    final name = _nameController.text.trim();
                                    final mobile = _mobileController.text
                                        .trim();
                                    bool hasError = false;

                                    if (name.isEmpty) {
                                      setModalState(
                                        () => nameError =
                                            'Full Name is required.',
                                      );
                                      hasError = true;
                                    } else {
                                      setModalState(() => nameError = null);
                                    }

                                    if (_selectedIdentityType != null &&
                                        _idNumberController.text.isNotEmpty) {
                                      final idNumber = _idNumberController.text
                                          .trim();
                                      String? validationError;

                                      switch (_selectedIdentityType) {
                                        case "Aadhar Card":
                                          // Exactly 12 digits
                                          if (!RegExp(
                                            r'^\d{12}$',
                                          ).hasMatch(idNumber)) {
                                            validationError =
                                                "Aadhar must be exactly 12 digits.";
                                          }
                                          break;

                                        case "PAN Card":
                                          // Example: ABCDE1234F
                                          if (!RegExp(
                                            r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$',
                                          ).hasMatch(idNumber.toUpperCase())) {
                                            validationError =
                                                "Invalid PAN format (e.g., ABCDE1234F).";
                                          }
                                          break;

                                        case "Passport":
                                          // 1 letter followed by 7 digits — e.g., A1234567
                                          if (!RegExp(
                                            r'^[A-PR-WY][0-9]{7}$',
                                            caseSensitive: false,
                                          ).hasMatch(idNumber)) {
                                            validationError =
                                                "Invalid Passport format (e.g., A1234567).";
                                          }
                                          break;

                                        case "Driving License":
                                          if (!RegExp(
                                            r'^[A-Z]{2}\d{2}\d{4}\d{7}$',
                                            caseSensitive: false,
                                          ).hasMatch(
                                            idNumber.replaceAll(' ', ''),
                                          )) {
                                            validationError =
                                                "Invalid Driving License format (e.g., TN0120230001234).";
                                          }
                                          break;

                                        case "Voter ID":
                                          // Example: ABC1234567 — 3 letters + 7 digits
                                          if (!RegExp(
                                            r'^[A-Z]{3}[0-9]{7}$',
                                            caseSensitive: false,
                                          ).hasMatch(idNumber)) {
                                            validationError =
                                                "Invalid Voter ID format (e.g., ABC1234567).";
                                          }
                                          break;
                                      }

                                      if (validationError != null) {
                                        setModalState(
                                          () => idError = validationError,
                                        );
                                        hasError = true;
                                      } else {
                                        setModalState(() => idError = null);
                                      }
                                    }

                                    if (mobile.length < 10) {
                                      setModalState(
                                        () => mobileError =
                                            'Please enter at least 10 digits.',
                                      );
                                      hasError = true;
                                    } else {
                                      setModalState(() => mobileError = null);
                                    }

                                    if (hasError) {
                                      return;
                                    }

                                    final guestData = {
                                      'rooms': existingGuest != null
                                          ? existingRooms // Keep existing room assignments when editing
                                          : (availableRooms.isNotEmpty
                                                ? [
                                                    availableRooms
                                                        .first['roomNumber'],
                                                  ]
                                                : []),

                                      'name': _nameController.text.trim(),
                                      'email': _emailController.text.trim(),
                                      'mobile': _mobileController.text.trim(),
                                      'dob': _dobController.text.trim(),
                                      'address': _addressController.text.trim(),

                                      'country': _selectedCountry,
                                      'state': _selectedState,
                                      'city': _selectedCity,

                                      'identityType': _selectedIdentityType,
                                      'idNumber': _idNumberController.text
                                          .trim(),

                                      // Only used for previewing image in UI; not sent to API
                                      'imagePath': selectedFile?.path,

                                      // 🔑 Critical: Only send base64 if a NEW file is uploaded
                                      'encodedDocument':
                                          (selectedFile != null &&
                                              selectedFile!.existsSync())
                                          ? base64Encode(
                                              selectedFile!.readAsBytesSync(),
                                            )
                                          : null,

                                      // Primary guest flag (preserved from existing guest)
                                      'primaryGuest':
                                          existingGuest?['primaryGuest'] ??
                                          false,

                                      // ❌ DO NOT include old 'documents' from API if uploading new file
                                      // ✅ But if you must preserve old docs when NOT uploading, conditionally include:
                                      'documents':
                                          (selectedFile != null &&
                                              selectedFile!.existsSync())
                                          ? [] // New upload → discard old API documents
                                          : (existingGuest?['documents'] ?? []),
                                    };

                                    Navigator.pop(context, guestData);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF75985E),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6.r),
                                    ),
                                  ),
                                  child: Text(
                                    existingGuest != null
                                        ? "Update"
                                        : "Confirm",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                      color: Colors.white,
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
                ),
              ),
            );
          },
        );
      },
    );
  }
}
