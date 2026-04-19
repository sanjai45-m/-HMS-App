import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/addon/addon_model.dart' as addon_model;
import '../../models/booking/get_all_booking_model.dart';
import '../../models/branch/getall_branch_details_model.dart';
import '../../models/packages/package_model.dart';
import '../../models/reservation/check_availability_model.dart';
import '../../models/room/api_room_type_model.dart';
import '../../models/room_availability/room_availability_model.dart'
    hide RoomDetail;
import '../../models/shared/room_selection_model.dart';
import '../../providers/branch/getall_branch_provider.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../providers/packages/package_provider.dart';
import '../../providers/reservation/check_availability_provider.dart';
import '../../providers/room/room_type_provider.dart';
import '../../providers/room_availability/room_availability_provider.dart';
import '../../views/addreservation/add_reservation_guest_screen.dart';
import '../../widgets/addreservation/check_in_out_card.dart';
import '../../widgets/addreservation/packages_card.dart';
import '../../widgets/addreservation/room_selection_card.dart' hide RoomType;
import '../../widgets/addreservation/select_room_type_card.dart'
    hide RoomSelection;
import '../../widgets/addreservation/steps_indicator_card.dart';

class AddReservationScreen extends StatefulWidget {
  final Booking? booking;

  const AddReservationScreen({super.key, this.booking});

  @override
  State<AddReservationScreen> createState() => _AddReservationScreenState();
}

class _AddReservationScreenState extends State<AddReservationScreen> {
  String? _selectedSource;
  late RoomAvailabilityProvider _roomAvailabilityProvider;

  final List<RoomSelectionCardData> _roomSelectionCards = [
    RoomSelectionCardData(
      selectedRoom: null,
      rooms: [
        RoomSelection(
          roomNumber: null,
          adults: 0,
          children: 0,
          extra: 0,
          selectedAddons: [],
        ),
      ],
    ),
  ];
  final PackageProvider _packageProvider = PackageProvider();
  bool _isPrefilling = false;

  final List<Package> _selectedPackages = [];
  List<ApiRoomType> _apiRoomTypes = [];
  BranchModel? _selectedBranch;
  DateTime? _checkInDate;
  DateTime? _checkOutDate;
  int _lengthOfStay = 0;

