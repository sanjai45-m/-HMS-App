import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../models/addon/addon_model.dart';
import '../../models/booking/get_all_booking_model.dart';
import '../../models/booking/update_booking_model.dart';
import '../../models/branch/getall_branch_details_model.dart';
import '../../models/reservation/create_reservation_request.dart';
import '../../providers/booking/getall_booking_provider.dart';
import '../../providers/booking/new_getall_booking_provider.dart';
import '../../providers/booking/update_booking_provider.dart';
import '../../providers/reservation/create_reservation_provider.dart';
import '../../widgets/addreservation/packages_card.dart';
import '../../widgets/addreservation/steps_indicator_card.dart';
import '../reservation_management/check_in_list_screen.dart';
import '../reservation_management/latest_reservation/latest_reservation_list_screen.dart';
import '../reservation_management/latest_reservation/new_checkin_list_screen.dart';
import '../reservation_management/reservation_list_screen.dart';
import 'add_reservation_screen.dart';

class ConfirmationScreen extends StatefulWidget {
  final Map<String, dynamic> reservationData;
  final List<Map<String, dynamic>> guestDetails;
  final Booking? existingBooking;
  final double totalPaidAmount;
  final String specialRequest;

  const ConfirmationScreen({
    super.key,
    required this.reservationData,
    required this.guestDetails,
    this.existingBooking,
    this.totalPaidAmount = 0.0,
    this.specialRequest = "",
  });

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen> {
  final NumberFormat _currency = NumberFormat.currency(
    symbol: '₹',
    decimalDigits: 2,
  );
  final TextEditingController _billToController = TextEditingController();
  final TextEditingController _discountController = TextEditingController(
    text: '0',
  );
  final TextEditingController _specialRequestsController =
      TextEditingController();
  final TextEditingController _partialPaymentController =
      TextEditingController();

  double _discountPercent = 0.0;
  bool _isLoading = false; // Add this line

  final Map<String, bool> _isRoomTaxExpanded = {};
  String _selectedPaymentMethod = 'cash';
  String _selectedPaymentState = 'pending';
  bool _isCheckedIn = false;

  bool _isTaxExpanded = false; // State for the tax expansion tile
  bool _showGuestDetails = true; // State to toggle guest details visibility
  bool _showRoomCharges = true; // State to toggle room charges visibility
  bool _showPackages = true; // State to toggle packages visibility
  final List<String> _paymentMethods = ['cash', 'card', 'upi'];
  final List<String> _paymentStates = ['paid', 'not paid', 'pending'];
  final Map<String, bool> _checkInStatusOptions = {
    'Check-in': true,
    'Check-out': false,
  };
  int selectedIndex = 2; // Default "Pay at Checkout"

  final List<String> options = [
    'Pay in full',
    'Partial Payment',
    'Pay at Checkout',
  ];

  String? _selectedSource; // Store the selected source
  bool get _isEditMode => widget.existingBooking != null;
  late double _paidAtCheckin;

  @override
  void initState() {
    super.initState();
    _selectedSource = widget.reservationData['selectedSource'] as String?;

    _paidAtCheckin = widget.totalPaidAmount;
    _specialRequestsController.text = widget.specialRequest;
    if (_isEditMode) {
      _initializeWithExistingBooking();
    }
    // Print room IDs
    final roomSelections =
        widget.reservationData['roomSelections']
            as List<RoomSelectionCardData>?;
    if (roomSelections != null) {
      for (final card in roomSelections) {
        for (final room in card.rooms) {}
      }
    }

    // _billToController.text = widget.guestDetails.isNotEmpty
    //     ? widget.guestDetails[0]['fullName'] ?? ''
    //     : '';

    // If not in edit mode, initialize the partial payment field to 0.
    // If in edit mode, the _autoSelectPaymentOption will handle setting the correct value.
    if (!_isEditMode) {
      _partialPaymentController.text = '0';
    }
  }

  void _initializeWithExistingBooking() {
    final booking = widget.existingBooking!;

    // Set bill to (critical fix)
    if (booking.billTo != null && booking.billTo!.isNotEmpty) {
      _billToController.text = booking.billTo!;
    } else if (booking.bookedBy != null && booking.bookedBy!.isNotEmpty) {
      // Fallback to bookedBy if billTo is missing
      _billToController.text = booking.bookedBy!;
    } else {
      // Ultimate fallback: use primary guest name
      final primaryGuest = booking.primaryGuest;
      if (primaryGuest != null) {
        _billToController.text = primaryGuest.name;
      }
    }

    // Set payment status based on existing booking
    if (booking.paymentStatus != null) {
      _selectedPaymentState = booking.paymentStatus!.toLowerCase();
    }

    // Set payment type
    if (booking.paymentType != null) {
      _selectedPaymentMethod = booking.paymentType!.toLowerCase();
    }

    // Set special request - FIX: Always set from existing booking
    if (booking.specialRequest.isNotEmpty) {
      _specialRequestsController.text = booking.specialRequest;
    } else {
      _specialRequestsController.text = "";
    }

    // Set check-in status based on room details
    _isCheckedIn = booking.isCheckedIn;
    _autoSelectPaymentOption();
  }

  void _autoSelectPaymentOption() {
    final booking = widget.existingBooking!;

    if (booking.paymentStatus?.toLowerCase() == 'paid') {
      selectedIndex = 0;
      _selectedPaymentState = 'paid';
    } else if (booking.paymentStatus?.toLowerCase() == 'partial' ||
        (booking.totalPaidAmount > 0 &&
            booking.totalPaidAmount < booking.grandTotal)) {
      selectedIndex = 1;
      _selectedPaymentState = 'pending';

      _partialPaymentController.text = '';
    } else {
      selectedIndex = 2;
      _selectedPaymentState = 'not paid';
    }
  }

  double get _paidAtCheckinAmount {
    if (selectedIndex == 0) {
      return overallTotal;
    } else if (selectedIndex == 1) {
      final enteredAmount =
          double.tryParse(_partialPaymentController.text) ?? 0.0;
      final newTotalPaid = _paidAtCheckin + enteredAmount;
      if (newTotalPaid > overallTotal) {
        return overallTotal;
      } else {
        return newTotalPaid;
      }
    } else {
      return 0.0;
    }
  }

  @override
  void dispose() {
    _billToController.dispose();
    _discountController.dispose();
    _specialRequestsController.dispose();
    _partialPaymentController.dispose();
    super.dispose();
  }

  void _onDiscountChanged(String val) {
    final parsed = double.tryParse(val) ?? 0.0;
    if (parsed >= 0 && parsed <= 100) {
      setState(() {
        _discountPercent = parsed;
      });
    }
  }

  ReservationRequestModel _buildReservationRequest() {
    final branch = widget.reservationData['selectedBranch'] as BranchModel?;
    final checkIn = widget.reservationData['checkInDate'] as DateTime?;
    final checkOut = widget.reservationData['checkOutDate'] as DateTime?;
    final nights = widget.reservationData['lengthOfStayNights'] as int? ?? 1;
    final roomSelections =
        widget.reservationData['roomSelections'] as List<RoomSelectionCardData>;
    final selectedPackages =
        widget.reservationData['selectedPackages'] as List<Package>? ?? [];

    int totalAdults = 0;
    int totalChildren = 0;
    int totalRooms = 0;

    final List<RoomBookingInfo> roomBookings = [];

    for (final card in roomSelections) {
      final roomType = card.selectedRoom;
      if (roomType?.apiRoomType == null) continue;

      for (final room in card.rooms) {
        if (room.roomNumber == null) continue;

        totalAdults += room.adults;
        totalChildren += room.children;
        totalRooms++;

        final basePricePerNight = roomType!.apiRoomType!.basePrice;
        final roomBaseTotal = basePricePerNight * nights;

        final addonBaseTotal =
            room.selectedAddons.fold(0.0, (sum, addon) => sum + addon.price!) *
            nights;

        final List<RoomTaxInfo> roomTaxDetails = [];
        for (final tax in roomType.apiRoomType!.taxes) {
          final taxAmount =
              (basePricePerNight * tax.taxPercentage / 100) * nights;
          roomTaxDetails.add(
            RoomTaxInfo(
              taxId: tax.taxId,
              taxName: tax.taxName,
              taxRate: tax.taxPercentage,
              taxAmount: taxAmount,
            ),
          );
        }

        final List<AddonTaxInfo> addonTaxDetails = [];
        for (final addon in room.selectedAddons) {
          for (final tax in addon.tax!) {
            final taxAmount =
                (addon.price! * tax.taxPercentage! / 100) * nights;
            addonTaxDetails.add(
              AddonTaxInfo(
                taxId: tax.taxId!,
                taxName: tax.taxName!,
                taxRate: tax.taxPercentage!,
                taxAmount: taxAmount,
              ),
            );
          }
        }

        PackageBookingInfo? packageDetail;
        if (selectedPackages.isNotEmpty) {
          final package = selectedPackages.first;
          if (package.packageModel != null) {
            final pkgModel = package.packageModel!;
            final guestCountInRoom = room.adults + room.children;

            final basePricePerPerson = pkgModel.packagePricePerPerson;
            final totalPackageCharge = basePricePerPerson * guestCountInRoom;

            final List<PackageTaxInfo> packageTaxDetails = [];
            for (final tax in pkgModel.taxes) {
              final taxAmount =
                  (basePricePerPerson * tax.taxPercentage / 100) *
                  guestCountInRoom;
              packageTaxDetails.add(
                PackageTaxInfo(
                  taxId: tax.taxId,
                  taxRate: tax.taxPercentage,
                  taxAmount: taxAmount,
                  taxName: tax.taxName,
                ),
              );
            }

            packageDetail = PackageBookingInfo(
              packageIdentifier: pkgModel.packageId,
              totalPersonCount: guestCountInRoom,
              discountPercent:
                  _discountPercent, // Set based on your discount logic
              discountValue:
                  (basePricePerPerson * guestCountInRoom) *
                  (_discountPercent / 100), // Set based on your discount logic
              baseRate: basePricePerPerson,
              totalPackageCharge: totalPackageCharge,
              packageTaxes: packageTaxDetails,
            );
          }
        }

        // Build room booking info
        final roomBooking = RoomBookingInfo(
          roomCategoryId: roomType.apiRoomType!.roomTypeId,
          guestCountAdult: room.adults,
          guestCountChild: room.children,
          checkInDateTime: checkIn!,
          checkOutDateTime: checkOut!,
          baseRate: basePricePerNight,
          // Use a null-aware operator to prevent crash if roomId is null.
          roomIdentifier: room.roomId ?? 0,
          roomNumber: room.roomNumber!,
          discountPercent: 0.0,
          discountValue: 0.0,
          totalRoomCharge: roomBaseTotal + addonBaseTotal,
          roomTaxes: roomTaxDetails,
          addonDetails: room.selectedAddons.isNotEmpty
              ? AddonBookingInfo(
                  addonIdentifier: room.selectedAddons.first.addOnId!,
                  baseRate: room.selectedAddons.fold(
                    0.0,
                    (sum, addon) => sum + addon.price!,
                  ),
                  totalCharge: addonBaseTotal,
                  addonTaxes: addonTaxDetails,
                )
              : null,
          packageDetail: packageDetail,
          isCheckedIn: _isCheckedIn,
          serviceDetails: [],
        );

        roomBookings.add(roomBooking);
      }
    }

    // Build guest information
    final List<GuestInformation> guestInformations = widget.guestDetails.map((
      guestData,
    ) {
      final String? identityType = guestData['identityType'];
      final String? idNumber = guestData['idNumber'];
      final String? encodedDocument = guestData['encodedDocument'];

      final List<GuestDocument> guestDocuments = [];

      if (identityType != null || idNumber != null || encodedDocument != null) {
        guestDocuments.add(
          GuestDocument(
            guestDocumentId: null,
            size: null,
            documentType: identityType ?? '',
            documentNumber: idNumber ?? '',
            document: encodedDocument ?? '',
          ),
        );
      }

      return GuestInformation(
        guestIdentifier: null,
        fullName: guestData['name'] ?? '',
        gender: guestData['gender'] ?? 'male',
        emailAddress: guestData['email'] ?? '',
        mobileNumber: guestData['mobile'] ?? '',
        specialRequests: _specialRequestsController.text,
        country: guestData['country'] ?? '',
        state: guestData['state'] ?? '',
        city: guestData['city'] ?? '',
        completeAddress: guestData['address'] ?? '',
        // dateOfBirth: DateTime.parse(
        //   guestData['dob'] ?? DateTime.now().toString(),
        // ),
        isPrimaryGuest: true,
        guestDocuments: guestDocuments,
      );
    }).toList();

    double amountPaid = 0.0;
    if (selectedIndex == 0) {
      amountPaid = overallTotal;
    } else if (selectedIndex == 1) {
      final enteredAmount =
          double.tryParse(_partialPaymentController.text) ?? 0.0;

      if (enteredAmount > overallTotal) {
        amountPaid = overallTotal;
      } else {
        amountPaid = enteredAmount;
      }
    } else if (selectedIndex == 2) {
      amountPaid = 0.0;
    }

    return ReservationRequestModel(
      propertyId: branch?.branchId ?? 0,
      totalGuestsAdult: totalAdults,
      totalGuestsChild: totalChildren,
      totalRoomCount: totalRooms,
      durationNights: nights,
      reservationSource: widget.reservationData['selectedSource'] ?? '',
      roomBookings: roomBookings,
      guestInformations: guestInformations,
      amountBeforeTax: subTotal,
      amountAfterTax: overallTotal,
      discountRate: _discountPercent,
      specialInstructions: _specialRequestsController.text,
      amountPaid: amountPaid,
      reservedByPerson: _billToController.text,
      paymentMethod: _selectedPaymentMethod, // Set appropriate payment method
      paymentState: _selectedPaymentState, // Set appropriate payment status
      invoiceRecipient: _billToController.text,
      isCheckedIn: _isCheckedIn,
      checkInDateTime: checkIn!,
      checkOutDateTime: checkOut!,
    );
  }

  void _submitReservation() async {
    if (_isLoading) return;

    if (selectedIndex == 1) {
      final enteredAmount =
          double.tryParse(_partialPaymentController.text) ?? 0.0;
      if (enteredAmount > overallTotal) {
        ToastService.showError(
          context,
          "Partial payment cannot be more than the total bill.",
        );

        return;
      }
    }
    if (_billToController.text.trim().isEmpty) {
      ToastService.showError(context, "Bill To name cannot be empty.");

      return;
    }

    if (_isEditMode) {
      await _updateReservation();
    } else {
      await _createReservation();
    }
  }

  Future<void> _createReservation() async {
    if (_isLoading) return;

    final reservationRequest = _buildReservationRequest();
    final provider = Provider.of<ReservationCreationProvider>(
      context,
      listen: false,
    );

    try {
      setState(() {
        _isLoading = true;
      });

      final success = await provider.submitReservationCreation(
        reservationRequest,
      );

      if (!mounted) return;

      if (success && mounted) {
        ToastService.showSuccess(context,
          'Reservation created successfully for ${_billToController.text}',
        );

        final bookingProvider = Provider.of<RoomSeparatedBookingProvider>(context, listen: false);

        if (_isCheckedIn) {
          bookingProvider.setFilters(
            bookingStatusId: [2],
          );
        } else {
          bookingProvider.setFilters(
            bookingStatusId: [1, 4, 5, 6],
          );
        }
        await bookingProvider.fetchBookings();
        pushAndRemoveUntilFast(context, _isCheckedIn
              ? const CheckedInReservationListScreen()
              : const LatestReservationListScreen(),
              (route) => false, ms: 100,);

      } else {
        ToastService.showError(
          context,
          'Failed to create reservation: ${provider.creationErrorMessage}',
        );
      }
    } catch (e, stacktrace) {
      if (!mounted) return;

      ToastService.showError(context, 'An unexpected error occurred: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _updateReservation() async {
    if (_isLoading) return;

    final updateBookingRequest = _buildUpdateBookingRequest();
    final provider = Provider.of<UpdateBookingProvider>(context, listen: false);

    try {
      setState(() {
        _isLoading = true;
      });

      final success = await provider.updateBooking(updateBookingRequest);

      if (!mounted) return;

      if (success && mounted) {
        ToastService.showSuccess(
          context,
          'Reservation updated successfully for ${_billToController.text}',
        );

        final bookingProvider = Provider.of<RoomSeparatedBookingProvider>(context, listen: false,);
        bookingProvider.setFilters(bookingStatusId: [2],);
        await bookingProvider.fetchBookings();
        pushAndRemoveUntilFast(context, CheckedInReservationListScreen(), (route) => false, ms: 100,);
      } else {
        ToastService.showError(
          context,
          'Failed to update reservation: ${provider.errorMessage}',
        );
      }
    } catch (e, stacktrace) {
      if (!mounted) return;

      ToastService.showError(context, 'An unexpected error occurred: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Add method to build update booking request
  UpdateBookingModel _buildUpdateBookingRequest() {
    final branch = widget.reservationData['selectedBranch'] as BranchModel?;
    final checkIn = widget.reservationData['checkInDate'] as DateTime?;
    final checkOut = widget.reservationData['checkOutDate'] as DateTime?;
    final nights = widget.reservationData['lengthOfStayNights'] as int? ?? 1;
    final roomSelections =
        widget.reservationData['roomSelections'] as List<RoomSelectionCardData>;
    final selectedPackages =
        widget.reservationData['selectedPackages'] as List<Package>? ?? [];

    // Calculate totals
    int totalAdults = 0;
    int totalChildren = 0;
    int totalRooms = 0;

    final List<UpdateRoomDetail> roomDetails = [];

    for (final card in roomSelections) {
      final roomType = card.selectedRoom;
      if (roomType?.apiRoomType == null) continue;

      for (final room in card.rooms) {
        if (room.roomNumber == null) continue;

        totalAdults += room.adults;
        totalChildren += room.children;
        totalRooms++;

        final basePricePerNight = roomType!.apiRoomType!.basePrice;
        final roomBaseTotal = basePricePerNight * nights;

        final addonBaseTotal =
            room.selectedAddons.fold(0.0, (sum, addon) => sum + addon.price!) *
            nights;

        final List<UpdateRoomTaxDetail> roomTaxDetails = [];
        for (final tax in roomType.apiRoomType!.taxes) {
          final taxAmount =
              (basePricePerNight * tax.taxPercentage / 100) * nights;
          roomTaxDetails.add(
            UpdateRoomTaxDetail(
              taxId: tax.taxId,
              taxName: tax.taxName,
              taxPercentage: tax.taxPercentage,
              taxAmount: taxAmount,
            ),
          );
        }

        final List<UpdateAddOnTaxDetail> addOnTaxDetails = [];
        for (final addon in room.selectedAddons) {
          for (final tax in addon.tax!) {
            final taxAmount =
                (addon.price! * tax.taxPercentage! / 100) * nights;
            addOnTaxDetails.add(
              UpdateAddOnTaxDetail(
                taxId: tax.taxId!,
                taxName: tax.taxName!,
                taxPercentage: tax.taxPercentage!,
                taxAmount: taxAmount,
              ),
            );
          }
        }

        UpdateAddOnDetails? addOnDetails;
        if (room.selectedAddons.isNotEmpty) {
          addOnDetails = UpdateAddOnDetails(
            addOnId: room.selectedAddons.first.addOnId!,
            basePrice: room.selectedAddons.fold(
              0.0,
              (sum, addon) => sum + addon.price!,
            ),
            totalPrice: addonBaseTotal,
            addOnTaxDetails: addOnTaxDetails,
          );
        }

        UpdatePackageDetail? packageDetail;
        if (selectedPackages.isNotEmpty) {
          final package = selectedPackages.first;
          if (package.packageModel != null) {
            final pkgModel = package.packageModel!;
            final guestCountInRoom = room.adults + room.children;

            final List<UpdatePackageTaxDetail> packageTaxDetails = [];
            for (final tax in pkgModel.taxes) {
              final taxAmount =
                  (pkgModel.packagePricePerPerson * tax.taxPercentage / 100) *
                  guestCountInRoom;
              packageTaxDetails.add(
                UpdatePackageTaxDetail(
                  taxId: tax.taxId,
                  taxName: tax.taxName,
                  taxPercentage: tax.taxPercentage,
                  taxAmount: taxAmount,
                ),
              );
            }

            packageDetail = UpdatePackageDetail(
              packageId: pkgModel.packageId,
              totalNoOfPerson: guestCountInRoom,
              discountPercentage: 0.0,
              discountPrice: 0.0,
              basePrice: pkgModel.packagePricePerPerson,
              totalPrice: pkgModel.packagePricePerPerson * guestCountInRoom,
              packageTaxDetails: packageTaxDetails,
            );
          }
        }

        final updateRoomDetail = UpdateRoomDetail(
          roomTypeId: roomType.apiRoomType!.roomTypeId,
          adultCount: room.adults,
          childCount: room.children,
          checkInDate: checkIn!,
          checkOutDate: checkOut!,
          basePrice: basePricePerNight,
          roomId: room.roomId ?? 0,
          roomsNo: room.roomNumber!,
          discountPercentage: 0.0,
          discountAmount: 0.0,
          totalPrice: roomBaseTotal + addonBaseTotal,
          roomTaxDetails: roomTaxDetails,
          addOnDetails: addOnDetails,
          packageDetail: packageDetail,
          checkedIn: true,
          serviceDetails: [],
        );

        roomDetails.add(updateRoomDetail);
      }
    }

    final List<UpdateCustomerDetail> customerDetails = widget.guestDetails.map((
      guestData,
    ) {
      final String? identityType = guestData['identityType'];
      final String? idNumber = guestData['idNumber'];
      final String? encodedDocument = guestData['encodedDocument'];

      final List<UpdateGuestDocument> guestDocuments = [];

      int? existingDocId;
      if (widget.existingBooking != null) {
        final matchingGuest = widget.existingBooking!.customerDetails
            .firstWhere(
              (cust) =>
                  cust.mobile?.toString().trim() ==
                  (guestData['mobile'] ?? '').toString().trim(),
              orElse: () => CustomerDetail(
                guestDetailId: 0,
                customerId: 0,
                customerName: '',
                name: '',
                email: '',
                country: '',
                state: '',
                city: '',
                address: '',
                primaryGuest: false,
                documents: [],
              ),
            );

        if (matchingGuest.documents.isNotEmpty) {
          existingDocId = matchingGuest.documents.first.documentId;
        }
      }

      String? documentToSend = null;

      if (encodedDocument != null) {
        if (encodedDocument.contains('http') ||
            encodedDocument.contains('GuestDocuments/')) {
          documentToSend = null;
        }
        else if (RegExp(r'^[a-zA-Z0-9+/]*={0,2}$').hasMatch(encodedDocument) &&
            encodedDocument.isNotEmpty) {
          documentToSend = encodedDocument;
        } else {
          documentToSend = null;
        }
      }

      if (identityType != null || idNumber != null || encodedDocument != null) {
        final newDoc = UpdateGuestDocument(
          guestDocumentId: existingDocId ?? 0,
          size: 0,
          documentType: identityType ?? 'Unknown',
          idNumber: idNumber ?? '-',
          document:
              documentToSend,
        );

        guestDocuments.add(newDoc);
      } else {
        print('⚠️ Skipped guest document (all fields null)');
      }

      return UpdateCustomerDetail(
        name: guestData['name'] ?? '',
        gender: guestData['gender'] ?? 'male',
        email: guestData['email'] ?? '',
        mobileNo: guestData['mobile']?.toString() ?? '',
        specialRequest: guestData['specialRequest'] ?? '',
        country: guestData['country'] ?? '',
        state: guestData['state'] ?? '',
        city: guestData['city'] ?? '',
        address: guestData['address'] ?? '',
        dateOfBirth: guestData['dob'] != null && guestData['dob'] is DateTime
            ? DateFormat('yyyy-MM-dd').format(guestData['dob'])
            : (guestData['dob'] != null &&
                      guestData['dob'] is String &&
                      (guestData['dob'] as String).isNotEmpty
                  ? guestData['dob']
                  : DateFormat('yyyy-MM-dd').format(DateTime.now())),
        primaryGuest: guestData['primaryGuest'] ?? true,
        guestDocuments: guestDocuments,
      );
    }).toList();

    // Determine amountPaid based on selectedIndex
    double amountPaid = 0.0;
    if (selectedIndex == 0) {
      final amountToPay = overallTotal - _paidAtCheckin;
      amountPaid = amountToPay > 0 ? amountToPay : 0;
    } else if (selectedIndex == 1) {
      final enteredAmount =
          double.tryParse(_partialPaymentController.text) ?? 0.0;
      final newTotalPaid = _paidAtCheckin + enteredAmount;
      amountPaid = newTotalPaid > overallTotal ? overallTotal : newTotalPaid;
    }

    return UpdateBookingModel(
      branchId: branch?.branchId ?? 0,
      totalAdultCount: totalAdults,
      totalChildCount: totalChildren,
      totalNoOfRooms: totalRooms,
      noOfDays: nights,
      source: widget.reservationData['selectedSource'] ?? '',
      roomDetails: roomDetails,
      customerDetails: customerDetails,
      subTotal: subTotal,
      grandTotal: overallTotal,
      discountPercentage: _discountPercent,
      specialRequest: _specialRequestsController.text,
      totalPaid: amountPaid,
      bookedBy: _billToController.text,
      paymentType: _selectedPaymentMethod,
      paymentStatus: _selectedPaymentState,
      billTo: _billToController.text,
      razorpayOrderId: null, // Set if available
      razorpayPaymentId: null, // Set if available
      razorpaySignature: null, // Set if available
      bookingId: widget.existingBooking!.bookingId,
      status: true,
      isCheckedIn: true,
      checkInDate: checkIn!,
      checkOutDate: checkOut!,
    );
  }

  String _formatDateTime(DateTime? dt) {
    if (dt == null) return '—';
    return DateFormat('dd-MM-yyyy hh:mm a').format(dt);
  }

  double _calculateAddonTaxAmount(AddonModel addon) {
    double taxAmount = 0.0;
    for (final tax in addon.tax!) {
      taxAmount += (addon.price! * tax.taxPercentage! / 100);
    }
    return taxAmount;
  }

  double _calculateAddonTaxPercentage(AddonModel addon) {
    return addon.tax!.fold(0.0, (sum, tax) => sum + tax.taxPercentage!);
  }

  List<Map<String, dynamic>> get _costItems {
    final roomSelections =
        widget.reservationData['roomSelections'] as List<RoomSelectionCardData>;
    final List<Map<String, dynamic>> items = [];

    for (final card in roomSelections) {
      final roomType = card.selectedRoom;
      if (roomType?.apiRoomType == null) continue;

      final apiRoomType = roomType!.apiRoomType!;

      for (final room in card.rooms) {
        if (room.roomNumber == null) continue;
        final nights =
            widget.reservationData['lengthOfStayNights'] as int? ?? 1;

        final basePricePerNight = apiRoomType.basePrice;
        final baseTotal = basePricePerNight * nights;

        final addonBaseTotal =
            room.selectedAddons.fold(0.0, (sum, addon) => sum + addon.price!) *
            nights;

        final totalBaseAmount = baseTotal + addonBaseTotal;

        final guestCount = room.adults + room.children;

        items.add({
          'title': roomType.title,
          'sub':
              '${room.roomNumber} × $nights night${nights == 1 ? '' : 's'} (${guestCount} guest${guestCount == 1 ? '' : 's'})',
          'amount': totalBaseAmount, // Show base amount only
          'roomNumber': room.roomNumber,
          'isPackage': false,
          'basePrice': baseTotal,
          'addonBaseAmount': addonBaseTotal,
          'taxPercent': apiRoomType.totalTaxPercentage,
          'guestCount': guestCount,
          'adults': room.adults,
          'children': room.children,
          'addons': room.selectedAddons,
          'roomTaxes': apiRoomType.taxes,
        });
      }
    }

    final selectedPackages =
        widget.reservationData['selectedPackages'] as List<Package>;
    for (final pkg in selectedPackages) {
      if (pkg.packageModel == null) continue;
      final pkgModel = pkg.packageModel!;

      final basePricePerPerson = pkgModel.packagePricePerPerson;

      final totalGuests = _calculateTotalGuests();
      final baseTotal = basePricePerPerson * totalGuests;

      items.add({
        'title': pkg.title,
        'sub': 'Package × $totalGuests guest${totalGuests == 1 ? '' : 's'}',
        'amount': baseTotal, // Show base amount only
        'isPackage': true,
        'basePrice': baseTotal,
        'taxPercent': pkgModel.taxes.isNotEmpty
            ? pkgModel.taxes.first.taxPercentage
            : 0.0,
      });
    }

    return items;
  }

  double get _totalTaxAmount {
    double totalTax = 0.0;

    final nights = widget.reservationData['lengthOfStayNights'] as int? ?? 1;
    final roomSelections =
        widget.reservationData['roomSelections'] as List<RoomSelectionCardData>;

    // Calculate room taxes
    for (final card in roomSelections) {
      final roomType = card.selectedRoom;
      if (roomType?.apiRoomType == null) continue;

      final apiRoomType = roomType!.apiRoomType!;
      final totalTaxPercentage = apiRoomType.totalTaxPercentage;

      for (final room in card.rooms) {
        if (room.roomNumber == null) continue;

        // Room tax
        final basePricePerNight = apiRoomType.basePrice;
        final roomTaxAmount =
            (basePricePerNight * totalTaxPercentage / 100) * nights;
        debugPrint(
          '  [Room ${room.roomNumber}] Room Tax Calculation: (Base: $basePricePerNight * Tax%: $totalTaxPercentage / 100) * Nights: $nights = $roomTaxAmount',
        );
        totalTax += roomTaxAmount;

        // Addon taxes
        for (final addon in room.selectedAddons) {
          final addonTaxAmount = _calculateAddonTaxAmount(addon) * nights;
          debugPrint('    [Addon: ${addon.addOnName}] Addon Tax Calculation:');
          addon.tax!.forEach((tax) {
            debugPrint(
              '      - (${addon.price} * ${tax.taxPercentage}%) = ${(addon.price! * tax.taxPercentage! / 100)}',
            );
          });
          debugPrint(
            '    Total Addon Tax for ${addon.addOnName}: ${_calculateAddonTaxAmount(addon)} * Nights: $nights = $addonTaxAmount',
          );
          totalTax += addonTaxAmount;
        }
      }
    }

    // Calculate package taxes
    final selectedPackages =
        widget.reservationData['selectedPackages'] as List<Package>;
    for (final pkg in selectedPackages) {
      if (pkg.packageModel == null) continue;
      final pkgModel = pkg.packageModel!;

      final taxPercentage = pkgModel.taxes.isNotEmpty
          ? pkgModel.taxes.first.taxPercentage
          : 0.0;

      final totalGuests = _calculateTotalGuests();
      final basePricePerPerson = pkgModel.packagePricePerPerson;
      final packageTaxAmount =
          (basePricePerPerson * taxPercentage / 100) * totalGuests;

      debugPrint(
        '  [Package ${pkg.title}] Package Tax Calculation: (Base/Person: $basePricePerPerson * Tax%: $taxPercentage / 100) * Guests: $totalGuests = $packageTaxAmount',
      );
      totalTax += packageTaxAmount;
    }
    debugPrint('--- Finished Calculating Total Tax Amount: $totalTax ---');
    return totalTax;
  }

  // Helper method to calculate total guests across all rooms
  int _calculateTotalGuests() {
    final roomSelections =
        widget.reservationData['roomSelections'] as List<RoomSelectionCardData>;
    int totalGuests = 0;

    for (final card in roomSelections) {
      for (final room in card.rooms) {
        totalGuests += room.adults + room.children;
      }
    }

    return totalGuests;
  }

  // Subtotal = sum of all base amounts (without tax)
  double get subTotal {
    debugPrint('--- Calculating Subtotal ---');
    final total = _costItems.fold<double>(0.0, (sum, item) {
      final amount = item['amount'] as double;
      debugPrint('  - Adding ${item['title']}: $amount');
      return sum + amount;
    });
    debugPrint('--- Subtotal Calculated: $total ---');
    return total;
  }

  // Overall total = subtotal + total tax - discount
  double get overallTotal {
    final st = subTotal;
    final tax = _totalTaxAmount;
    final disc = discountAmount;
    final total = st + tax - disc;
    debugPrint(
      '--- Calculating Overall Total: (Subtotal: $st + Tax: $tax - Discount: $disc) = $total ---',
    );
    return total;
  }

  // Discount applies on the subtotal (base amount)
  double get discountAmount => subTotal * (_discountPercent / 100);

  // // Calculate the amount to be paid at check-in based on selection
  // double get _paidAtCheckinAmount {
  //   if (selectedIndex == 0) {
  //     // Pay in full
  //     return overallTotal;
  //   } else if (selectedIndex == 1) {
  //     // Partial Payment
  //     return double.tryParse(_partialPaymentController.text) ?? 0.0;
  //   } else {
  //     // Pay at Checkout
  //     return 0.0;
  //   }
  // }

  Color _getPaymentStatusColor() {
    if (_isEditMode && widget.existingBooking != null) {
      final status = widget.existingBooking!.paymentStatus?.toLowerCase();
      switch (status) {
        case 'paid':
          return Colors.green.shade50;
        case 'partial':
          return Colors.orange.shade50;
        case 'pending':
          return Colors.yellow.shade50;
        default:
          return Colors.grey.shade50;
      }
    }
    return Colors.grey.shade50;
  }

  Color _getPaymentStatusTextColor() {
    if (_isEditMode && widget.existingBooking != null) {
      final status = widget.existingBooking!.paymentStatus?.toLowerCase();
      switch (status) {
        case 'paid':
          return Colors.green.shade800;
        case 'partial':
          return Colors.orange.shade800;
        case 'pending':
          return Colors.yellow.shade800;
        default:
          return Colors.grey.shade800;
      }
    }
    return Colors.grey.shade800;
  }

  IconData _getPaymentStatusIcon() {
    if (_isEditMode && widget.existingBooking != null) {
      final status = widget.existingBooking!.paymentStatus?.toLowerCase();
      switch (status) {
        case 'paid':
          return Icons.check_circle;
        case 'partial':
          return Icons.pending_actions;
        case 'pending':
          return Icons.pending;
        default:
          return Icons.payment;
      }
    }
    return Icons.payment;
  }

  String _getPaymentStatusDisplay() {
    if (_isEditMode && widget.existingBooking != null) {
      final booking = widget.existingBooking!;
      if (booking.paymentStatus?.toLowerCase() == 'partial') {
        return 'Partial Payment (₹${booking.totalPaidAmount.toStringAsFixed(2)} paid)';
      }
      return booking.paymentStatus ?? 'Pending';
    }
    return _selectedPaymentState;
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final checkIn = widget.reservationData['checkInDate'] as DateTime?;
    final checkOut = widget.reservationData['checkOutDate'] as DateTime?;
    final branch = widget.reservationData['selectedBranch'] as BranchModel?;
    final width = MediaQuery.of(context).size.width;

    return GestureDetector(
      onTap: () {
        // This will dismiss the keyboard when tapping anywhere on the screen
        FocusScope.of(context).unfocus();
      },
      behavior: HitTestBehavior.translucent,
      child: ResponsiveBuilder(
        builder: (context, sizingInfo) {
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(kToolbarHeight + 1.0),
              child: AppBar(
                backgroundColor: Colors.white,
                elevation: 0, // Keep elevation 0 to use custom shadow
                flexibleSpace: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        spreadRadius: 1,
                        blurRadius: 3,
                        offset: const Offset(
                          0,
                          2,
                        ), // changes position of shadow
                      ),
                    ],
                  ),
                ),
                leading: IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios_new,
                    size: isTablet ? 10.sp : 18.w,
                    color: Colors.black,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                // In your AppBar title
                title: Column(
                  children: [
                    Text(
                      _isEditMode
                          ? 'Check-In Reservation'
                          : 'Create Reservation',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      branch?.branchName ?? 'Select Branch',
                      style: TextStyle(fontSize: isTablet ? 8.sp : 14.sp),
                    ),
                  ],
                ),
                centerTitle: true,
              ),
            ),
            body: SingleChildScrollView(
              // The body's own background color should be white.
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
              child: Container(
                color: const Color(0xFFF9FAFB),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StepsIndicatorCard(currentStep: 3),
                    SizedBox(height: 4.h),

                    // Padding(
                    //   padding: EdgeInsets.symmetric(horizontal: 16.w),
                    //   child: Container(
                    //     color: Colors.white,
                    //     child: Text(
                    //       'Billing Summary',
                    //       style: TextStyle(
                    //         fontSize: isTablet ? 8.sp : 13.sp,
                    //         fontWeight: FontWeight.w600,
                    //         color: Colors.black87,
                    //       ),
                    //     ),
                    //   ),
                    // ),
                    // SizedBox(height: 12.h),
                    //
                    // // Check-in / Check-out
                    // Padding(
                    //   padding: EdgeInsets.symmetric(horizontal: 16.w),
                    //   child: Container(
                    //     width: double.infinity,
                    //     decoration: BoxDecoration(
                    //       color: const Color(0xFFF6F7F8),
                    //       borderRadius: BorderRadius.circular(8.r),
                    //     ),
                    //     padding: EdgeInsets.all(isTablet ? 4.w : 12.w),
                    //     child: Row(
                    //       children: [
                    //         Expanded(
                    //           child: _dateBlock(
                    //             label: 'CHECK IN',
                    //             value: _formatDateTime(checkIn),
                    //           ),
                    //         ),
                    //         Container(
                    //           margin: EdgeInsets.symmetric(horizontal: 16.w),
                    //           width: 1.w,
                    //           height: 48.h,
                    //           color: Colors.grey.shade300,
                    //         ),
                    //         Expanded(
                    //           child: _dateBlock(
                    //             label: 'CHECK OUT',
                    //             value: _formatDateTime(checkOut),
                    //           ),
                    //         ),
                    //       ],
                    //     ),
                    //   ),
                    // ),
                    // SizedBox(height: 8.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Text(
                        'Process Payment',
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          color: const Color(0xFF000000),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),

                    // Dynamic items - SHOW ONLY BASE PRICES
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.grey[200]!),
                          borderRadius: BorderRadius.circular(5.r),
                        ),
                        child: Column(
                          children: [
                            // Display Guest and Room count once at the top
                            if (widget.guestDetails.isNotEmpty)
                              InkWell(
                                onTap: () {
                                  setState(() {
                                    _showGuestDetails = !_showGuestDetails;
                                  });
                                },
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    16.w,
                                    12.h,
                                    16.w,
                                    4.h,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${widget.guestDetails[0]['name'] ?? 'N/A'}',
                                              style: TextStyle(
                                                fontSize: isTablet
                                                    ? 8.sp
                                                    : 12.sp,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            SizedBox(height: 4.h),
                                            RichText(
                                              text: TextSpan(
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 12.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.grey.shade700,
                                                  fontFamily: Theme.of(context)
                                                      .textTheme
                                                      .bodyLarge
                                                      ?.fontFamily,
                                                ),
                                                children: [
                                                  TextSpan(
                                                    text:
                                                        '${_costItems.where((item) => !item['isPackage']).length} Room${_costItems.where((item) => !item['isPackage']).length > 1 ? 's' : ''}: ',
                                                  ),
                                                  WidgetSpan(
                                                    alignment:
                                                        PlaceholderAlignment
                                                            .middle,
                                                    child: Container(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                            horizontal: 6.w,
                                                            vertical: 2.h,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: Colors
                                                            .grey
                                                            .shade200,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              4.r,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        _costItems
                                                            .where(
                                                              (item) =>
                                                                  !item['isPackage'],
                                                            )
                                                            .map(
                                                              (item) =>
                                                                  item['roomNumber'],
                                                            )
                                                            .join(', '),
                                                        style: TextStyle(
                                                          fontSize: isTablet
                                                              ? 8.sp
                                                              : 12.sp,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: Colors
                                                              .grey
                                                              .shade800,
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
                                      Icon(
                                        _showGuestDetails
                                            ? Icons.expand_less
                                            : Icons.expand_more,
                                        size: isTablet ? 10.sp : 16.sp,
                                        color: Colors.grey.shade600,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            if (!_showGuestDetails)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                height: _showGuestDetails ? 0 : 8.h,
                              ), // Spacing when collapsed
                            Visibility(
                              visible: _showGuestDetails,
                              child: Column(
                                children: [
                                  _dottedSeparator(),
                                  SizedBox(height: 5),
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        _showRoomCharges =
                                            !_showRoomCharges; // Toggle room charges
                                      });
                                    },
                                    child: Padding(
                                      padding: EdgeInsets.fromLTRB(
                                        16.w,
                                        4.h,
                                        16.w,
                                        0.h,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              Text(
                                                // Modified this line as per request
                                                'Room charges ( ${widget.reservationData['lengthOfStayNights'] as int? ?? 1} nights)',
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 12.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.black,
                                                ),
                                                textAlign: TextAlign.left,
                                              ),
                                              SizedBox(width: 4.w),
                                              Icon(
                                                _showRoomCharges
                                                    ? Icons.expand_more
                                                    : Icons.expand_less,
                                                size: isTablet ? 10.sp : 16.sp,
                                                color: Colors.grey.shade600,
                                              ),
                                            ],
                                          ),
                                          // This is the new Text widget being added.
                                          Padding(
                                            padding: EdgeInsets.only(
                                              right: 5.w,
                                            ),
                                            child: Text(
                                              _currency.format(
                                                _costItems
                                                    .where(
                                                      (i) => !i['isPackage'],
                                                    )
                                                    .fold(
                                                      0.0,
                                                      (sum, item) =>
                                                          sum +
                                                          (item['amount']
                                                              as double),
                                                    ),
                                              ),
                                              style: TextStyle(
                                                fontSize: isTablet
                                                    ? 8.sp
                                                    : 12.sp,
                                                fontWeight: FontWeight.w600,
                                                color: const Color(0xFF000000),
                                              ),
                                            ),
                                          ), // Added this
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  // Conditionally display room charges with animation
                                  AnimatedSize(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                    child: Container(
                                      child: _showRoomCharges
                                          ? Column(
                                              children: [
                                                ...List.generate(
                                                  _costItems
                                                      .where(
                                                        (i) => !i['isPackage'],
                                                      )
                                                      .length,
                                                  (index) {
                                                    final item =
                                                        _costItems[index];
                                                    final hasAddons =
                                                        !item['isPackage'] &&
                                                        (item['addons']
                                                                as List<
                                                                  AddonModel
                                                                >)
                                                            .isNotEmpty;
                                                    final isLastRoom =
                                                        index ==
                                                            _costItems.length -
                                                                1 ||
                                                        _costItems[index +
                                                            1]['isPackage'];

                                                    return Column(
                                                      children: [
                                                        Padding(
                                                          padding:
                                                              EdgeInsets.symmetric(
                                                                vertical: 4.h,
                                                                horizontal:
                                                                    16.w,
                                                              ),
                                                          child: Row(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Expanded(
                                                                child: Column(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    Text(
                                                                      item['title'],
                                                                      style: TextStyle(
                                                                        color: Color(
                                                                          0xFF898989,
                                                                        ),
                                                                        fontSize:
                                                                            isTablet
                                                                            ? 8.sp
                                                                            : 10.sp,
                                                                        fontWeight:
                                                                            FontWeight.w400,
                                                                      ),
                                                                    ),
                                                                    SizedBox(
                                                                      height:
                                                                          6.h,
                                                                    ),
                                                                    Text(
                                                                      item['sub'],
                                                                      style: TextStyle(
                                                                        fontSize:
                                                                            isTablet
                                                                            ? 8.sp
                                                                            : 10.sp,
                                                                        color: Colors
                                                                            .grey,
                                                                      ),
                                                                    ),
                                                                    // Show addons if any - SHOW ONLY BASE PRICES
                                                                    if (hasAddons) ...[
                                                                      SizedBox(
                                                                        height:
                                                                            4.h,
                                                                      ),
                                                                      Column(
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.start,
                                                                        children:
                                                                            (item['addons']
                                                                                    as List<
                                                                                      AddonModel
                                                                                    >)
                                                                                .map(
                                                                                  (
                                                                                    addon,
                                                                                  ) {
                                                                                    return Text(
                                                                                      '  + ${addon.addOnName}: ${_currency.format(addon.price)}',
                                                                                      style: TextStyle(
                                                                                        fontSize: isTablet
                                                                                            ? 7.sp
                                                                                            : 9.sp,
                                                                                        color: Colors.green[700],
                                                                                      ),
                                                                                    );
                                                                                  },
                                                                                )
                                                                                .toList(),
                                                                      ),
                                                                    ],
                                                                  ],
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                width: 8.w,
                                                              ),
                                                              Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .end,
                                                                children: [
                                                                  Text(
                                                                    _currency
                                                                        .format(
                                                                          item['amount'],
                                                                        ),
                                                                    style: TextStyle(
                                                                      fontSize:
                                                                          isTablet
                                                                          ? 8.sp
                                                                          : 10.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      color: Color(
                                                                        0xFF898989,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  // if (hasAddons) ...[
                                                                  //   SizedBox(height: 4.h),
                                                                  //   Text(
                                                                  //     '(${_currency.format(item['basePrice'])} room + ${_currency.format(item['addonBaseAmount'])} addons)',
                                                                  //     style: TextStyle(
                                                                  //       fontSize: isTablet
                                                                  //           ? 6.sp
                                                                  //           : 8.sp,
                                                                  //       color:
                                                                  //           Colors.grey,
                                                                  //     ),
                                                                  //   ),
                                                                  // ],
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        if (!item['isPackage'] &&
                                                            !isLastRoom)
                                                          _dottedSeparator(),
                                                      ],
                                                    );
                                                  },
                                                ),
                                              ],
                                            )
                                          : SizedBox.shrink(),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Visibility(
                              visible: _showGuestDetails,
                              child: Column(
                                children: [
                                  // Tax Section - SHOW ALL TAXES INCLUDING ADDON TAXES
                                  // Add a "Packages" header if there are any packages
                                  if (_costItems.any(
                                    (item) => item['isPackage'],
                                  ))
                                    InkWell(
                                      onTap: () {
                                        setState(() {
                                          _showPackages = !_showPackages;
                                        });
                                      },
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _dottedSeparator(), // Separator between rooms and packages
                                          Padding(
                                            padding: EdgeInsets.fromLTRB(
                                              16.w,
                                              8.h,
                                              16.w,
                                              0,
                                            ), // No bottom padding here
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Text(
                                                  'Packages',
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 12.sp,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                SizedBox(
                                                  width: 4.w,
                                                ), // Space between text and icon
                                                Padding(
                                                  padding: EdgeInsets
                                                      .zero, // Adjust icon position
                                                  child: Icon(
                                                    _showPackages
                                                        ? Icons.expand_more
                                                        : Icons.expand_less,
                                                    size: isTablet
                                                        ? 10.sp
                                                        : 16.sp,
                                                    color: Colors.grey.shade600,
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Container(),
                                                ), // Pushes the group to the left
                                                Text(
                                                  _currency.format(
                                                    _costItems
                                                        .where(
                                                          (i) => i['isPackage'],
                                                        )
                                                        .fold(
                                                          0.0,
                                                          (sum, item) =>
                                                              sum +
                                                              (item['amount']
                                                                  as double),
                                                        ),
                                                  ),
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 12.sp,
                                                    fontWeight: FontWeight.w600,
                                                    color: const Color(
                                                      0xFF000000,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  // Always display packages outside the conditional block
                                  if (_showPackages)
                                    ..._costItems
                                        .where((item) => item['isPackage'])
                                        .map((item) {
                                          final isFirstPackage =
                                              _costItems.indexWhere(
                                                (i) => i['isPackage'],
                                              ) ==
                                              _costItems.indexOf(item);
                                          return Column(
                                            children: [
                                              Padding(
                                                padding: EdgeInsets.symmetric(
                                                  vertical: 8.h,
                                                  horizontal: 16.w,
                                                ),
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            item['title'],
                                                            style: TextStyle(
                                                              color: Color(
                                                                0xFF898989,
                                                              ),
                                                              fontSize: isTablet
                                                                  ? 8.sp
                                                                  : 10.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                          ),
                                                          SizedBox(height: 6.h),
                                                          Text(
                                                            item['sub'],
                                                            style: TextStyle(
                                                              fontSize: isTablet
                                                                  ? 8.sp
                                                                  : 10.sp,
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    SizedBox(width: 8.w),
                                                    Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .end,
                                                      children: [
                                                        Text(
                                                          _currency.format(
                                                            item['amount'],
                                                          ),
                                                          style: TextStyle(
                                                            fontSize: isTablet
                                                                ? 8.sp
                                                                : 10.sp,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                            color: Color(
                                                              0xFF898989,
                                                            ),
                                                          ),
                                                        ),
                                                        // This part is for room + addon breakdown, not needed for packages
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          );
                                        }),
                                  Visibility(
                                    child: Theme(
                                      data: Theme.of(context).copyWith(
                                        dividerColor: Colors.transparent,
                                        unselectedWidgetColor: Colors.black54,
                                        colorScheme: const ColorScheme.light(
                                          primary: Color(0xFF75985E),
                                        ),
                                      ),
                                      child: StatefulBuilder(
                                        builder: (context, localSetState) {
                                          return ExpansionTile(
                                            tilePadding: EdgeInsets.zero,
                                            trailing: const SizedBox.shrink(),
                                            onExpansionChanged: (expanded) {
                                              setState(
                                                () => _isTaxExpanded = expanded,
                                              );
                                            },
                                            title: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Row(
                                                  children: [
                                                    Padding(
                                                      padding: EdgeInsets.only(
                                                        left: 15.sp,
                                                      ),
                                                      child: Text(
                                                        'Taxes & Fees',
                                                        style: TextStyle(
                                                          fontSize: isTablet
                                                              ? 8.sp
                                                              : 12.sp,
                                                          color: const Color(
                                                            0xFF000000,
                                                          ),
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 4.w),
                                                    AnimatedRotation(
                                                      turns: _isTaxExpanded
                                                          ? 0.5
                                                          : 0,
                                                      duration: const Duration(
                                                        milliseconds: 300,
                                                      ),
                                                      child: const Icon(
                                                        Icons.keyboard_arrow_up,
                                                        size: 18,
                                                        color: Colors.black54,
                                                      ), // Always up, will rotate
                                                    ),
                                                  ],
                                                ),
                                                Padding(
                                                  padding: EdgeInsets.zero,
                                                  child: Text(
                                                    _currency.format(
                                                      _totalTaxAmount,
                                                    ),
                                                    style: TextStyle(
                                                      fontSize: isTablet
                                                          ? 8.sp
                                                          : 12.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: const Color(
                                                        0xFF000000,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            children: _buildTaxBreakdown(),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_showGuestDetails) _dottedSeparator(),
                            if (_showGuestDetails) SizedBox(height: 8.h),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Bill Total',
                                    style: TextStyle(
                                      fontSize: isTablet ? 10.sp : 13.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    _currency.format(overallTotal),
                                    style: TextStyle(
                                      fontSize: isTablet ? 10.sp : 13.sp,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF19C08C),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 8.h),
                            _dottedSeparator(),
                            SizedBox(height: 12.h),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Column(
                                children: [
                                  // Container(
                                  //   decoration: BoxDecoration(
                                  //     borderRadius: BorderRadius.circular(8.r),
                                  //     border: Border.all(color: Colors.grey.shade200),
                                  //     color: Colors.white,
                                  //   ),
                                  //   padding: EdgeInsets.symmetric(
                                  //     horizontal: 12.w,
                                  //     vertical: 4.h,
                                  //   ),
                                  //   child: Column(
                                  //     children: [
                                  //       TextFormField(
                                  //         controller: _billToController,
                                  //         decoration: InputDecoration(
                                  //           labelText: 'Bill To *',
                                  //           hintText: 'Enter the Name',
                                  //           border: InputBorder.none,
                                  //           isDense: true,
                                  //         ),
                                  //         style: TextStyle(fontSize: 14.sp),
                                  //       ),
                                  //       SizedBox(height: 8.h),
                                  //       Row(
                                  //         children: [
                                  //           Container(
                                  //             decoration: BoxDecoration(
                                  //               color: const Color(0xFFE8F7F6),
                                  //               borderRadius: BorderRadius.circular(6.r),
                                  //             ),
                                  //             padding: EdgeInsets.all(8.w),
                                  //             child: Icon(
                                  //               Icons.percent,
                                  //               color: const Color(0xFF75985E),
                                  //               size: 10.w,
                                  //             ),
                                  //           ),
                                  //           SizedBox(width: 10.w),
                                  //           Expanded(
                                  //             child: TextFormField(
                                  //               controller: _discountController,
                                  //               keyboardType:
                                  //               TextInputType.numberWithOptions(
                                  //                 decimal: true,
                                  //               ),
                                  //               decoration: InputDecoration(
                                  //                 hintText: 'Eg: 18',
                                  //                 labelText: 'Discount',
                                  //                 border: InputBorder.none,
                                  //                 isDense: true,
                                  //               ),
                                  //               onChanged: _onDiscountChanged,
                                  //             ),
                                  //           ),
                                  //           SizedBox(width: 8.w),
                                  //           Text(
                                  //             '%',
                                  //             style: TextStyle(
                                  //               fontSize: isTablet ? 8.sp : 14.sp,
                                  //               color: Colors.grey,
                                  //             ),
                                  //           ),
                                  //         ],
                                  //       ),
                                  //     ],
                                  //   ),
                                  // ),
                                  // SizedBox(height: 12.h),
                                  Center(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: List.generate(options.length, (
                                        index,
                                      ) {
                                        final isSelected =
                                            selectedIndex == index;
                                        final isFullyPaid =
                                            _isEditMode &&
                                            (overallTotal - _paidAtCheckin) <=
                                                0;
                                        return Expanded(
                                          child: Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: width * 0.01,
                                            ),
                                            child: GestureDetector(
                                              onTap: isFullyPaid
                                                  ? null
                                                  : () {
                                                      setState(() {
                                                        selectedIndex = index;
                                                        if (index == 0) {
                                                          // Pay in full
                                                          _selectedPaymentState =
                                                              'paid';
                                                        } else if (index == 2) {
                                                          // Pay at Checkout
                                                          _selectedPaymentState =
                                                              'not paid';
                                                        } else {
                                                          // Partial Payment
                                                          _selectedPaymentState =
                                                              'pending';
                                                        }
                                                      });
                                                    },
                                              child: AnimatedContainer(
                                                duration: const Duration(
                                                  milliseconds: 200,
                                                ),
                                                padding: EdgeInsets.symmetric(
                                                  vertical: width * 0.025,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: isSelected
                                                      ? Colors.white
                                                      : Colors.grey[100],
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color:
                                                        isSelected &&
                                                            !isFullyPaid
                                                        ? Color(0xFF5852F1)
                                                        : Colors.grey.shade300,
                                                    width:
                                                        isSelected &&
                                                            !isFullyPaid
                                                        ? 1.5
                                                        : 1,
                                                  ),
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    options[index],
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontSize: width * 0.025,
                                                      color:
                                                          isSelected &&
                                                              !isFullyPaid
                                                          ? Color(0xFF5852F1)
                                                          : Colors.black87,
                                                      fontWeight: isSelected
                                                          ? FontWeight.w600
                                                          : FontWeight.w400,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ),
                                  if (selectedIndex ==
                                      0) // "Pay in full" is selected
                                    Padding(
                                      padding: EdgeInsets.only(top: 12.h),
                                      child: Center(
                                        child: RichText(
                                          text: TextSpan(
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                              fontWeight: FontWeight.w400,
                                              color: Colors.black,
                                              fontFamily: Theme.of(
                                                context,
                                              ).textTheme.bodyLarge?.fontFamily,
                                            ),
                                            children: [
                                              if (_isEditMode &&
                                                  _paidAtCheckin >=
                                                      overallTotal)
                                                const TextSpan(
                                                  text: 'Paid Full Payment : ',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                )
                                              else
                                                const TextSpan(
                                                  text:
                                                      'Confirm Full Payment of ',
                                                ),
                                              TextSpan(
                                                text: _currency.format(
                                                  overallTotal,
                                                ),
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 12.sp,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (selectedIndex ==
                                      1) // "Partial Payment" is selected
                                    Padding(
                                      padding: EdgeInsets.only(top: 12.h),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Total Paid',
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.black,
                                            ),
                                          ),
                                          SizedBox(height: 8.h),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 12.w,
                                              vertical: 4.h,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(8.r),
                                              border: Border.all(
                                                color: Colors.grey.shade200,
                                              ),
                                              color: Colors.white,
                                            ),
                                            child: TextFormField(
                                              controller:
                                                  _partialPaymentController,
                                              keyboardType:
                                                  TextInputType.numberWithOptions(
                                                    decimal: true,
                                                  ),
                                              inputFormatters: [
                                                FilteringTextInputFormatter.allow(
                                                  RegExp(r'^\d+\.?\d{0,2}'),
                                                ),
                                              ],
                                              autovalidateMode: AutovalidateMode
                                                  .onUserInteraction,
                                              validator: (value) {
                                                final amount = double.tryParse(
                                                  value ?? '',
                                                );
                                                if (amount != null &&
                                                    amount > overallTotal) {
                                                  return 'Cannot be more than total amount';
                                                }
                                                if (amount != null &&
                                                    amount < 0) {
                                                  return 'Cannot be a negative value';
                                                }
                                                return null;
                                              },
                                              decoration: InputDecoration(
                                                prefixText: '₹ ',
                                                prefixStyle: TextStyle(
                                                  fontSize: 14.sp,
                                                  color: Colors.black,
                                                ),
                                                hintText: 'Enter amount paid',
                                                hintStyle: TextStyle(
                                                  color: Colors.grey.shade400,
                                                  fontSize: 14.sp,
                                                ),
                                                border: InputBorder.none,
                                                isDense: true,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  if (selectedIndex ==
                                      2) // "Pay at Checkout" is selected
                                    Padding(
                                      padding: EdgeInsets.only(top: 12.h),
                                      child: Center(
                                        child: Text(
                                          'This bill will be settled upon guest departure.',
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            fontWeight: FontWeight.w400,
                                            color: Color(0xFF474D58),
                                          ),
                                        ),
                                      ),
                                    ),
                                  SizedBox(height: 12.h),
                                  // Align(
                                  //   alignment: Alignment.topLeft,
                                  //   child: Text(
                                  //     'Payment Status',
                                  //     style: TextStyle(
                                  //       fontSize: 12.sp,
                                  //       color: Colors.black,
                                  //       fontWeight: FontWeight.w600,
                                  //     ),
                                  //   ),
                                  // ),
                                  // SizedBox(height: 8.h),
                                  // Container(
                                  //   padding: EdgeInsets.symmetric(
                                  //     horizontal: 12.w,
                                  //     vertical: 4.h,
                                  //   ),
                                  //   decoration: BoxDecoration(
                                  //     borderRadius: BorderRadius.circular(8.r),
                                  //     border: Border.all(color: Colors.grey.shade200),
                                  //   ),
                                  //   child: DropdownButtonHideUnderline(
                                  //     child: DropdownButton<String>(
                                  //       value: _selectedPaymentState,
                                  //       isExpanded: true,
                                  //       icon: Icon(
                                  //         Icons.keyboard_arrow_down,
                                  //         color: Colors.grey.shade700,
                                  //       ),
                                  //       items: _paymentStates.map((String value) {
                                  //         return DropdownMenuItem<String>(
                                  //           value: value,
                                  //           child: Text(
                                  //             value.toUpperCase(),
                                  //             style: TextStyle(fontSize: 12.sp),
                                  //           ),
                                  //         );
                                  //       }).toList(),
                                  //       onChanged: (newValue) {
                                  //         setState(() {
                                  //           _selectedPaymentState = newValue!;
                                  //         });
                                  //       },
                                  //       hint: Text(
                                  //         'Payment Status',
                                  //         style: TextStyle(
                                  //           color: Colors.black,
                                  //           fontSize: 14.sp,
                                  //         ),
                                  //       ),
                                  //     ),
                                  //   ),
                                  // ),
                                  // SizedBox(height: 12.h),
                                  // Show payment method if not "Pay at Checkout",
                                  // Show only if a payment is being made (i.e., not "Pay at Checkout")
                                  if (selectedIndex != 2 &&
                                      (overallTotal - _paidAtCheckin) > 0) ...[
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Align(
                                              alignment: Alignment.topLeft,
                                              child: Text(
                                                'Payment Method',
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                            SizedBox(height: 8.h),
                                            Row(
                                              children: _paymentMethods.map((
                                                method,
                                              ) {
                                                final isSelected =
                                                    _selectedPaymentMethod ==
                                                    method;
                                                return Expanded(
                                                  child: GestureDetector(
                                                    onTap: () {
                                                      setState(() {
                                                        _selectedPaymentMethod =
                                                            method;
                                                      });
                                                    },
                                                    child: AnimatedContainer(
                                                      duration: const Duration(
                                                        milliseconds: 200,
                                                      ),
                                                      margin:
                                                          EdgeInsets.symmetric(
                                                            horizontal: 4.w,
                                                          ),
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                            vertical: 10.h,
                                                            horizontal: 8.w,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: isSelected
                                                            ? Colors.white
                                                            : Colors.grey[100],
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              5.r,
                                                            ),
                                                        border: Border.all(
                                                          color: isSelected
                                                              ? Color(
                                                                  0xFF5852F1,
                                                                )
                                                              : Colors
                                                                    .grey
                                                                    .shade300,
                                                          width: isSelected
                                                              ? 1.5
                                                              : 1,
                                                        ),
                                                      ), // before text add image card upi cash image
                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .center,
                                                        children: [
                                                          if (method == 'card')
                                                            Image.asset(
                                                              'assets/images/card.png',
                                                              height: 24,
                                                            )
                                                          else if (method ==
                                                              'upi')
                                                            Image.asset(
                                                              'assets/images/upi.png',
                                                              height: 24,
                                                            )
                                                          else if (method ==
                                                              'cash')
                                                            Image.asset(
                                                              'assets/images/cash.png',
                                                              height: 24,
                                                            ),
                                                          SizedBox(width: 4.w),
                                                          Center(
                                                            child: Text(
                                                              method
                                                                  .toUpperCase(),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: TextStyle(
                                                                fontSize: 10.sp,
                                                                color:
                                                                    isSelected
                                                                    ? Color(
                                                                        0xFF5852F1,
                                                                      )
                                                                    : Colors
                                                                          .black87,
                                                                fontWeight:
                                                                    isSelected
                                                                    ? FontWeight
                                                                          .w600
                                                                    : FontWeight
                                                                          .w400,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                            ),
                                            SizedBox(height: 12.h),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (!_isEditMode)
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Direct Check-in',
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                color: Colors.black,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                Radio<bool>(
                                                  value: true,
                                                  groupValue: _isCheckedIn,
                                                  onChanged: (bool? value) {
                                                    setState(() {
                                                      _isCheckedIn = value!;
                                                    });
                                                  },
                                                ),
                                                Text('Yes'),
                                                SizedBox(width: 16.w),
                                                Radio<bool>(
                                                  value: false,
                                                  groupValue: _isCheckedIn,
                                                  onChanged: (bool? value) {
                                                    setState(() {
                                                      _isCheckedIn = value!;
                                                    });
                                                  },
                                                ),
                                                Text('No'),
                                              ],
                                            ),
                                          ],
                                        ),
                                      Text(
                                        'Special Request',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: Colors.black,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8.r,
                                          ),
                                          border: Border.all(
                                            color: Colors.grey.shade200,
                                          ),
                                          color: Colors.white,
                                        ),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 12.w,
                                          vertical: 4.h,
                                        ),
                                        child: TextFormField(
                                          controller:
                                              _specialRequestsController,
                                          maxLines: 2,
                                          readOnly: _isEditMode,
                                          decoration: InputDecoration(
                                            hintText:
                                                'e.g., Late check-in, specific room preference',
                                            hintStyle: TextStyle(
                                              color: Colors.grey,
                                            ),
                                            border: InputBorder.none,
                                            isDense: true,
                                          ),
                                          style: TextStyle(fontSize: 12.sp),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 12.h),
                          ],
                        ),
                      ),
                    ),
                    // SizedBox(height: 8.h),
                    //
                    // Padding(
                    //   padding: EdgeInsets.symmetric(horizontal: 16.w),
                    //   child: Container(
                    //     padding: EdgeInsets.all(12.w),
                    //     decoration: BoxDecoration(
                    //       color: const Color(0xFFF8F9FA),
                    //       borderRadius: BorderRadius.circular(8.r),
                    //       border: Border.all(color: Colors.grey.shade200),
                    //     ),
                    //     child: Column(
                    //       children: [
                    //         Row(
                    //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //           children: [
                    //             Text(
                    //               'Subtotal',
                    //               style: TextStyle(
                    //                 fontSize: isTablet ? 8.sp : 12.sp,
                    //                 fontWeight: FontWeight.w600,
                    //               ),
                    //             ),
                    //             Text(
                    //               _currency.format(subTotal),
                    //               style: TextStyle(
                    //                 fontSize: isTablet ? 8.sp : 12.sp,
                    //                 fontWeight: FontWeight.w600,
                    //               ),
                    //             ),
                    //           ],
                    //         ),
                    //         SizedBox(height: 8.h),
                    //         Row(
                    //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //           children: [
                    //             Text(
                    //               'Taxes & Fees',
                    //               style: TextStyle(
                    //                 fontSize: isTablet ? 8.sp : 12.sp,
                    //                 color: Colors.grey.shade600,
                    //               ),
                    //             ),
                    //             Text(
                    //               _currency.format(_totalTaxAmount),
                    //               style: TextStyle(
                    //                 fontSize: isTablet ? 8.sp : 12.sp,
                    //                 color: Colors.grey.shade600,
                    //               ),
                    //             ),
                    //           ],
                    //         ),
                    //         if (_discountPercent > 0) ...[
                    //           SizedBox(height: 8.h),
                    //           Row(
                    //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //             children: [
                    //               Text(
                    //                 'Discount (${_discountPercent}%)',
                    //                 style: TextStyle(
                    //                   fontSize: isTablet ? 8.sp : 12.sp,
                    //                   color: Colors.green.shade600,
                    //                 ),
                    //               ),
                    //               Text(
                    //                 '-${_currency.format(discountAmount)}',
                    //                 style: TextStyle(
                    //                   fontSize: isTablet ? 8.sp : 12.sp,
                    //                   color: Colors.green.shade600,
                    //                 ),
                    //               ),
                    //             ],
                    //           ),
                    //         ],
                    //         SizedBox(height: 8.h),
                    //         Divider(height: 1, color: Colors.grey.shade300),
                    //         SizedBox(height: 8.h),
                    //         Row(
                    //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //           children: [
                    //             Text(
                    //               'Total Amount',
                    //               style: TextStyle(
                    //                 fontSize: isTablet ? 10.sp : 14.sp,
                    //                 fontWeight: FontWeight.bold,
                    //               ),
                    //             ),
                    //             Text(
                    //               _currency.format(overallTotal),
                    //               style: TextStyle(
                    //                 fontSize: isTablet ? 10.sp : 14.sp,
                    //                 fontWeight: FontWeight.bold,
                    //                 color: const Color(0xFF19C08C),
                    //               ),
                    //             ),
                    //           ],
                    //         ),
                    //       ],
                    //     ),
                    //   ),
                    // ),
                    SizedBox(height: 8.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Text(
                        'Payment Details',
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),

                    // Payment Details Column
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(color: Colors.grey.shade200),
                              color: Colors.white,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 4.h,
                            ),
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: _billToController,
                                  decoration: InputDecoration(
                                    labelText: 'Bill To *',
                                    hintText: 'Enter the Name',
                                    border: InputBorder.none,
                                    isDense: true,
                                  ),
                                  style: TextStyle(fontSize: 14.sp),
                                ),
                                SizedBox(height: 8.h),
                                Row(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE8F7F6),
                                        borderRadius: BorderRadius.circular(
                                          6.r,
                                        ),
                                      ),
                                      padding: EdgeInsets.all(8.w),
                                      child: Icon(
                                        Icons.percent,
                                        color: const Color(0xFF75985E),
                                        size: 10.w,
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _discountController,
                                        keyboardType:
                                            TextInputType.numberWithOptions(
                                              decimal: true,
                                            ),
                                        decoration: InputDecoration(
                                          hintText: 'Eg: 18',
                                          labelText: 'Discount',
                                          border: InputBorder.none,
                                          isDense: true,
                                        ),
                                        onChanged: _onDiscountChanged,
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      '%',
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 14.sp,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 12.h),

                          // Center(
                          //   child: Row(
                          //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          //     children: List.generate(options.length, (index) {
                          //       final isSelected = selectedIndex == index;
                          //       return Expanded(
                          //         child: Padding(
                          //           padding: EdgeInsets.symmetric(
                          //             horizontal: width * 0.01,
                          //           ),
                          //           child: GestureDetector(
                          //             onTap: () {
                          //               setState(() {
                          //                 selectedIndex = index;
                          //                 if (index == 0) {
                          //                   // Pay in full
                          //                   _selectedPaymentState = 'paid';
                          //                 } else if (index == 2) {
                          //                   // Pay at Checkout
                          //                   _selectedPaymentState = 'not paid';
                          //                 } else {
                          //                   // Partial Payment
                          //                   _selectedPaymentState = 'pending';
                          //                 }
                          //               });
                          //             },
                          //             child: AnimatedContainer(
                          //               duration: const Duration(
                          //                 milliseconds: 200,
                          //               ),
                          //               padding: EdgeInsets.symmetric(
                          //                 vertical: width * 0.025,
                          //               ),
                          //               decoration: BoxDecoration(
                          //                 color: isSelected
                          //                     ? Colors.white
                          //                     : Colors.grey[100],
                          //                 borderRadius: BorderRadius.circular(8),
                          //                 border: Border.all(
                          //                   color: isSelected
                          //                       ? Color(0xFF5852F1)
                          //                       : Colors.grey.shade300,
                          //                   width: isSelected ? 1.5 : 1,
                          //                 ),
                          //               ),
                          //               child: Center(
                          //                 child: Text(
                          //                   options[index],
                          //                   textAlign: TextAlign.center,
                          //                   style: TextStyle(
                          //                     fontSize: width * 0.03,
                          //                     color: isSelected
                          //                         ? Color(0xFF5852F1)
                          //                         : Colors.black87,
                          //                     fontWeight: isSelected
                          //                         ? FontWeight.w600
                          //                         : FontWeight.w400,
                          //                   ),
                          //                 ),
                          //               ),
                          //             ),
                          //           ),
                          //         ),
                          //       );
                          //     }),
                          //   ),
                          // ),
                          // if (selectedIndex == 0) // "Pay in full" is selected
                          //   Padding(
                          //     padding: EdgeInsets.only(top: 12.h),
                          //     child: Center(
                          //       child: RichText(
                          //         text: TextSpan(
                          //           style: TextStyle(
                          //             fontSize: isTablet ? 8.sp : 12.sp,
                          //             fontWeight: FontWeight.w400,
                          //             color: Colors.black,
                          //             fontFamily: Theme.of(
                          //               context,
                          //             ).textTheme.bodyLarge?.fontFamily,
                          //           ),
                          //           children: [
                          //             TextSpan(text: 'Confirm Full Payment of '),
                          //             TextSpan(
                          //               text: _currency.format(overallTotal),
                          //               style: TextStyle(
                          //                 fontSize: isTablet ? 8.sp : 12.sp,
                          //                 fontWeight: FontWeight.w600,
                          //               ),
                          //             ),
                          //           ],
                          //         ),
                          //       ),
                          //     ),
                          //   ),
                          // if (selectedIndex == 1) // "Partial Payment" is selected
                          //   Padding(
                          //     padding: EdgeInsets.only(top: 12.h),
                          //     child: Column(
                          //       mainAxisAlignment: MainAxisAlignment.start,
                          //       crossAxisAlignment: CrossAxisAlignment.start,
                          //       children: [
                          //         Text(
                          //           'Total Paid',
                          //           style: TextStyle(
                          //             fontSize: isTablet ? 8.sp : 12.sp,
                          //             fontWeight: FontWeight.w600,
                          //             color: Colors.black,
                          //           ),
                          //         ),
                          //         SizedBox(height: 8.h),
                          //         Container(
                          //           padding: EdgeInsets.symmetric(
                          //             horizontal: 12.w,
                          //             vertical: 4.h,
                          //           ),
                          //           decoration: BoxDecoration(
                          //             borderRadius: BorderRadius.circular(8.r),
                          //             border: Border.all(
                          //               color: Colors.grey.shade200,
                          //             ),
                          //             color: Colors.white,
                          //           ),
                          //           child: TextFormField(
                          //             controller: _partialPaymentController,
                          //             keyboardType: TextInputType.number,
                          //             autovalidateMode:
                          //                 AutovalidateMode.onUserInteraction,
                          //             validator: (value) {
                          //               final amount = double.tryParse(
                          //                 value ?? '',
                          //               );
                          //               if (amount != null &&
                          //                   amount > overallTotal) {
                          //                 return 'Cannot be more than total amount';
                          //               }
                          //               return null;
                          //             },
                          //             decoration: InputDecoration(
                          //               prefixText: '₹ ',
                          //               prefixStyle: TextStyle(
                          //                 fontSize: 14.sp,
                          //                 color: Colors.black,
                          //               ),
                          //               hintText: 'Enter amount paid',
                          //               hintStyle: TextStyle(
                          //                 color: Colors.grey.shade400,
                          //                 fontSize: 14.sp,
                          //               ),
                          //               border: InputBorder.none,
                          //               isDense: true,
                          //             ),
                          //           ),
                          //         ),
                          //       ],
                          //     ),
                          //   ),
                          // if (selectedIndex == 2) // "Pay at Checkout" is selected
                          //   Padding(
                          //     padding: EdgeInsets.only(top: 12.h),
                          //     child: Center(
                          //       child: Text(
                          //         'This bill will be settled upon guest departure.',
                          //         style: TextStyle(
                          //           fontSize: isTablet ? 8.sp : 12.sp,
                          //           fontWeight: FontWeight.w400,
                          //           color: Color(0xFF474D58),
                          //         ),
                          //       ),
                          //     ),
                          //   ),
                          // SizedBox(height: 12.h),
                          // Align(
                          //   alignment: Alignment.topLeft,
                          //   child: Text(
                          //     'Payment Status',
                          //     style: TextStyle(
                          //       fontSize: 12.sp,
                          //       color: Colors.black,
                          //       fontWeight: FontWeight.w600,
                          //     ),
                          //   ),
                          // ),
                          // SizedBox(height: 8.h),
                          // Container(
                          //   padding: EdgeInsets.symmetric(
                          //     horizontal: 12.w,
                          //     vertical: 4.h,
                          //   ),
                          //   decoration: BoxDecoration(
                          //     borderRadius: BorderRadius.circular(8.r),
                          //     border: Border.all(color: Colors.grey.shade200),
                          //   ),
                          //   child: DropdownButtonHideUnderline(
                          //     child: DropdownButton<String>(
                          //       value: _selectedPaymentState,
                          //       isExpanded: true,
                          //       icon: Icon(
                          //         Icons.keyboard_arrow_down,
                          //         color: Colors.grey.shade700,
                          //       ),
                          //       items: _paymentStates.map((String value) {
                          //         return DropdownMenuItem<String>(
                          //           value: value,
                          //           child: Text(
                          //             value.toUpperCase(),
                          //             style: TextStyle(fontSize: 12.sp),
                          //           ),
                          //         );
                          //       }).toList(),
                          //       onChanged: (newValue) {
                          //         setState(() {
                          //           _selectedPaymentState = newValue!;
                          //         });
                          //       },
                          //       hint: Text(
                          //         'Payment Status',
                          //         style: TextStyle(
                          //           color: Colors.black,
                          //           fontSize: 14.sp,
                          //         ),
                          //       ),
                          //     ),
                          //   ),
                          // ),
                          // SizedBox(height: 12.h),
                          // Show payment method if not "Pay at Checkout"
                          // if (selectedIndex != 2) ...[
                          //   Column(
                          //     mainAxisAlignment: MainAxisAlignment.start,
                          //     crossAxisAlignment: CrossAxisAlignment.start,
                          //     children: [
                          //       // Payment Method Dropdown
                          //       if (_isEditMode && widget.existingBooking != null)
                          //         Column(
                          //           crossAxisAlignment: CrossAxisAlignment.start,
                          //           children: [
                          //             Align(
                          //               alignment: Alignment.topLeft,
                          //               child: Text(
                          //                 'Current Payment Status',
                          //                 style: TextStyle(
                          //                   fontSize: 12.sp,
                          //                   color: Colors.black,
                          //                   fontWeight: FontWeight.w600,
                          //                 ),
                          //               ),
                          //             ),
                          //             SizedBox(height: 8.h),
                          //             Row(
                          //               children: _paymentMethods.map((method) {
                          //                 final isSelected =
                          //                     _selectedPaymentMethod == method;
                          //                 return Expanded(
                          //                   child: GestureDetector(
                          //                     onTap: () {
                          //                       setState(() {
                          //                         _selectedPaymentMethod = method;
                          //                       });
                          //                     },
                          //                     child: AnimatedContainer(
                          //                       duration: const Duration(
                          //                         milliseconds: 200,
                          //                       ),
                          //                       margin: EdgeInsets.symmetric(
                          //                         horizontal: 4.w,
                          //                       ),
                          //                       padding: EdgeInsets.symmetric(
                          //                         vertical: 10.h,
                          //                         horizontal: 8.w,
                          //                       ),
                          //                       decoration: BoxDecoration(
                          //                         color: isSelected
                          //                             ? Colors.white
                          //                             : Colors.grey[100],
                          //                         borderRadius:
                          //                             BorderRadius.circular(5.r),
                          //                         border: Border.all(
                          //                           color: isSelected
                          //                               ? Color(0xFF5852F1)
                          //                               : Colors.grey.shade300,
                          //                           width: isSelected ? 1.5 : 1,
                          //                         ),
                          //                         // boxShadow: isSelected
                          //                         //     ? [
                          //                         //         BoxShadow(
                          //                         //           color: Colors
                          //                         //               .deepPurple
                          //                         //               .withOpacity(0.2),
                          //                         //           blurRadius: 6,
                          //                         //           offset: const Offset(
                          //                         //             0,
                          //                         //             2,
                          //                         //           ),
                          //                         //         ),
                          //                         //       ]
                          //                         //     : [],
                          //                       ), // before text add image card upi cash image
                          //                       child: Row(
                          //                         mainAxisAlignment:
                          //                             MainAxisAlignment.center,
                          //                         crossAxisAlignment:
                          //                             CrossAxisAlignment.center,
                          //                         children: [
                          //                           if (method == 'card')
                          //                             Image.asset(
                          //                               'assets/images/card.png',
                          //                               height: 24,
                          //                             )
                          //                           else if (method == 'upi')
                          //                             Image.asset(
                          //                               'assets/images/upi.png',
                          //                               height: 24,
                          //                             )
                          //                           else if (method == 'cash')
                          //                             Image.asset(
                          //                               'assets/images/cash.png',
                          //                               height: 24,
                          //                             ),
                          //                           SizedBox(width: 4.w),
                          //                           Center(
                          //                             child: Text(
                          //                               method.toUpperCase(),
                          //                               textAlign:
                          //                                   TextAlign.center,
                          //                               style: TextStyle(
                          //                                 fontSize: 10.sp,
                          //                                 color: isSelected
                          //                                     ? Color(0xFF5852F1)
                          //                                     : Colors.black87,
                          //                                 fontWeight: isSelected
                          //                                     ? FontWeight.w600
                          //                                     : FontWeight.w400,
                          //                               ),
                          //                             ),
                          //                           ),
                          //                         ],
                          //                       ),
                          //                     ),
                          //                   ),
                          //                 );
                          //               }).toList(),
                          //             ),
                          //             SizedBox(height: 12.h),
                          //           ],
                          //         ),
                          //     ],
                          //   ),
                          // ],
                          // Column(
                          //   mainAxisAlignment: MainAxisAlignment.start,
                          //   crossAxisAlignment: CrossAxisAlignment.start,
                          //   children: [
                          //     if (!_isEditMode)
                          //       Column(
                          //         crossAxisAlignment: CrossAxisAlignment.start,
                          //         children: [
                          //           Text(
                          //             'Direct Check-in',
                          //             style: TextStyle(
                          //               fontSize: 12.sp,
                          //               color: Colors.black,
                          //               fontWeight: FontWeight.w600,
                          //             ),
                          //           ),
                          //           Row(
                          //             children: [
                          //               Radio<bool>(
                          //                 value: true,
                          //                 groupValue: _isCheckedIn,
                          //                 onChanged: (bool? value) {
                          //                   setState(() {
                          //                     _isCheckedIn = value!;
                          //                   });
                          //                 },
                          //               ),
                          //               Text('Yes'),
                          //               SizedBox(width: 16.w),
                          //               Radio<bool>(
                          //                 value: false,
                          //                 groupValue: _isCheckedIn,
                          //                 onChanged: (bool? value) {
                          //                   setState(() {
                          //                     _isCheckedIn = value!;
                          //                   });
                          //                 },
                          //               ),
                          //               Text('No'),
                          //             ],
                          //           ),
                          //         ],
                          //       ),
                          //     Text(
                          //       'Special Request',
                          //       style: TextStyle(
                          //         fontSize: 12.sp,
                          //         color: Colors.black,
                          //         fontWeight: FontWeight.w600,
                          //       ),
                          //     ),
                          //     SizedBox(height: 8.h),
                          //     Container(
                          //       decoration: BoxDecoration(
                          //         borderRadius: BorderRadius.circular(8.r),
                          //         border: Border.all(color: Colors.grey.shade200),
                          //         color: Colors.white,
                          //       ),
                          //       padding: EdgeInsets.symmetric(
                          //         horizontal: 12.w,
                          //         vertical: 4.h,
                          //       ),
                          //       child: TextFormField(
                          //         controller: _specialRequestsController,
                          //         maxLines: 2,
                          //         readOnly: _isEditMode,
                          //         decoration: InputDecoration(
                          //           hintText:
                          //               'e.g., Late check-in, specific room preference',
                          //           hintStyle: TextStyle(color: Colors.grey),
                          //           border: InputBorder.none,
                          //           isDense: true,
                          //         ),
                          //         style: TextStyle(fontSize: 12.sp),
                          //       ),
                          //     ),
                          //   ],
                          // ),
                        ],
                      ),
                    ),

                    SizedBox(height: 24.h), // Increased spacing
                  ],
                ),
              ),
            ),

            bottomNavigationBar: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(
                      0.2,
                    ), // equivalent to #00000033
                    offset: const Offset(0, 4),
                    blurRadius: 32,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: SafeArea(
                child: SizedBox(
                  height: 100.h,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Total for Stay",
                            style: TextStyle(fontSize: 12.sp),
                          ),
                          Text(
                            _currency.format(overallTotal),
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _isEditMode
                                ? "Already Paid"
                                : "Total Paid at Check-in",
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: const Color(0xFF1FA155),
                            ),
                          ),
                          Text(
                            _currency.format(_paidAtCheckinAmount),
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: const Color(0xFF1FA155),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 5.h),
                      _dottedSeparator(),
                      SizedBox(height: 5.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Total Balance Due",
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF4B5563),
                            ),
                          ),
                          Text(
                            _currency.format(
                              overallTotal - _paidAtCheckinAmount,
                            ),
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFE13535),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Expanded(
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF75985E),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                            ),
                            onPressed: _submitReservation,
                            child: _isLoading
                                ? SizedBox(
                                    width: 20.w,
                                    height: 20.w,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Text(
                                    _isEditMode
                                        ? "Check-In Reservation"
                                        : "Confirm & Check-in All Guests",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 14.sp,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildTaxBreakdown() {
    final nights = widget.reservationData['lengthOfStayNights'] as int? ?? 1;
    final roomSelections =
        widget.reservationData['roomSelections'] as List<RoomSelectionCardData>;
    final List<Widget> taxWidgets = [];

    // Room taxes
    for (final card in roomSelections) {
      final roomType = card.selectedRoom;
      if (roomType?.apiRoomType == null) continue;

      final apiRoomType = roomType!.apiRoomType!;

      for (final room in card.rooms) {
        if (room.roomNumber == null) continue;

        final roomNumber = room.roomNumber!;
        final roomTaxKey = roomNumber.toString();

        // Calculate room tax
        final basePricePerNight = apiRoomType.basePrice;
        final roomTaxAmount =
            (basePricePerNight * apiRoomType.totalTaxPercentage / 100) * nights;

        // Calculate total addon tax for this room
        double totalAddonTaxForRoom = 0.0;
        for (final addon in room.selectedAddons) {
          totalAddonTaxForRoom += _calculateAddonTaxAmount(addon) * nights;
        }

        // Total tax for this room (room tax + addon tax)
        final totalTaxForRoom = roomTaxAmount + totalAddonTaxForRoom;

        taxWidgets.add(
          Padding(
            padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 16.w),
            child: InkWell(
              onTap:
                  (apiRoomType.taxes.length > 1 ||
                      room.selectedAddons.isNotEmpty)
                  ? () {
                      setState(() {
                        _isRoomTaxExpanded[roomTaxKey] =
                            !(_isRoomTaxExpanded[roomTaxKey] ?? false);
                      });
                    }
                  : null,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (apiRoomType.taxes.length > 1 ||
                            room.selectedAddons.isNotEmpty)
                          Padding(
                            padding: EdgeInsets.only(top: 2.h),
                            child: Icon(
                              (_isRoomTaxExpanded[roomTaxKey] ?? false)
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                              size: 16.sp,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        if (apiRoomType.taxes.length > 1 ||
                            room.selectedAddons.isNotEmpty)
                          SizedBox(width: 4.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tax on Room $roomNumber',
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (room.selectedAddons.isNotEmpty)
                                Text(
                                  'Includes ${room.selectedAddons.length} addon${room.selectedAddons.length == 1 ? '' : 's'}',
                                  style: TextStyle(
                                    fontSize: 8.sp,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    _currency.format(totalTaxForRoom),
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        // Show detailed breakdown if expanded
        if (_isRoomTaxExpanded[roomTaxKey] ?? false) {
          // Room tax breakdown
          for (final tax in apiRoomType.taxes) {
            final taxAmount =
                (basePricePerNight * tax.taxPercentage / 100) * nights;
            taxWidgets.add(
              Padding(
                padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 24.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '  - ${tax.taxName} (${tax.taxPercentage.toStringAsFixed(1)}%)',
                        style: TextStyle(
                          fontSize: 9.sp,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ),
                    Text(
                      _currency.format(taxAmount),
                      style: TextStyle(
                        fontSize: 9.sp,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Addon tax breakdown - FIXED: Show individual addon taxes
          for (final addon in room.selectedAddons) {
            final addonTaxAmount = _calculateAddonTaxAmount(addon) * nights;
            final addonTaxPercentage = _calculateAddonTaxPercentage(addon);

            if (addonTaxAmount > 0) {
              taxWidgets.add(
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: 2.h,
                    horizontal: 24.w,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '  - ${addon.addOnName} (${addonTaxPercentage.toStringAsFixed(1)}%)',
                          style: TextStyle(
                            fontSize: 9.sp,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ),
                      Text(
                        _currency.format(addonTaxAmount),
                        style: TextStyle(
                          fontSize: 9.sp,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              );

              // Show individual tax breakdown for each addon
              for (final tax in addon.tax!) {
                final individualAddonTax =
                    (addon.price! * tax.taxPercentage! / 100) * nights;
                taxWidgets.add(
                  Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: 1.h,
                      horizontal: 32.w,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '    * ${tax.taxName} (${tax.taxPercentage!.toStringAsFixed(1)}%)',
                            style: TextStyle(
                              fontSize: 8.sp,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ),
                        Text(
                          _currency.format(individualAddonTax),
                          style: TextStyle(
                            fontSize: 8.sp,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
            } else {
              // Show addon with no tax
              taxWidgets.add(
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: 2.h,
                    horizontal: 24.w,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '  - ${addon.addOnName} (Addon)',
                          style: TextStyle(
                            fontSize: 9.sp,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ),
                      Text(
                        'No tax',
                        style: TextStyle(
                          fontSize: 9.sp,
                          color: Colors.grey.shade400,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
          }
        }
      }
    }

    // Package taxes
    final selectedPackages =
        widget.reservationData['selectedPackages'] as List<Package>;
    for (final pkg in selectedPackages) {
      if (pkg.packageModel == null) continue;
      final pkgModel = pkg.packageModel!;

      final taxPercentage = pkgModel.taxes.isNotEmpty
          ? pkgModel.taxes.first.taxPercentage
          : 0.0;
      if (taxPercentage > 0) {
        final totalGuests = _calculateTotalGuests();
        final basePricePerPerson = pkgModel.packagePricePerPerson;
        final packageTaxAmount =
            (basePricePerPerson * taxPercentage / 100) * totalGuests;

        taxWidgets.add(
          Padding(
            padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 16.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Tax on ${pkg.title}',
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  _currency.format(packageTaxAmount),
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }

    return taxWidgets;
  }

  Widget _dottedSeparator() {
    return SizedBox(
      height: 2.h,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const dashWidth = 8.0;
          const dashSpace = 5.0;
          final count = (constraints.maxWidth / (dashWidth + dashSpace))
              .floor();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            mainAxisSize: MainAxisSize.max,
            children: List.generate(count, (_) {
              return Container(
                width: dashWidth,
                height: 1.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDEDED),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              );
            }),
          );
        },
      ),
    );
  }

  Widget _dateBlock({required String label, required String value}) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: isTablet ? 10.sp : 13.w,
              color: Colors.grey,
            ),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 10.sp,
                color: Colors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