  @override
  void initState() {
    super.initState();
    _checkInDate = DateTime.now();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBranches();
      // _loadAllRooms();
      _loadPackages();
    });
    if (widget.booking != null) {
      _prefillFromBooking(widget.booking!);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _roomAvailabilityProvider = Provider.of<RoomAvailabilityProvider>(
      context,
      listen: false,
    );
  }

  void _prefillFromBooking(Booking booking) async {
    setState(() {
      _isPrefilling = true;
    });

    // Set basic booking info
    _selectedSource = booking.source.isNotEmpty ? booking.source : null;
    _checkInDate = booking.earliestCheckInDate;
    _checkOutDate = booking.latestCheckOutDate;
    _updateLengthOfStay();

    // Clear existing selections
    _selectedPackages.clear();
    _roomSelectionCards.clear();

    // Wait for room types to load first

    // Group room details by room type
    final roomDetailsByType = <int, List<RoomDetail>>{};
    for (final roomDetail in booking.roomDetails) {
      roomDetailsByType.putIfAbsent(roomDetail.roomTypeId, () => []);
      roomDetailsByType[roomDetail.roomTypeId]!.add(roomDetail);
    }

    // Create room selection cards for each room type
    for (final entry in roomDetailsByType.entries) {
      final roomTypeId = entry.key;
      final roomDetails = entry.value;

      // Find the corresponding room type from loaded room types
      final apiRoomType = _apiRoomTypes.firstWhere(
        (rt) => rt.roomTypeId == roomTypeId,
        orElse: () => _createFallbackRoomType(roomDetails.first),
      );

      final uiRoomType = apiRoomType.toUIRoomType();

      // Convert room details to room selections
      final roomSelections = roomDetails.map((roomDetail) {
        // Convert addon details to AddonModel objects
        final selectedAddons = roomDetail.addOnDetails.map((addonDetail) {
          return addon_model.AddonModel(
            addOnId: addonDetail.addOnId,
            addOnName: 'Addon ${addonDetail.addOnId}', // You might need to fetch actual names
            price: addonDetail.basedPrice,
            totalPrice: addonDetail.totalPrice,
            tax: addonDetail.taxes
                .map(
                  (tax) => addon_model.AddonTax(
                    taxId: tax.taxId,
                    taxName: tax.taxName,
                    taxPercentage: tax.taxPercentage,
                  ),
                )
                .toList(),
          );
        }).toList();

        return RoomSelection(
          roomNumber: roomDetail.roomNo,
          roomId: roomDetail.roomId,
          adults: roomDetail.noOfAdult,
          children: roomDetail.noOfChild,
          extra: 0, // You might need to map this from your data
          selectedAddons: selectedAddons,
        );
      }).toList();

      _roomSelectionCards.add(
        RoomSelectionCardData(selectedRoom: uiRoomType, rooms: roomSelections),
      );
    }

    // Prefill packages
    final List<BookingPackageDetail> allPackageDetails = booking.roomDetails
        .expand((room) => room.packageDetails)
        .toList();

    // Group packages by ID and aggregate person count
    final Map<int, List<BookingPackageDetail>> groupedPackages = {};
    for (final pkg in allPackageDetails) {
      groupedPackages.putIfAbsent(pkg.packageId, () => []).add(pkg);
    }

    groupedPackages.forEach((packageId, pkgList) {
      final firstPkg = pkgList.first;
      final totalPersons = pkgList.fold(0, (sum, p) => sum + p.totalNoOfPerson);

      _selectedPackages.add(
        Package(
          days: "${firstPkg.noOfDays} DAYS",
          title: firstPkg.packageName,
          description: "Includes $totalPersons person(s)", // Aggregated persons
          price: "₹${firstPkg.basePrice.toStringAsFixed(2)}",
          image: firstPkg.images.isNotEmpty
              ? "${BaseUrl.apiUrl}${firstPkg.images.first.imagePath}"
              : "https://picsum.photos/200/200",
          packageModel: PackageModel(
            packageId: firstPkg.packageId,
            packageName: firstPkg.packageName,
            branchId: booking.branchId,
            branchName: booking.branchName,
            packageCategoryId: 0,
            packageCategoryName: "",
            numberOfDays: firstPkg.noOfDays,
            maximumNoOfPerson: totalPersons, // Use aggregated total
            quickItinerary: "",
            packagePricePerPerson: firstPkg.basePrice,
            status: true,
            inclusions: [],
            exclusions: [],
            images: firstPkg.images
                .map(
                  (img) => PackageImage(
                    imageId: img.imageId,
                    imagePath: img.imagePath,
                  ),
                )
                .toList(),
            taxes: firstPkg.taxes
                .map(
                  (t) => PackageTax(
                    taxId: t.taxId,
                    taxPercentage: t.taxPercentage,
                    taxName: t.taxName,
                  ),
                )
                .toList(),
            discounts: [],
            taxAmount: firstPkg.taxes.fold(0.0, (sum, t) => sum + t.taxAmount),
            totalAmountWithTax: firstPkg.totalPrice,
            itinerary: [],
          ),
        ),
      );
    });

    // Set selected branch
    final branchProvider = Provider.of<GetAllBranchProvider>(
      context,
      listen: false,
    );
    final branch = branchProvider.branches.firstWhere(
      (b) => b.branchId == booking.branchId,
      orElse: () => BranchModel(
        branchId: booking.branchId,
        branchName: booking.branchName,
        branchCode: '',
        starRating: 0.0,
        countryCode: '',
        telephoneNumber: '',
        email: '',
        branchIsActive: true,
        organizationId: 1,
        organizationName: '',
        bankDetails: [],
        amenity: [],
        roomTypes: [],
        imageDetails: [],
      ),
    );

    setState(() {
      _selectedBranch = branch;
      _isPrefilling = false;
    });
  }

  // In AddReservationScreen, update the _getCustomerDetailsFromBooking method
  List<Map<String, dynamic>> _getCustomerDetailsFromBooking(Booking booking) {
    final customerDetails = <Map<String, dynamic>>[];

    // Create a map of room details for easy access
    final roomDetailsMap = <String, Map<String, dynamic>>{};
    for (final room in booking.roomDetails) {
      if (room.roomNo != null) {
        roomDetailsMap[room.roomNo!] = {
          'roomNumber': room.roomNo,
          'roomId': room.roomId,
          'roomTypeName': room.roomTypeName,
          'noOfAdult': room.noOfAdult,
          'noOfChild': room.noOfChild,
          'checkInDate': room.checkInDate,
          'checkOutDate': room.checkOutDate,
        };
      }
    }

    for (final customer in booking.customerDetails) {
      // Get rooms assigned to this customer
      final assignedRooms = _getAssignedRoomsForCustomer(customer, booking);

      // Get full room details for assigned rooms
      final roomDetails = assignedRooms.map((roomNumber) {
        return roomDetailsMap[roomNumber] ??
            {'roomNumber': roomNumber, 'roomTypeName': 'Unknown Type'};
      }).toList();

      customerDetails.add({
        'name': customer.name,
        'email': customer.email,
        'mobile': customer.mobile?.toString() ?? '',
        'gender': customer.gender,
        'dateOfBirth': customer.dateOfBirth,
        'country': customer.country,
        'state': customer.state,
        'city': customer.city,
        'address': customer.address,
        'specialRequest': customer.specialRequest,
        'primaryGuest': customer.primaryGuest,
        'customerId': customer.customerId,
        'guestDetailId': customer.guestDetailId,
        'documents': customer.documents,
        'rooms': assignedRooms,
        'roomDetails': roomDetails,
      });
    }

    return customerDetails;
  }

  bool _validateCheckOutDate() {
    if (_checkOutDate == null) {
      ToastService.showError(
        context,
        "'Please select check-out date first before selecting room type.",
      );

      return false;
    }
    return true;
  }

  // Improved room assignment logic
  List<String> _getAssignedRoomsForCustomer(
    CustomerDetail customer,
    Booking booking,
  ) {
    final assignedRooms = <String>[];

    if (customer.primaryGuest) {
      for (final room in booking.roomDetails) {
        if (room.roomNo != null) {
          assignedRooms.add(room.roomNo!);
        }
      }
    } else {
      for (final room in booking.roomDetails) {
        if (room.roomNo != null && assignedRooms.isEmpty) {
          assignedRooms.add(room.roomNo!);
          break; // Assign one room to secondary guest
        }
      }
    }

    return assignedRooms;
  }

  // Create a fallback room type if the actual one isn't found
  ApiRoomType _createFallbackRoomType(RoomDetail roomDetail) {
    return ApiRoomType(
      roomTypeId: roomDetail.roomTypeId,
      roomTypeName: roomDetail.roomTypeName,
      description: roomDetail.roomTypeName,
      adultCount: roomDetail.noOfAdult,
      childCount: roomDetail.noOfChild,
      basePrice: roomDetail.basePrice,
      taxAmount: roomDetail.taxes.fold(0.0, (sum, tax) => sum + tax.taxAmount),
      branchId: widget.booking?.branchId ?? 0,
      branchName: widget.booking?.branchName ?? '',
      squareFeet: '0',
      status: true,
      totalAmount: roomDetail.totalPrice,
      totalRooms: 1,
      images: [],
      taxes: roomDetail.taxes
          .map(
            (tax) => RoomTypeTax(
              taxId: tax.taxId,
              taxName: tax.taxName,
              taxPercentage: tax.taxPercentage,
              taxAmount: tax.taxAmount,
            ),
          )
          .toList(),
      roomTypeAmenity: [],
      addon: [],
    );
  }

  Future<void> _loadPackages({int? branchId}) async {
    final success = await _packageProvider.fetchAllPackages(branchId: branchId);

    if (!success && mounted) {
      ToastService.showError(
        context,
        'Failed to load packages: ${_packageProvider.errorMessage}',
      );
    }
  }

  Future<void> _loadBranches() async {
    final branchProvider = Provider.of<GetAllBranchProvider>(
      context,
      listen: false,
    );
    final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
      context,
      listen: false,
    );

    final success = await branchProvider.fetchAllBranches();
    if (success && mounted) {
      if (branchProvider.branches.isNotEmpty) {
        // Decide your default branch logic:
        // Option 1: Use .last (as you currently do)
        final defaultBranch = branchProvider.branches.first;
        // IMPORTANT: Sync with global SelectedBranchProvider
        if (!selectedBranchProvider.isInitialized ||
            selectedBranchProvider.selectedBranch == null) {
          selectedBranchProvider.setSelectedBranch(defaultBranch);
        }

        // Keep local state in sync
        setState(() {
          _selectedBranch = defaultBranch;
        });
      }
    } else if (mounted) {
      ToastService.showError(
        context,
        'Failed to load branches: ${branchProvider.errorMessage}',
      );
    }
  }
  // Future<void> _loadAllRooms() async {
  //   final roomsProvider = Provider.of<GetAllRoomsProvider>(
  //     context,
  //     listen: false,
  //   );
  //
  //   final success = await roomsProvider.fetchAllRoomsWithDetails(
  //     baseUrl: BaseUrl.apiUrl,
  //   );
  //
  //   if (!success && mounted) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text('Failed to load rooms: ${roomsProvider.errorMessage}'),
  //         backgroundColor: Colors.red,
  //       ),
  //     );
  //   }
  // }
  //
  //
  //
  // Future<void> _loadRoomTypes(int branchId) async {
  //   final roomTypeProvider = Provider.of<RoomTypeProvider>(
  //     context,
  //     listen: false,
  //   );
  //
  //   final success = await roomTypeProvider.fetchAllRoomTypes(
  //     branchId: branchId,
  //   );
  //
  //   if (success && mounted) {
  //     setState(() {
  //       _apiRoomTypes = roomTypeProvider.roomTypes;
  //     });
  //   } else if (mounted) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text(
  //           'Failed to load room types: ${roomTypeProvider.errorMessage}',
  //         ),
  //         backgroundColor: Colors.red,
  //       ),
  //     );
  //   }
  // }

  List<RoomType> get _uiRoomTypes {
    if (_roomAvailabilityProvider.roomAvailabilityData == null) {
      return [];
    }

    return _roomAvailabilityProvider.roomAvailabilityData!.availableCount.map((
      availableRoomType,
    ) {
      // Calculate discount percentage (take the first discount if available)
      double? discountPercentage;
      if (availableRoomType.discountDetails.isNotEmpty) {
        discountPercentage =
            availableRoomType.discountDetails.first.discountPercentage;
      }

      return RoomType(
        id: availableRoomType.roomTypeId.toString(),
        title: availableRoomType.roomTypeName,
        subtitle: availableRoomType.description,
        imageAsset: availableRoomType.images.isNotEmpty
            ? "${BaseUrl.apiUrl}${availableRoomType.images.first.imagePath}"
            : "https://picsum.photos/200/200",
        discountPercentage: discountPercentage, // Add discount percentage
        apiRoomType: ApiRoomType(
          roomTypeId: availableRoomType.roomTypeId,
          roomTypeName: availableRoomType.roomTypeName,
          description: availableRoomType.description,
          adultCount: availableRoomType.adultCount,
          childCount: availableRoomType.childCount,
          basePrice: availableRoomType.basePrice,
          taxAmount: availableRoomType.taxAmount,
          branchId: availableRoomType.branchId,
          branchName: availableRoomType.branchName,
          squareFeet: availableRoomType.squareFeet,
          status: availableRoomType.status,
          totalAmount: availableRoomType.totalAmount,
          totalRooms: availableRoomType.totalAvalableRooms,
          images: availableRoomType.images
              .map(
                (img) => RoomTypeImage(
                  imageId: img.imageId,
                  imagePath: img.imagePath,
                ),
              )
              .toList(),
          taxes: availableRoomType.taxDetails
              .map(
                (tax) => RoomTypeTax(
                  taxId: tax.taxId,
                  taxName: tax.taxName,
                  taxPercentage: tax.taxPercentage,
                  taxAmount: tax.amount,
                ),
              )
              .toList(),
          roomTypeAmenity: availableRoomType.roomTypeAmenity
              .map(
                (amenity) => RoomTypeAmenity(
                  amenityId: amenity.amenityId,
                  amenityName: amenity.amenityName,
                  imagePath: amenity.imagePath,
                  amenityStatus: amenity.amenityStatus,
                ),
              )
              .toList(),
          addon: availableRoomType.addon
              .map(
                (addon) => RoomTypeAddon(
                  addOnId: addon.addOnId,
                  addOnName: addon.addOnName,
                  description: addon.description,
                  price: addon.price,
                  addOnTaxAmount: addon.addOnTaxAmount,
                  totalPrice: addon.totalPrice,
                  roomPricewithExcludedTax: addon.roomPricewithExcludedTax,
                  totalPriceWithRoom: addon.totalPriceWithRoom,
                  tax: addon.tax
                      .map(
                        (tax) => RoomTypeTax(
                          taxId: tax.taxId,
                          taxName: tax.taxName,
                          taxPercentage: tax.taxPercentage,
                          taxAmount: tax.taxAmount,
                        ),
                      )
                      .toList(),
                ),
              )
              .toList(),
        ),
      );
    }).toList();
  }

  // Update _onBranchChanged to clear room availability data
  void _onBranchChanged(BranchModel? newBranch) {
    if (newBranch != null) {
      setState(() {
        _selectedBranch = newBranch;
        // Clear previous room availability data when branch changes
        _roomAvailabilityProvider.clearData();
      });
      _loadPackages(branchId: newBranch.branchId);
    }
  }

  void _addNewRoomSelectionCard() {
    setState(() {
      _roomSelectionCards.add(
        RoomSelectionCardData(
          selectedRoom: null,
          rooms: [
            RoomSelection(
              roomNumber: null,
              adults: 0,
              children: 0,
              extra: 0,
              selectedAddons: [],
            ),
          ],
        ),
      );
    });
  }

  void _removeRoomSelectionCard(int index) {
    if (_roomSelectionCards.length > 1) {
      setState(() {
        _roomSelectionCards.removeAt(index);
      });
    }
  }

  void _onRoomSelected(int cardIndex, RoomType? room) {
    setState(() {
      _roomSelectionCards[cardIndex].selectedRoom = room;
      _roomSelectionCards[cardIndex].rooms = [
        RoomSelection(
          roomNumber: null,
          adults: 0,
          children: 0,
          extra: 0,
          selectedAddons: [],
        ),
      ];
    });
  }

  void _onRoomsChanged(int cardIndex, List<RoomSelection> updatedRooms) {
    setState(() {
      _roomSelectionCards[cardIndex].rooms = updatedRooms;
    });
  }

  void _openPackages(BuildContext context) async {
    final selectedPackage = await showModalBottomSheet<Package>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PackagesBottomSheet(
        packageProvider: _packageProvider,
        selectedBranch: _selectedBranch,
      ),
    );

    if (selectedPackage != null) {
      final already = _selectedPackages.any(
        (p) =>
            p.packageModel?.packageId ==
            selectedPackage.packageModel?.packageId,
      );
      if (!already) {
        setState(() {
          _selectedPackages.add(selectedPackage);
        });
      } else {
        ToastService.show(
          context: context,
          message: '${selectedPackage.title} already added',
          imagePath: "assets/images/warning.png",
        );
      }
    }
  }

  void _updateLengthOfStay() {
    if (_checkInDate != null && _checkOutDate != null) {
      final checkIn = DateTime(
        _checkInDate!.year,
        _checkInDate!.month,
        _checkInDate!.day,
      );
      final checkOut = DateTime(
        _checkOutDate!.year,
        _checkOutDate!.month,
        _checkOutDate!.day,
      );

      final difference = checkOut.difference(checkIn).inDays;
      _lengthOfStay = difference > 0 ? difference : 0;
    } else {
      _lengthOfStay = 0;
    }
  }

  void _removePackageAt(int index) {
    setState(() {
      _selectedPackages.removeAt(index);
    });
  }

  Set<String> _getOccupiedRoomNumbersExcluding({String? exclude}) {
    final Set<String> occupied = {};
    for (final card in _roomSelectionCards) {
      for (final room in card.rooms) {
        if (room.roomNumber != null && room.roomNumber != exclude) {
          occupied.add(room.roomNumber!);
        }
      }
    }
    return occupied;
  }

  // In your AddReservationScreen, update the room selection methods:

  void _onOpenRoomNumber(int cardIndex, int roomIndex) async {
    final selectedRoomType = _roomSelectionCards[cardIndex].selectedRoom;
    if (selectedRoomType == null) {
      ToastService.showError(context, 'Please select a room type first');

      return;
    }

    // Get room availability provider
    final roomAvailabilityProvider = Provider.of<RoomAvailabilityProvider>(
      context,
      listen: false,
    );

    if (roomAvailabilityProvider.roomAvailabilityData == null) {
      ToastService.showError(context, 'No room availability data found');

      return;
    }

    final roomTypeId = int.parse(selectedRoomType.id);
    final availableRoomType = roomAvailabilityProvider
        .roomAvailabilityData!
        .availableCount
        .firstWhere((roomType) => roomType.roomTypeId == roomTypeId);

    final currentRoomNumber =
        _roomSelectionCards[cardIndex].rooms[roomIndex].roomNumber;
    final excluded = _getOccupiedRoomNumbersExcluding(
      exclude: currentRoomNumber,
    );

    final selection = await showRoomSelectionBottomSheet(
      context,
      _roomSelectionCards[cardIndex].rooms[roomIndex],
      selectedRoomTypeId: roomTypeId,
      branchId: _selectedBranch?.branchId,
      excludedRoomNumbers: excluded,
      availableRooms: availableRoomType.roomDetails,
      availableAddons: availableRoomType.addon,
      roomAvailabilityData:
          roomAvailabilityProvider.roomAvailabilityData!, // ✅ ADD THIS
    );

    _handleRoomSelection(cardIndex, roomIndex, selection);
  }

  Set<String> get _occupiedRoomNumbers {
    final Set<String> occupied = {};
    for (final card in _roomSelectionCards) {
      for (final room in card.rooms) {
        if (room.roomNumber != null) {
          occupied.add(room.roomNumber!);
        }
      }
    }
    return occupied;
  }

  void _handleRoomSelection(
    int cardIndex,
    int roomIndex,
    Map<String, dynamic>? selection,
  ) {
    debugPrint('Selection data received: $selection');

    if (selection != null) {
      List<addon_model.AddonModel> selectedAddons = [];

      if (selection["addons"] != null && selection["addons"] is List) {
        final dynamicAddons = selection["addons"] as List;
        selectedAddons = dynamicAddons
            .whereType<addon_model.AddonModel>()
            .toList();
      }

      debugPrint('Processed Addons: ${selectedAddons.length}');

      setState(() {
        _roomSelectionCards[cardIndex].rooms[roomIndex] =
            _roomSelectionCards[cardIndex].rooms[roomIndex].copyWith(
              roomNumber: selection["room"],
              roomId: selection["roomId"],
              adults: selection["adults"] ?? 0,
              children: selection["children"] ?? 0,
              selectedAddons: selectedAddons,
            );
      });

      final updatedRoom = _roomSelectionCards[cardIndex].rooms[roomIndex];
      print('Updated Room State:');
      print('  Room Number: ${updatedRoom.roomNumber}');
      print('  Room ID: ${updatedRoom.roomId}'); // Debug roomId
      print('  Adults: ${updatedRoom.adults}');
      print('  Children: ${updatedRoom.children}');
      print('  Addons Count: ${updatedRoom.selectedAddons.length}');
    } else {
      print('Selection is null!');
    }
  }

  List<RoomType> _getAlreadySelectedRoomTypes(int currentCardIndex) {
    final selectedRoomTypes = <RoomType>[];

    for (int i = 0; i < _roomSelectionCards.length; i++) {
      if (i != currentCardIndex) {
        final selectedRoom = _roomSelectionCards[i].selectedRoom;
        if (selectedRoom != null) {
          selectedRoomTypes.add(selectedRoom);
        }
      }
    }

    return selectedRoomTypes;
  }

  void _addRoomInCard(int cardIndex) {
    setState(() {
      _roomSelectionCards[cardIndex].rooms.add(
        RoomSelection(
          roomNumber: null,
          adults: 0,
          children: 0,
          extra: 0,
          selectedAddons: [],
        ),
      );
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final roomIndex = _roomSelectionCards[cardIndex].rooms.length - 1;
      _onOpenRoomNumber(cardIndex, roomIndex);
    });
  }

  List<Map<String, dynamic>> _getPrefillRoomDetails() {
    final roomDetails = <Map<String, dynamic>>[];

    for (final card in _roomSelectionCards) {
      for (final room in card.rooms) {
        if (room.roomNumber != null) {
          roomDetails.add({
            'roomNumber': room.roomNumber,
            'roomId': room.roomId,
            'roomType': card.selectedRoom?.title ?? 'Unknown Type',
            'roomTypeId': card.selectedRoom?.id,
            'adults': room.adults,
            'children': room.children,
            'extra': room.extra,
            'selectedAddons': room.selectedAddons,
            'roomTypeDetails': card.selectedRoom?.apiRoomType,
          });
        }
      }
    }

    return roomDetails;
  }

  @override
  Widget build(BuildContext context) {
    final roomTypeProvider = Provider.of<RoomTypeProvider>(context);
    final branchProvider = Provider.of<GetAllBranchProvider>(context);
    final roomAvailabilityProvider = Provider.of<RoomAvailabilityProvider>(
      context,
    );

    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: PreferredSize(
            preferredSize: Size.fromHeight(kToolbarHeight + 10.h),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 3,
                    offset: Offset(0, 1),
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
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.booking != null
                          ? 'Check-In Reservation'
                          : 'Create Reservation',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 14.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    _buildBranchDropdown(branchProvider, isTablet),
                  ],
                ),
                centerTitle: true,
              ),
            ),
          ),

          body: branchProvider.isLoading || roomAvailabilityProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : branchProvider.errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Error: ${branchProvider.errorMessage}'),
                      SizedBox(height: 16.h),
                      ElevatedButton(
                        onPressed: _loadBranches,
                        child: Text('Retry'),
                      ),
                    ],
                  ),
                )
              : roomAvailabilityProvider.errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Error: ${roomAvailabilityProvider.errorMessage}'),
                      SizedBox(height: 16.h),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StepsIndicatorCard(currentStep: 1),
                      CheckInOutCard(
                        selectedSource: _selectedSource,
                        onSourceChanged: (source) {
                          setState(() => _selectedSource = source);
                        },
                        onCheckInChanged: (dateTime) {
                          setState(() {
                            _checkInDate = dateTime;
                            if (_checkOutDate != null &&
                                _checkOutDate!.isBefore(_checkInDate!)) {
                              _checkOutDate = null;
                            }
                            _updateLengthOfStay();
                          });
                        },
                        onCheckOutChanged: (dateTime) async {
                          setState(() {
                            _checkOutDate = dateTime;
                            _updateLengthOfStay();
                          });

                          // Trigger room availability check after state update
                          if (dateTime != null &&
                              _checkInDate != null &&
                              _selectedBranch != null) {
                            WidgetsBinding.instance.addPostFrameCallback((
                              _,
                            ) async {
                              final roomAvailabilityProvider =
                                  Provider.of<RoomAvailabilityProvider>(
                                    context,
                                    listen: false,
                                  );

                              print('🔍 Checking room availability...');
                              print(
                                '📍 Branch ID: ${_selectedBranch!.branchId}',
                              );
                              print('📅 Check-in: $_checkInDate');
                              print('📅 Check-out: $dateTime');

                              final success = await roomAvailabilityProvider
                                  .checkRoomAvailability(
                                    branchId: _selectedBranch!.branchId,
                                    checkInDate: _checkInDate!,
                                    checkOutDate: dateTime,
                                  );

                              if (success) {
                                print('✅ Room availability check SUCCESS');
                                print(
                                  '📊 Available rooms: ${roomAvailabilityProvider.roomAvailabilityData?.availableCountInNumber}',
                                );
                                print(
                                  '💬 Message: ${roomAvailabilityProvider.roomAvailabilityData?.message}',
                                );
                                print(
                                  '🔄 Is Available: ${roomAvailabilityProvider.roomAvailabilityData?.isAvailable}',
                                );

                                // Print detailed room information
                                roomAvailabilityProvider
                                    .roomAvailabilityData
                                    ?.availableCount
                                    .forEach((roomType) {
                                      print('''
🏨 Room Type: ${roomType.roomTypeName}
   Available Rooms: ${roomType.totalAvalableRooms}
   Base Price: ₹${roomType.basePrice}
   Total Amount: ₹${roomType.totalAmount}
   Clean Rooms: ${roomType.cleanRooms.length}
   Room Numbers: ${roomType.roomDetails.map((r) => '${r.roomNo} (${r.roomStatus})').join(', ')}
''');
                                    });
                              } else {
                                print('❌ Room availability check FAILED');
                                print(
                                  '🚨 Error: ${roomAvailabilityProvider.errorMessage}',
                                );
                              }
                            });
                          }
                        },
                        checkInDate: _checkInDate,
                        checkOutDate: _checkOutDate,
                        lengthOfStay: _lengthOfStay,
                        selectedBranch: _selectedBranch, // Add this line
                      ),
                      ..._roomSelectionCards.asMap().entries.map((entry) {
                        final index = entry.key;
                        final cardData = entry.value;
                        return Column(
                          children: [
                            SelectRoomTypeCard(
                              key: ValueKey('room_card_$index'),
                              selectedRoom: cardData.selectedRoom,
                              roomTypes:
                                  _uiRoomTypes, // This now comes from availability API
                              onRoomSelected: (room) =>
                                  _onRoomSelected(index, room),
                              rooms: cardData.rooms,
                              onRoomsChanged: (rooms) =>
                                  _onRoomsChanged(index, rooms),
                              onOpenRoomNumber: (roomIndex) =>
                                  _onOpenRoomNumber(index, roomIndex),
                              onAddRoom: () => _addRoomInCard(index),
                              onAddRoomSelectionCard: _addNewRoomSelectionCard,
                              onRemoveRoomSelectionCard: () =>
                                  _removeRoomSelectionCard(index),
                              showRemoveButton: _roomSelectionCards.length > 1,
                              cardIndex: index,
                              isLastCard:
                                  index == _roomSelectionCards.length - 1,
                              alreadySelectedRoomTypes:
                                  _getAlreadySelectedRoomTypes(index),
                              isPrefilled: widget.booking != null,
                              validateCheckOutDate: () =>
                                  _checkOutDate != null, // Add this validation
                            ),
                            SizedBox(height: 4.h),
                          ],
                        );
                      }).toList(),

                      SizedBox(height: 2.h),
                      Padding(
                        padding: EdgeInsets.fromLTRB(8.w, 0.h, 8.w, 0.h),
                        child: Container(
                          margin: EdgeInsets.symmetric(horizontal: 8.w),
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 1.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8.r),
                            boxShadow: [
                              const BoxShadow(
                                color: Color(0x0D000000),
                                blurRadius: 32,
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "PACKAGES",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  if (_selectedPackages.isEmpty)
                                    TextButton.icon(
                                      onPressed: () => _openPackages(context),
                                      icon: Container(
                                        padding: EdgeInsets.all(3.w),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF2EB590),

                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.add,
                                          size: 13.sp,
                                          color: Colors.white,
                                        ),
                                      ),
                                      label: Text(
                                        "Add Package",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              if (_selectedPackages.isNotEmpty) ...[
                                SizedBox(height: 8.h),
                                Column(
                                  children: List.generate(
                                    _selectedPackages.length,
                                    (index) {
                                      final pkg = _selectedPackages[index];
                                      return Container(
                                        margin: EdgeInsets.only(bottom: 10.h),
                                        padding: EdgeInsets.all(8.w),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            5.r,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Color(
                                                0x0D000000,
                                              ), // #0000000D
                                              blurRadius: 32,
                                              offset: Offset(0, 0),
                                              spreadRadius: 0,
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8.r),
                                              child: Builder(
                                                builder: (context) {
                                                  print(
                                                    "images are  ${pkg.image}",
                                                  );
                                                  return Image.network(
                                                    pkg.image!,
                                                    width: isTablet
                                                        ? 45.w
                                                        : 40.w,
                                                    height: isTablet
                                                        ? 45.w
                                                        : 40.w,
                                                    fit: BoxFit.cover,
                                                    errorBuilder:
                                                        (_, __, ___) =>
                                                            Container(
                                                              width: isTablet
                                                                  ? 50.w
                                                                  : 64.w,
                                                              height: isTablet
                                                                  ? 50.w
                                                                  : 64.w,
                                                              color: Colors
                                                                  .grey[200],
                                                            ),
                                                  );
                                                },
                                              ),
                                            ),
                                            SizedBox(width: 12.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    pkg.days!,
                                                    style: TextStyle(
                                                      color: Colors.purple,
                                                      fontSize: isTablet
                                                          ? 8.sp
                                                          : 11.sp,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  SizedBox(height: 2.h),
                                                  Text(
                                                    pkg.title!,
                                                    style: TextStyle(
                                                      fontSize: isTablet
                                                          ? 10.sp
                                                          : 13.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                  SizedBox(height: 2.h),
                                                  Text(
                                                    pkg.description!,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: isTablet
                                                          ? 10.sp
                                                          : 11.sp,
                                                      color: Colors.grey[600],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                GestureDetector(
                                                  onTap: () =>
                                                      _removePackageAt(index),
                                                  child: Row(
                                                    children: [
                                                      Image.asset(
                                                        'assets/images/delete_icon.png',
                                                        height: isTablet
                                                            ? 14.w
                                                            : 18.w,
                                                        width: isTablet
                                                            ? 14.w
                                                            : 18.w,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                SizedBox(height: 6.h),
                                                Text(
                                                  pkg
                                                      .packageModel!
                                                      .packagePricePerPerson
                                                      .toString(),
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 13.sp,
                                                    fontWeight: FontWeight.w600,
                                                    color: Color(0xFF14BA6D),
                                                  ),
                                                ),
                                                Text(
                                                  "Per Person",
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 11.sp,
                                                    color: const Color(
                                                      0xFF667085,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 4.h),
                    ],
                  ),
                ),
          bottomNavigationBar: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(color: Colors.white),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: isTablet ? 30.h : 38.h,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF75985E),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            isTablet ? 5.r : 8.r,
                          ),
                        ),
                      ),
                      onPressed: () async {
                        if (_checkInDate == null || _checkOutDate == null) {
                          ToastService.showError(
                            context,
                            'Please select check-in and check-out dates.',
                          );

                          return;
                        }

                        if (_selectedSource == null ||
                            _selectedSource!.isEmpty) {
                          ToastService.showError(
                            context,
                            'Please select a booking source.',
                          );

                          return;
                        }

                        if (_roomSelectionCards.any(
                          (card) => card.selectedRoom == null,
                        )) {
                          ToastService.showError(
                            context,
                            'Please select a room type for all rooms.',
                          );

                          return;
                        }

                        if (_roomSelectionCards.any(
                          (card) =>
                              card.rooms.any((room) => room.roomNumber == null),
                        )) {
                          ToastService.showError(
                            context,
                            'Please select a room for all selections.',
                          );

                          return;
                        }

                        final Map<int, List<RoomSelection>> groupedByRoomType =
                            {};

                        for (var card in _roomSelectionCards) {
                          if (card.selectedRoom != null) {
                            final int roomTypeId = int.parse(
                              card.selectedRoom!.id,
                            );
                            groupedByRoomType.putIfAbsent(roomTypeId, () => []);
                            groupedByRoomType[roomTypeId]!.addAll(card.rooms);
                          }
                        }

                        final List<CheckAvailabilityRoomDetail> roomDetails =
                            groupedByRoomType.entries.map((entry) {
                              final int roomTypeId = entry.key;
                              final List<RoomSelection> sameRooms = entry.value;

                              final int noOfRooms = sameRooms.length;
                              final int totalAdults = sameRooms.fold(
                                0,
                                (sum, r) => sum + r.adults,
                              );
                              final int totalChildren = sameRooms.fold(
                                0,
                                (sum, r) => sum + r.children,
                              );

                              return CheckAvailabilityRoomDetail(
                                roomId: roomTypeId,
                                noOfRooms: noOfRooms,
                                noOfAdults: totalAdults,
                                noOfChildren: totalChildren,
                              );
                            }).toList();

                        final checkAvailabilityModel = CheckAvailabilityModel(
                          checkInDate: DateFormat(
                            "yyyy-MM-dd",
                          ).format(_checkInDate!),
                          checkOutDate: DateFormat(
                            "yyyy-MM-dd",
                          ).format(_checkOutDate!),
                          roomDetails: roomDetails,
                        );

                        final checkAvailabilityProvider =
                            Provider.of<CheckAvailabilityProvider>(
                              context,
                              listen: false,
                            );
                        final success = await checkAvailabilityProvider
                            .checkAvailability(checkAvailabilityModel);

                        if (!mounted) return;

                        if (success) {
                          if (checkAvailabilityProvider.isAvailable) {
                            final reservationData = {
                              'roomSelections': _roomSelectionCards,
                              'selectedPackages': _selectedPackages,
                              'selectedBranch': _selectedBranch,
                              'selectedSource': _selectedSource,
                              'checkInDate': _checkInDate,
                              'checkOutDate': _checkOutDate,
                              'lengthOfStayNights': _lengthOfStay,
                            };

                            // Get customer details from booking if available
                            List<Map<String, dynamic>> guestDetails = [];
                            if (widget.booking != null) {
                              guestDetails = _getCustomerDetailsFromBooking(
                                widget.booking!,
                              );
                            }

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddReservationGuestScreen(
                                  reservationData: reservationData,
                                  prefillGuestDetails:
                                      guestDetails, // Pass the prefill data
                                  prefillRoomDetails:
                                      _getPrefillRoomDetails(), // Add this
                                  existingBooking: widget
                                      .booking, // Pass the existing booking
                                ),
                              ),
                            );
                          } else {
                            ToastService.showError(
                              context,
                              checkAvailabilityProvider.error ??
                                  "Failed to check availability. Please try again.",
                            );
                          }
                        } else {
                          ToastService.showError(
                            context,
                            checkAvailabilityProvider.error ??
                                "Failed to check availability. Please try again.",
                          );
                        }
                      },
                      child: Text(
                        "Assign Guest for Rooms",
                        style: TextStyle(
                          fontSize: isTablet ? 13.sp : 15.sp,
                          color: Colors.white,
                        ),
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
  }

  Widget _buildBranchDropdown(
    GetAllBranchProvider branchProvider,
    bool isTablet,
  ) {
    return DropdownButton<BranchModel>(
      value: _selectedBranch,
      icon: const SizedBox.shrink(), // Remove the dropdown icon
      elevation: 8,
      style: TextStyle(
        fontSize: isTablet ? 6.sp : 11.sp,
        color: const Color(0xFF75985E),
      ),
      underline: Container(height: 0), // Remove default underline
      isDense: true,
      onChanged: _onBranchChanged,
      alignment: AlignmentDirectional.center,
      items: branchProvider.branches.map<DropdownMenuItem<BranchModel>>((
        BranchModel branch,
      ) {
        return DropdownMenuItem<BranchModel>(
          value: branch,
          child: Text(
            branch.branchName,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: isTablet ? 6.sp : 12.sp,
              color: Colors.black,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class RoomType {
  final String id;
  final String title;
  final String subtitle;
  final String imageAsset;
  final ApiRoomType? apiRoomType;
  final double? discountPercentage; // Add this

  RoomType({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    this.apiRoomType,
    this.discountPercentage, // Add this
  });
}

class RoomSelectionCardData {
  RoomType? selectedRoom;
  List<RoomSelection> rooms;

  RoomSelectionCardData({required this.selectedRoom, required this.rooms});
}

// Add these extension methods or helper functions
extension RoomAvailabilityConverter on AvailableRoomType {
  ApiRoomType toApiRoomType() {
    return ApiRoomType(
      roomTypeId: roomTypeId,
      roomTypeName: roomTypeName,
      description: description,
      adultCount: adultCount,
      childCount: childCount,
      basePrice: basePrice,
      taxAmount: taxAmount,
      branchId: branchId,
      branchName: branchName,
      squareFeet: squareFeet,
      status: status,
      totalAmount: totalAmount,
      totalRooms: totalAvalableRooms,
      images: images
          .map(
            (img) =>
                RoomTypeImage(imageId: img.imageId, imagePath: img.imagePath),
          )
          .toList(),
      taxes: taxDetails
          .map(
            (tax) => RoomTypeTax(
              taxId: tax.taxId,
              taxName: tax.taxName,
              taxPercentage: tax.taxPercentage,
              taxAmount: tax.amount,
            ),
          )
          .toList(),
      roomTypeAmenity: roomTypeAmenity
          .map(
            (amenity) => RoomTypeAmenity(
              amenityId: amenity.amenityId,
              amenityName: amenity.amenityName,
              imagePath: amenity.imagePath,
              amenityStatus: amenity.amenityStatus,
            ),
          )
          .toList(),
      addon: addon
          .map(
            (addon) => RoomTypeAddon(
              addOnId: addon.addOnId,
              addOnName: addon.addOnName,
              description: addon.description,
              price: addon.price,
              addOnTaxAmount: addon.addOnTaxAmount,
              totalPrice: addon.totalPrice,
              roomPricewithExcludedTax: addon.roomPricewithExcludedTax,
              totalPriceWithRoom: addon.totalPriceWithRoom,
              tax: addon.tax
                  .map(
                    (tax) => RoomTypeTax(
                      taxId: tax.taxId,
                      taxName: tax.taxName,
                      taxPercentage: tax.taxPercentage,
                      taxAmount: tax.taxAmount,
                    ),
                  )
                  .toList(),
            ),
          )
          .toList(),
    );
  }
}

extension AddonConverter on Addon {
  addon_model.AddonModel toAddonModel() {
    return addon_model.AddonModel(
      addOnId: addOnId,
      addOnName: addOnName,
      description: description,
      price: price,
      totalPrice: totalPrice,
      tax: tax.isNotEmpty
          ? tax
                .map(
                  (t) => addon_model.AddonTax(
                    taxId: t.taxId,
                    taxName: t.taxName,
                    taxPercentage: t.taxPercentage,
                  ),
                )
                .toList()
          : null, // Pass null if the tax list is empty
    );
  }
}
