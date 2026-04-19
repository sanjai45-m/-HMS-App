import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/models/stay_view/stay_view_model.dart'
    hide RoomDetail, PackageDetail, CustomerDetail;
import 'package:hms_backoffice/views/new_reservation/select_more_screen.dart';
import 'package:hms_backoffice/views/new_reservation/signature.dart';
import 'package:hms_backoffice/widgets/inputformatter/aadharinputformatter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/utils/helpers.dart';
import '../../models/account/account_list_model.dart';
import '../../models/booking/booking_model.dart';
import '../../models/packages/package_model.dart';
import '../../models/razorpay/razorpay_response_model.dart';
import '../../models/service/service_model.dart';
import '../../models/stay_view/check_availablity_bybranch_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../../providers/booking/booking_provider.dart';
import '../../providers/booking/new_getall_booking_provider.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../providers/packages/package_provider.dart';
import '../../providers/payment_method/payment_method_provider.dart';
import '../../providers/razorpay/create_razorpay_orderid.dart';
import '../../providers/razorpay/create_razorpay_qr.dart';
import '../../providers/razorpay/razorpay_qr_details.dart';
import '../../providers/razorpay/razorpay_response.dart';
import '../../providers/service/service_provider.dart';
import '../../providers/stay_view/check_availablity_bybranch_provider.dart';
import '../../providers/travel_agent/travel_agent_provider.dart';
import '../../providers/web_config/get_web_config_provider.dart';
import '../../widgets/directwalk_in/directwalk_in_cards.dart';
import '../../widgets/directwalk_in/reusable_textfield.dart';
import '../../widgets/new_label_fields.dart';
import '../../widgets/scanner/id_proof_scanner_page.dart';
import '../expenses/addexpense_screen.dart';
import '../razorpay/qr_payment_dialog.dart';
import '../reservation_management/latest_reservation/latest_reservation_list_screen.dart';
import '../reservation_management/latest_reservation/new_checkin_list_screen.dart';

class DirectWalkInScreen extends StatefulWidget {
  final int? roomId;
  final int? roomTypeId;
  final String? initialRoomTypeName;
  final String? initialRoomNo;
  final bool isReservation;

  const DirectWalkInScreen({
    super.key,
    this.roomId,
    this.roomTypeId,
    this.initialRoomTypeName,
    this.initialRoomNo,
    this.isReservation = false,
  });

  @override
  State<DirectWalkInScreen> createState() => _DirectWalkInScreenState();
}

class _DirectWalkInScreenState extends State<DirectWalkInScreen> {
  DateTime? checkInDate;
  DateTime? checkOutDate;
  bool isChecked = false;
  bool isVip = false;
  bool _isModalOpen = false;
  bool _prevHasGuestDetails = false;
  final FocusNode noOfRoomsFocusNode = FocusNode();
  final TextEditingController noOfRoomsController = TextEditingController(
    text: '01',
  );
  final FocusNode amountFocusNode = FocusNode();
  final TextEditingController guestNameController = TextEditingController();
  final TextEditingController guestMobileController = TextEditingController();
  final TextEditingController guestEmailController = TextEditingController();
  final TextEditingController idNumberController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  final TextEditingController discountAmountController =
      TextEditingController();
  final TextEditingController companyController = TextEditingController();
  final TextEditingController refNoController = TextEditingController();
  final TextEditingController gstController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  bool _prefilled = false;
  String? selectedAgent;
  Uint8List? _customerSignatureBytes;
  bool userChangedFromTime = false;
  DateTime? _backendCheckInDate;
  DateTime? _backendCheckOutDate;
  VoidCallback? _availabilityListener;
  final TextEditingController _bankSearchController = TextEditingController();
  final FocusNode _bankSearchFocusNode = FocusNode();
  bool _razorpayOpen = false;
  late CheckAvailablityBybranchProvider _availabilityProvider;
  bool _userManuallyPickedTime = false;
  TimeOfDay _uiDisplayTime = const TimeOfDay(hour: 14, minute: 0);
  TimeOfDay checkInTod = const TimeOfDay(hour: 14, minute: 0);
  TimeOfDay checkOutTod = const TimeOfDay(hour: 12, minute: 0);

  late Razorpay _razorpay;
  int? _currentPayIndex;
  String userName = "";
  String? selectedDiscountType = 'Amount';
  DateTime? selectedDate;
  late String selectedTab;
  List<Map<String, dynamic>> roomDetails = [];
  bool _showBankAccountIdField = false;
  int adultCount = 0;
  int childrenCount = 0;
  String? selectedRoomType;
  String? selectedIdProof;
  String? selectedRoom;
  bool isExpanded = false;
  Map<String, bool> expandedRoomTypes = {};
  double _currentGrandTotal = 0.0;
  XFile? _selectedFile;
  String? _selectedFileName;
  bool _isProcessing = false;
  List<PlatformFile> _selectedFiles = [];
  Timer? _qrPollingTimer;
  int _qrPollingAttempts = 0;
  final int _qrMaxPollingAttempts = 40;
  final Duration _qrPollingInterval = const Duration(seconds: 3);
  String? _currentQrId;
  bool _isQrDialogOpen = false;
  bool _isPollingInProgress = false;
  final Map<int, String> _activeQrIds = {};
  AccountModel? _selectedBankAccount;
  int? _selectedAccountId;
  bool _hasFetchedAgents = false;

  double _payableAtProperty = 0.0;
  TextEditingController _payableAtPropertyController = TextEditingController();
  bool _payableAtPropertyLocked = false;

  final String _secureStoreKey = 'pending_qr_ids_secure';
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final List<String> _idProof = [
    'Aadhar Card',
    'Passport',
    'Driving Licence',
    'Voter ID',
    'Other',
  ];

  bool get _isDirectWalkIn => selectedTab == "Direct Walk -In";

  int? getidlength(String? idproof) {
    switch (idproof) {
      case 'Aadhar Card':
        return 14;
      case 'Passport':
        return null;
      case 'Driving Licence':
        return 16;
      case 'Voter ID':
        return 10;
      case 'Other':
        return null;
      default:
        return null;
    }
  }

  bool get _isAddressEmpty => notesController.text.trim().isEmpty;

  bool get _isNameOrIdEmpty =>
      guestNameController.text.trim().isEmpty ||
      idNumberController.text.trim().isEmpty;

  Map<String, dynamic>? prefilledBookingData;
  List<Map<String, dynamic>> paymentEntries = [
    {
      "amountController": TextEditingController(),
      "paymentMethod": null,
      "otaPaymentType": null,
      "refController": TextEditingController(),
      "payableAtPropertyController": TextEditingController(),
      "isLocked": false,
      "selectedBankAccount": null,
      "selectedAccountId": null,
    },
  ];

  bool get _hasGuestDetails =>
      guestNameController.text.trim().isNotEmpty &&
      guestMobileController.text.trim().isNotEmpty;

  void _clearRoomDetails() {
    for (final r in roomDetails) {
      final ctrl = r["discountController"];
      if (ctrl is TextEditingController) {
        ctrl.dispose();
      }
    }

    roomDetails
      ..clear()
      ..add({
        "roomType": null,
        "roomNumber": null,
        "selectedItems": null,
        "adultCount": 0,
        "childrenCount": 0,
        "maxAdultCount": 0,
        "maxChildCount": 0,
        "discountController": TextEditingController(text: '0'),
      });

    noOfRoomsController.text = '01';
  }
  TextEditingController phoneController = TextEditingController();
  String countryCode = '';
  @override
  void initState() {
    super.initState();
    final webConfig = context
        .read<GetWebConfigProvider>()
        .webConfiguration
        ?.config;

    checkInTod = _parseTime(
      webConfig?.checkInTime,
      const TimeOfDay(hour: 14, minute: 0),
    );

    checkOutTod = _parseTime(
      webConfig?.checkOutTime,
      const TimeOfDay(hour: 12, minute: 0),
    );

    final now = DateTime.now();

    if (widget.isReservation) {
      selectedTab = "Reservation";

      final checkIn = DateTime(
        now.year,
        now.month,
        now.day + 1,
        checkInTod.hour,
        checkInTod.minute,
      );

      final checkOut = DateTime(
        now.year,
        now.month,
        now.day + 2,
        checkOutTod.hour,
        checkOutTod.minute,
      );

      checkInDate = checkIn;
      checkOutDate = checkOut;

      _backendCheckInDate = checkIn;
      _backendCheckOutDate = checkOut;
    } else {
      selectedTab = "Direct Walk -In";

      final uiCheckIn = DateTime(
        now.year,
        now.month,
        now.day,
        checkInTod.hour,
        checkInTod.minute,
      );

      final uiCheckOut = DateTime(
        now.year,
        now.month,
        now.day + 1,
        checkOutTod.hour,
        checkOutTod.minute,
      );

      checkInDate = uiCheckIn;
      checkOutDate = uiCheckOut;

      _backendCheckInDate = DateTime.now();
      _backendCheckOutDate = uiCheckOut;

      _userManuallyPickedTime = false;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasFetchedAgents && mounted) {
        final travelAgentProvider = context.read<TravelAgentProvider>();
        travelAgentProvider.fetchTravelAgents(statusType: "active");
        _hasFetchedAgents = true;
      }
      if (mounted) {
        final paymentMethodProvider = context.read<PaymentMethodProvider>();
        paymentMethodProvider.fetchPaymentMethods(statusType: "active");
        _hasFetchedAgents = true;
      }
    });

    final provider = Provider.of<CheckAvailablityBybranchProvider>(
      context,
      listen: false,
    );
    _availabilityProvider = provider;
    final int? initialRoomTypeId = widget.roomTypeId;
    final String? initialRoomTypeName = widget.initialRoomTypeName;
    final int? initialRoomId = widget.roomId;
    final String? initialRoomNo = widget.initialRoomNo;

    _updateRoomList();
    noOfRoomsController.addListener(_updateRoomList);
    _availabilityListener = () {
      final avail = _availabilityProvider.availabilityData;
      if (!_prefilled &&
          mounted &&
          avail != null &&
          (avail.availableCount?.isNotEmpty ?? false)) {
        AvailableByBranchRoomType? matchedType;
        if (initialRoomTypeId != null) {
          try {
            matchedType = avail.availableCount.firstWhere(
              (e) => e.roomTypeId == initialRoomTypeId,
            );
          } catch (e) {
            matchedType = null;
          }
        }
        if (matchedType == null && (initialRoomTypeName?.isNotEmpty ?? false)) {
          try {
            matchedType = avail.availableCount.firstWhere(
              (e) => e.roomTypeName == initialRoomTypeName,
            );
          } catch (e) {
            matchedType = null;
          }
        }

        if (matchedType != null) {
          if (roomDetails.isEmpty) {
            roomDetails.add({
              "roomType": null,
              "roomNumber": null,
              "selectedItems": null,
              "adultCount": 0,
              "childrenCount": 0,
              "maxAdultCount": 0,
              "maxChildCount": 0,
            });
          }

          AvailableByBranchRoomDetail? matchedRoomDetail;
          if (initialRoomId != null) {
            try {
              matchedRoomDetail = matchedType.roomDetails.firstWhere(
                (r) => r.roomId == initialRoomId,
              );
            } catch (e) {
              matchedRoomDetail = null;
            }
          }
          if (matchedRoomDetail == null &&
              (initialRoomNo?.isNotEmpty ?? false)) {
            try {
              matchedRoomDetail = matchedType.roomDetails.firstWhere(
                (r) => r.roomNo == initialRoomNo,
              );
            } catch (e) {
              matchedRoomDetail = null;
            }
          }

          if (!mounted) return;
          setState(() {
            roomDetails[0]["roomType"] = matchedType?.roomTypeName;
            roomDetails[0]["roomNumber"] = matchedRoomDetail?.roomNo;
            roomDetails[0]["maxAdultCount"] = matchedType?.adultCount ?? 0;
            roomDetails[0]["maxChildCount"] = matchedType?.childCount ?? 0;
            if ((roomDetails[0]["adultCount"] ?? 0) == 0) {
              roomDetails[0]["adultCount"] = 0;
            }
            roomDetails[0]["childrenCount"] =
                roomDetails[0]["childrenCount"] ?? 0;
          });
          _prefilled = true;
        }
      }
    };

    _availabilityProvider.addListener(_availabilityListener!);
    selectedTab = widget.isReservation ? "Reservation" : "Direct Walk -In";
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && checkInDate != null && checkOutDate != null) {
        _availabilityProvider.resetAvailability();
        _availabilityProvider.checkAvailabilityByBranch(
          _backendCheckInDate!,
          _backendCheckOutDate!,
          context: context,
        );
      }
    });

    _loadUserData();

    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleRazorpaySuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleRazorpayError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    _loadPendingQrIdsFromSecureStorage();
    guestNameController.addListener(_onGuestFieldsChanged);
    guestMobileController.addListener(_onGuestFieldsChanged);
    for (var r in roomDetails) {
      if (r["discountController"] == null) {
        r["discountController"] = TextEditingController(
          text: (r["discount"]?.toString() ?? '0'),
        );
      }
    }
    _prevHasGuestDetails = _hasGuestDetails;
  }

  void _refreshAvailability() {
    if (!mounted || checkInDate == null || checkOutDate == null) return;

    _prefilled = false;

    roomDetails
      ..clear()
      ..add({
        "roomType": null,
        "roomNumber": null,
        "selectedItems": null,
        "adultCount": 0,
        "childrenCount": 0,
        "maxAdultCount": 0,
        "maxChildCount": 0,
        "discountController": TextEditingController(text: '0'),
      });

    _availabilityProvider.resetAvailability();
    _availabilityProvider.checkAvailabilityByBranch(
      _backendCheckInDate!,
      _backendCheckOutDate!,
      context: context,
    );
  }

  @override
  void dispose() {
    _hasFetchedAgents = false;
    _stopQrPolling();
    try {
      _razorpay.clear();
    } catch (e) {}

    try {
      guestNameController.removeListener(_onGuestFieldsChanged);
      guestMobileController.removeListener(_onGuestFieldsChanged);
    } catch (_) {}

    try {
      for (var r in roomDetails) {
        final ctrl = r["discountController"];
        if (ctrl is TextEditingController) {
          ctrl.dispose();
        }
      }
      noOfRoomsFocusNode.dispose();
      amountFocusNode.dispose();
      noOfRoomsController.dispose();
      guestNameController.dispose();
      guestMobileController.dispose();
      guestEmailController.dispose();
      idNumberController.dispose();
      notesController.dispose();
      discountAmountController.dispose();
      companyController.dispose();
      refNoController.dispose();
      gstController.dispose();
      dateController.dispose();

      for (var entry in paymentEntries) {
        try {
          final amt = entry["amountController"] as TextEditingController?;
          final ref = entry["refController"] as TextEditingController?;
          amt?.dispose();
          ref?.dispose();
        } catch (_) {}
      }
      _selectedFiles.clear();

      debugPrint('[Screen] controllers & focus nodes disposed');
    } catch (e) {
      debugPrint('[Screen] dispose controllers error: $e');
    }

    super.dispose();
  }

  double _calculateTotalPayments() {
    return paymentEntries.fold<double>(
      0.0,
      (sum, entry) =>
          sum +
          (double.tryParse(
                (entry["amountController"] as TextEditingController).text
                    .replaceAll(',', '')
                    .trim(),
              ) ??
              0.0),
    );
  }

  int calculateNights() {
    if (checkInDate == null || checkOutDate == null) return 0;

    final d1 = DateTime(
      checkInDate!.year,
      checkInDate!.month,
      checkInDate!.day,
    );
    final d2 = DateTime(
      checkOutDate!.year,
      checkOutDate!.month,
      checkOutDate!.day,
    );

    int n = d2.difference(d1).inDays;

    if (checkOutDate!.hour >= 18) {
      n += 1;
    }

    return n <= 0 ? 1 : n;
  }

  // bool _shouldShowPayableAtProperty() {
  //   for (var entry in paymentEntries) {
  //     final paymentMethod = entry["paymentMethod"];
  //
  //     if (paymentMethod == "POS - Indian Bank" ||
  //         paymentMethod == "Paytm" ||
  //         paymentMethod == "Cash" ||
  //         paymentMethod == "POS" ||
  //         paymentMethod == "UPI" ||
  //         paymentMethod == "PrepaidWithOTA") {
  //       return true;
  //     }
  //
  //     // if (paymentMethod == "OTA" &&
  //     //     entry["otaPaymentType"] != null &&
  //     //     entry["otaPaymentType"] != "Prepaid with OTA") {
  //     //   return true;
  //     // }
  //   }
  //   return false;
  // }

  double _calculateTotalPayableAtProperty() {
    double totalPayableAtProperty = 0.0;
    for (var entry in paymentEntries) {
      final payableCtrl = entry["payableAtPropertyController"];
      if (payableCtrl is TextEditingController) {
        final textValue = payableCtrl.text.replaceAll(',', '').trim();
        if (textValue.isNotEmpty) {
          totalPayableAtProperty += double.tryParse(textValue) ?? 0.0;
        }
      }
    }
    return totalPayableAtProperty;
  }

  TimeOfDay _parseTime(String? time, TimeOfDay fallback) {
    if (time == null || time.isEmpty) return fallback;

    try {
      final parts = time.split(':');
      if (parts.length < 2) return fallback;

      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);

      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return fallback;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CheckAvailablityBybranchProvider>(
      builder: (context, availabilityProvider, _) {
        return ResponsiveBuilder(
          builder: (context, sizingInfo) {
            Map<String, double> _computeRoomAmounts({
              required Map<String, dynamic> room,
              required AvailableByBranchRoomType roomType,
              required int nights,
            }) {
              double unit = roomType.basePrice;
              if ((roomType.discountDetails ?? []).isNotEmpty) {
                final d = roomType.discountDetails.first;
                final dp = (d.discountedPrice ?? 0.0);
                if (dp > 0) unit = dp;
              }
              final ctrl = room["discountController"];
              double additionalDiscount = 0.0;
              if (ctrl is TextEditingController) {
                additionalDiscount =
                    double.tryParse(ctrl.text.replaceAll(',', '').trim()) ??
                    0.0;
              } else if (room["discount"] != null) {
                additionalDiscount =
                    double.tryParse(room["discount"].toString()) ?? 0.0;
              }
              double unitAfterAdditional = unit;
              final baseForNights = (unit * nights) - additionalDiscount;
              if (unitAfterAdditional < 0) unitAfterAdditional = 0.0;

              final taxAmount = (roomType.taxDetails ?? []).fold<double>(0.0, (
                sum,
                t,
              ) {
                final pct = (t.taxPercentage ?? 0.0) / 100.0;
                return sum + (baseForNights * pct);
              });
              final total = baseForNights + taxAmount;
              return {
                "unit": unit,
                "additionalDiscount": additionalDiscount,
                "unitAfterAdditional": unitAfterAdditional,
                "baseForNights": baseForNights,
                "taxAmount": taxAmount,
                "total": total,
              };
            }

            final isTablet =
                sizingInfo.deviceScreenType == DeviceScreenType.tablet;
            final nights = calculateNights();
            double subtotal = 0.0;
            double addonsTotal = 0.0;
            double servicesTotal = 0.0;
            double packagesTotal = 0.0;
            double roomTaxTotal = 0.0;
            double addonsBaseTotal = 0.0;
            double servicesBaseTotal = 0.0;
            double packagesBaseTotal = 0.0;

            if (nights > 0) {
              for (var room in roomDetails) {
                if (room["roomType"] == null) continue;
                final roomType = availabilityProvider
                    .availabilityData
                    ?.availableCount
                    .firstWhere(
                      (e) => e.roomTypeName == room["roomType"],
                      orElse: () => AvailableByBranchRoomType(
                        roomTypeId: 0,
                        roomTypeName: '',
                        description: '',
                        adultCount: 0,
                        childCount: 0,
                        basePrice: 0.0,
                        discountDetails: [],
                        taxAmount: 0.0,
                        branchId: 0,
                        branchName: '',
                        squareFeet: '',
                        status: false,
                        totalAmount: 0.0,
                        totalAvailableRooms: 0,
                        roomDetails: [],
                        images: [],
                        taxDetails: [],
                        roomTypeAmenity: [],
                        addon: [],
                      ),
                    );
                if (roomType!.roomTypeName.isEmpty) continue;

                final amounts = _computeRoomAmounts(
                  room: room,
                  roomType: roomType,
                  nights: nights,
                );
                subtotal += amounts["baseForNights"] ?? 0.0;
                roomTaxTotal += amounts["taxAmount"] ?? 0.0;

                if (room["selectedItems"] != null) {
                  final items = room["selectedItems"];
                  final addOns = (items["addOns"] ?? []) as List;
                  final services = (items["services"] ?? []) as List;
                  final pkg = items["package"];
                  for (var a in addOns) {
                    final price = (a["totalPrice"] ?? a["price"] ?? 0.0)
                        .toDouble();
                    final basePrice = (a["price"] ?? 0.0).toDouble();
                    addonsTotal += price;
                    addonsBaseTotal += basePrice;
                  }
                  for (var s in services) {
                    final totalWithTax = (s["totalPrice"] ?? 0.0).toDouble();
                    final basePrice = (s["price"] ?? 0.0).toDouble();
                    servicesTotal += totalWithTax;
                    servicesBaseTotal += basePrice;
                  }
                  if (pkg != null) {
                    final totalWithTax = (pkg["totalPrice"] ?? 0.0).toDouble();
                    final basePrice = (pkg["price"] ?? 0.0).toDouble();
                    packagesTotal += totalWithTax;
                    packagesBaseTotal += basePrice;
                  }
                }
              }
            }

            double baseGrandTotal =
                subtotal +
                roomTaxTotal +
                addonsTotal +
                servicesTotal +
                packagesTotal;
            final bool isPercentage = false;

            double grandTotal = baseGrandTotal;
            if (isVip) {
              grandTotal = 0;
            }
            if (grandTotal < 0) grandTotal = 0;
            _currentGrandTotal = grandTotal;

            final double totalPayments = paymentEntries.fold<double>(0.0, (
              sum,
              entry,
            ) {
              try {
                final TextEditingController? amtCtrl =
                    entry["amountController"] as TextEditingController?;
                if (amtCtrl == null) return sum;
                return sum +
                    (double.tryParse(amtCtrl.text.replaceAll(',', '').trim()) ??
                        0.0);
              } catch (_) {
                return sum;
              }
            });

            double totalDue = isVip ? 0 : (grandTotal - totalPayments);
            if (totalDue < 0) totalDue = 0;
            bool _requiresBankAccount(String? method) {
              final m = method?.replaceAll(" ", "").toLowerCase();
              return m == "pos-indianbank" ||
                  m == "pos" ||
                  m == "paytm" ||
                  m == "upi";
            }

            return WillPopScope(
              onWillPop: _handleWillPop,
              child: Stack(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () => FocusScope.of(context).unfocus(),
                    child: Scaffold(
                      backgroundColor: const Color(0xFFE3E8E3),
                      bottomNavigationBar: SafeArea(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 4,
                                offset: const Offset(0, -2),
                              ),
                            ],
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          child: Consumer<CheckAvailablityBybranchProvider>(
                            builder: (context, provider, _) {
                              if (checkInDate == null || checkOutDate == null) {
                                return const SizedBox.shrink();
                              }
                              final nights = calculateNights();
                              int effectiveNights = nights <= 0 ? 1 : nights;
                              double roomsBaseTotal = 0.0;
                              double addonsTotal = 0.0;
                              double servicesTotal = 0.0;
                              double packagesTotal = 0.0;
                              double roomTaxTotal = 0.0;
                              double addonsBaseTotal = 0.0;
                              double servicesBaseTotal = 0.0;
                              double packagesBaseTotal = 0.0;
                              final Map<String, Map<String, dynamic>> grouped =
                                  {};
                              final List<Map<String, dynamic>> displayedAddOns =
                                  [];
                              final List<Map<String, dynamic>>
                              displayedServices = [];
                              final List<Map<String, dynamic>>
                              displayedPackages = [];
                              for (var room in roomDetails) {
                                if (room["roomType"] == null) continue;
                                final roomType = provider
                                    .availabilityData
                                    ?.availableCount
                                    .firstWhere(
                                      (e) => e.roomTypeName == room["roomType"],
                                      orElse: () => AvailableByBranchRoomType(
                                        roomTypeId: 0,
                                        roomTypeName: '',
                                        description: '',
                                        adultCount: 0,
                                        childCount: 0,
                                        basePrice: 0.0,
                                        discountDetails: [],
                                        taxAmount: 0.0,
                                        branchId: 0,
                                        branchName: '',
                                        squareFeet: '',
                                        status: false,
                                        totalAmount: 0.0,
                                        totalAvailableRooms: 0,
                                        roomDetails: [],
                                        images: [],
                                        taxDetails: [],
                                        roomTypeAmenity: [],
                                        addon: [],
                                      ),
                                    );
                                if (roomType!.roomTypeName.isEmpty) continue;

                                if (grouped.containsKey(
                                  roomType.roomTypeName,
                                )) {
                                  grouped[roomType.roomTypeName]!["count"]++;
                                } else {
                                  grouped[roomType.roomTypeName] = {
                                    "roomType": roomType,
                                    "count": 1,
                                  };
                                }

                                double roomUnitPrice = roomType.basePrice;
                                if (roomType.discountDetails.isNotEmpty) {
                                  final d = roomType.discountDetails.first;
                                  final dp = (d.discountedPrice ?? 0.0);
                                  if (dp > 0) roomUnitPrice = dp;
                                }

                                final ctrl = room["discountController"];
                                double roomAdditionalDiscount = 0.0;
                                if (ctrl is TextEditingController) {
                                  roomAdditionalDiscount =
                                      double.tryParse(
                                        ctrl.text.replaceAll(',', '').trim(),
                                      ) ??
                                      0.0;
                                } else if (room["discount"] != null) {
                                  roomAdditionalDiscount =
                                      double.tryParse(
                                        room["discount"].toString(),
                                      ) ??
                                      0.0;
                                }
                                double roomPriceAfterAdditional =
                                    roomUnitPrice - roomAdditionalDiscount;
                                if (roomPriceAfterAdditional < 0)
                                  roomPriceAfterAdditional = 0.0;

                                final roomTaxForThisRoom = roomType.taxDetails
                                    .fold<double>(0.0, (sum, tax) {
                                      return sum +
                                          ((roomPriceAfterAdditional *
                                                  nights *
                                                  tax.taxPercentage) /
                                              100);
                                    });

                                roomTaxTotal += roomTaxForThisRoom;
                                final double roomBaseUi =
                                    (roomUnitPrice * nights) -
                                    roomAdditionalDiscount;
                                roomsBaseTotal += roomBaseUi;

                                if (room["selectedItems"] != null) {
                                  final items = room["selectedItems"];
                                  final addOns =
                                      (items["addOns"] ?? []) as List;
                                  final services =
                                      (items["services"] ?? []) as List;
                                  final pkg = items["package"];

                                  for (var a in addOns) {
                                    final basePrice = (a["price"] ?? 0.0)
                                        .toDouble();
                                    final taxAmount = (a["taxAmount"] ?? 0.0)
                                        .toDouble();
                                    final totalWithTax = basePrice + taxAmount;
                                    addonsTotal += totalWithTax;
                                    addonsBaseTotal += basePrice;
                                    displayedAddOns.add({
                                      "title":
                                          "${a['title']} (Room ${roomDetails.indexOf(room) + 1})",
                                      "price": basePrice,
                                      "basePrice": basePrice,
                                      "taxAmount": taxAmount,
                                      "taxDetails": a["taxDetails"] ?? [],
                                    });
                                  }
                                  for (var s in services) {
                                    final basePrice = (s["price"] ?? 0.0)
                                        .toDouble();
                                    final taxAmount = (s["taxAmount"] ?? 0.0)
                                        .toDouble();
                                    final totalWithTax = basePrice + taxAmount;
                                    final count = s["count"] ?? 1;
                                    servicesTotal += totalWithTax;
                                    servicesBaseTotal += basePrice;
                                    displayedServices.add({
                                      "title":
                                          "$count x ${s['title']} (Room ${roomDetails.indexOf(room) + 1})",
                                      "price": basePrice,
                                      "basePrice": basePrice,
                                      "taxAmount": taxAmount,
                                      "taxDetails": s["taxDetails"] ?? [],
                                      "count": count,
                                    });
                                  }

                                  if (pkg != null) {
                                    final int selectedPackageId =
                                        (pkg["packageId"] ?? 0) as int;
                                    final packageProvider =
                                        Provider.of<TouristPackageProvider>(
                                          context,
                                          listen: false,
                                        );
                                    final matchedPackage = packageProvider
                                        .touristPackageList
                                        .firstWhere(
                                          (p) =>
                                              p.packageId == selectedPackageId,
                                          orElse: () => PackageModel(
                                            packageId: 0,
                                            packageName: '',
                                            branchId: 0,
                                            branchName: '',
                                            packageCategoryId: 0,
                                            packageCategoryName: '',
                                            numberOfDays: 0,
                                            maximumNoOfPerson: 0,
                                            quickItinerary: '',
                                            packagePricePerPerson: 0.0,
                                            status: false,
                                            inclusions: [],
                                            exclusions: [],
                                            images: [],
                                            taxes: [],
                                            discounts: [],
                                            taxAmount: 0.0,
                                            totalAmountWithTax: 0.0,
                                            itinerary: [],
                                          ),
                                        );
                                    final int personCountForRoom =
                                        ((room["adultCount"] ?? 0) as int) +
                                                ((room["childrenCount"] ?? 0)
                                                    as int) >
                                            0
                                        ? (((room["adultCount"] ?? 0) as int) +
                                              ((room["childrenCount"] ?? 0)
                                                  as int))
                                        : (pkg["personCount"] ?? 1);
                                    if (matchedPackage.packageId != 0) {
                                      final double basePrice =
                                          matchedPackage.packagePricePerPerson *
                                          personCountForRoom;
                                      final double taxAmount = matchedPackage
                                          .taxes
                                          .fold<double>(0.0, (sum, t) {
                                            return sum +
                                                ((matchedPackage
                                                            .packagePricePerPerson *
                                                        (t.taxPercentage /
                                                            100)) *
                                                    personCountForRoom);
                                          });
                                      final double totalWithTax =
                                          basePrice + taxAmount;
                                      packagesTotal += totalWithTax;
                                      packagesBaseTotal += basePrice;
                                      displayedPackages.add({
                                        "title":
                                            "${pkg['title']} (Room ${roomDetails.indexOf(room) + 1})",
                                        "price": basePrice,
                                        "basePrice": basePrice,
                                        "taxAmount": taxAmount,
                                        "taxDetails": matchedPackage.taxes
                                            .map(
                                              (t) => {
                                                "taxId": t.taxId,
                                                "taxName": t.taxName,
                                                "taxPercentage":
                                                    t.taxPercentage,
                                                "taxAmount":
                                                    ((matchedPackage
                                                            .packagePricePerPerson *
                                                        (t.taxPercentage /
                                                            100)) *
                                                    personCountForRoom),
                                              },
                                            )
                                            .toList(),
                                        "personCount": personCountForRoom,
                                        "packageId": matchedPackage.packageId,
                                      });
                                    } else {
                                      final basePrice = (pkg["price"] ?? 0.0)
                                          .toDouble();
                                      final taxAmount =
                                          (pkg["taxAmount"] ?? 0.0).toDouble();
                                      final totalWithTax =
                                          basePrice + taxAmount;
                                      packagesTotal += totalWithTax;
                                      packagesBaseTotal += basePrice;
                                      displayedPackages.add({
                                        "title":
                                            "${pkg['title']} (Room ${roomDetails.indexOf(room) + 1})",
                                        "price": basePrice,
                                        "basePrice": basePrice,
                                        "taxAmount": taxAmount,
                                        "taxDetails": pkg["taxDetails"] ?? [],
                                        "personCount": pkg["personCount"] ?? 1,
                                        "packageId": pkg["packageId"] ?? 0,
                                      });
                                    }
                                  }
                                }
                              }

                              double baseGrandTotal =
                                  roomsBaseTotal +
                                  roomTaxTotal +
                                  addonsTotal +
                                  servicesTotal +
                                  packagesTotal;
                              final bool isPercentage = false;

                              double grandTotal = baseGrandTotal;
                              double billTotal = baseGrandTotal;
                              if (isVip) {
                                grandTotal = 0;
                              }
                              if (grandTotal < 0) grandTotal = 0;
                              _currentGrandTotal = grandTotal;

                              // final totalPayments = paymentEntries.fold<double>(
                              //   0.0,
                              //   (sum, entry) =>
                              //       sum +
                              //       (double.tryParse(
                              //             entry["amountController"].text,
                              //           ) ??
                              //           0.0),
                              // );

                              final totalPayments = _calculateTotalPayments();
                              double totalDue = isVip
                                  ? 0
                                  : (grandTotal - totalPayments);
                              if (totalDue < 0) totalDue = 0;
                              double billTotalDisplay = grandTotal;
                              return KeyboardAvoidingWrapper(
                                enable: true,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // GestureDetector(
                                    //   onTap: () => setState(
                                    //         () => isExpanded = !isExpanded,
                                    //   ),
                                    //   child: Row(
                                    //     mainAxisAlignment:
                                    //     MainAxisAlignment.spaceBetween,
                                    //     children: [
                                    //       Text(
                                    //         selectedTab == "Reservation"
                                    //             ? "Total Due at Reservation"
                                    //             : "Total Due at Check-In",
                                    //         style: TextStyle(
                                    //           fontSize: isTablet ? 8.sp : 13.sp,
                                    //           fontWeight: FontWeight.w600,
                                    //         ),
                                    //       ),
                                    //       Icon(
                                    //         isExpanded
                                    //             ? Icons.keyboard_arrow_up_rounded
                                    //             : Icons
                                    //             .keyboard_arrow_down_rounded,
                                    //         size: isTablet ? 15.sp : 24.sp,
                                    //       ),
                                    //     ],
                                    //   ),
                                    // ),
                                    // SizedBox(height: 6.h),
                                    // Text(
                                    //   "₹${totalDue.toStringAsFixed(2)}",
                                    //   style: TextStyle(
                                    //     fontSize: isTablet ? 8.sp : 15.sp,
                                    //     fontWeight: FontWeight.bold,
                                    //     color: const Color(0xFFE13535),
                                    //   ),
                                    // ),
                                    // if (isExpanded)
                                    Padding(
                                      padding: EdgeInsets.only(top: 8.h),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // ...grouped.entries.map((entry) {
                                          //   final roomType =
                                          //       entry.value["roomType"]
                                          //           as AvailableByBranchRoomType;
                                          //   final count =
                                          //       entry.value["count"] as int;
                                          //   final nightsText = nights > 1
                                          //       ? "($nights nights)"
                                          //       : "($nights night)";
                                          //   final label = count > 1
                                          //       ? "$count × ${roomType.roomTypeName} $nightsText"
                                          //       : "${roomType.roomTypeName} $nightsText";
                                          //
                                          //   final double unitForDisplay = (() {
                                          //     if ((roomType.discountDetails ?? [])
                                          //         .isNotEmpty) {
                                          //       final d = roomType
                                          //           .discountDetails
                                          //           .first;
                                          //       final dp =
                                          //           (d.discountedPrice ?? 0.0);
                                          //       if (dp > 0) return dp;
                                          //     }
                                          //     return roomType.basePrice;
                                          //   })();
                                          //   final double additionalPerRoom = (() {
                                          //     double sum = 0.0;
                                          //     for (var r in roomDetails) {
                                          //       if (r["roomType"] ==
                                          //           roomType.roomTypeName) {
                                          //         final ctrl =
                                          //             r["discountController"];
                                          //         if (ctrl
                                          //             is TextEditingController) {
                                          //           sum +=
                                          //               double.tryParse(
                                          //                 ctrl.text
                                          //                     .replaceAll(',', '')
                                          //                     .trim(),
                                          //               ) ??
                                          //               0.0;
                                          //         } else if (r["discount"] !=
                                          //             null) {
                                          //           sum +=
                                          //               double.tryParse(
                                          //                 r["discount"]
                                          //                     .toString(),
                                          //               ) ??
                                          //               0.0;
                                          //         }
                                          //       }
                                          //     }
                                          //     final avg = count > 0
                                          //         ? (sum / count)
                                          //         : 0.0;
                                          //     return avg;
                                          //   })();
                                          //   final double
                                          //   unitAfterAdditionalDisplay =
                                          //       (unitForDisplay -
                                          //               additionalPerRoom) <
                                          //           0
                                          //       ? 0.0
                                          //       : (unitForDisplay -
                                          //             additionalPerRoom);
                                          //   final totalBase =
                                          //       unitAfterAdditionalDisplay *
                                          //       nights *
                                          //       count;
                                          //   final taxTotal = roomType.taxDetails
                                          //       .fold<double>(0.0, (sum, t) {
                                          //         return sum +
                                          //             ((unitAfterAdditionalDisplay *
                                          //                     nights *
                                          //                     count) *
                                          //                 (t.taxPercentage /
                                          //                     100));
                                          //       });
                                          //
                                          //   final hasTaxes =
                                          //       roomType.taxDetails.isNotEmpty;
                                          //   final expanded =
                                          //       expandedRoomTypes[roomType
                                          //           .roomTypeName] ??
                                          //       false;
                                          //   return Padding(
                                          //     padding: EdgeInsets.only(
                                          //       bottom: 8.h,
                                          //     ),
                                          //     child: Column(
                                          //       crossAxisAlignment:
                                          //           CrossAxisAlignment.start,
                                          //       children: [
                                          //         GestureDetector(
                                          //           onTap: hasTaxes
                                          //               ? () => setState(() {
                                          //                   expandedRoomTypes[roomType
                                          //                           .roomTypeName] =
                                          //                       !expanded;
                                          //                 })
                                          //               : null,
                                          //           // disable tap if no taxes
                                          //           behavior: HitTestBehavior
                                          //               .translucent,
                                          //           child: Row(
                                          //             mainAxisAlignment:
                                          //                 MainAxisAlignment
                                          //                     .spaceBetween,
                                          //             children: [
                                          //               Row(
                                          //                 children: [
                                          //                   Text(
                                          //                     label,
                                          //                     style: TextStyle(
                                          //                       fontSize: isTablet
                                          //                           ? 8.sp
                                          //                           : 12.sp,
                                          //                       fontWeight:
                                          //                           FontWeight
                                          //                               .w600,
                                          //                       color: Colors
                                          //                           .black87,
                                          //                     ),
                                          //                   ),
                                          //                   if (hasTaxes) ...[
                                          //                     SizedBox(
                                          //                       width: 4.w,
                                          //                     ),
                                          //                     Icon(
                                          //                       expanded
                                          //                           ? Icons
                                          //                                 .keyboard_arrow_up_rounded
                                          //                           : Icons
                                          //                                 .keyboard_arrow_down_rounded,
                                          //                       size: isTablet
                                          //                           ? 8.sp
                                          //                           : 18.sp,
                                          //                       color: Colors
                                          //                           .grey[700],
                                          //                     ),
                                          //                   ],
                                          //                 ],
                                          //               ),
                                          //               Text(
                                          //                 "₹${(totalBase).toStringAsFixed(2)}",
                                          //                 style: TextStyle(
                                          //                   fontSize: isTablet
                                          //                       ? 8.sp
                                          //                       : 12.sp,
                                          //                   fontWeight:
                                          //                       FontWeight.w500,
                                          //                 ),
                                          //               ),
                                          //             ],
                                          //           ),
                                          //         ),
                                          //         if (expanded && hasTaxes)
                                          //           Padding(
                                          //             padding: EdgeInsets.only(
                                          //               left: 12.w,
                                          //               top: 6.h,
                                          //               bottom: 4.h,
                                          //             ),
                                          //             child: Column(
                                          //               children: roomType.taxDetails.map((
                                          //                 tax,
                                          //               ) {
                                          //                 final double
                                          //                 taxAmountForThisTax =
                                          //                     ((unitAfterAdditionalDisplay *
                                          //                         nights *
                                          //                         count) *
                                          //                     (tax.taxPercentage /
                                          //                         100));
                                          //                 return Padding(
                                          //                   padding:
                                          //                       EdgeInsets.only(
                                          //                         bottom: 2.h,
                                          //                       ),
                                          //                   child: Row(
                                          //                     mainAxisAlignment:
                                          //                         MainAxisAlignment
                                          //                             .spaceBetween,
                                          //                     children: [
                                          //                       Text(
                                          //                         "${tax.taxName} (${tax.taxPercentage.toStringAsFixed(0)}%)",
                                          //                         style: TextStyle(
                                          //                           fontSize:
                                          //                               isTablet
                                          //                               ? 8.sp
                                          //                               : 11.sp,
                                          //                           color: Colors
                                          //                               .grey[700],
                                          //                         ),
                                          //                       ),
                                          //                       Text(
                                          //                         "₹${taxAmountForThisTax.toStringAsFixed(2)}",
                                          //                         style: TextStyle(
                                          //                           fontSize:
                                          //                               isTablet
                                          //                               ? 8.sp
                                          //                               : 11.sp,
                                          //                           color: Colors
                                          //                               .grey[700],
                                          //                         ),
                                          //                       ),
                                          //                     ],
                                          //                   ),
                                          //                 );
                                          //               }).toList(),
                                          //             ),
                                          //           ),
                                          //       ],
                                          //     ),
                                          //   );
                                          // }).toList(),
                                          // if (displayedAddOns.isNotEmpty) ...[
                                          //   SizedBox(height: 6.h),
                                          //   Text(
                                          //     "Add-Ons",
                                          //     style: TextStyle(
                                          //       fontSize: isTablet ? 8.sp : 12.sp,
                                          //       fontWeight: FontWeight.w700,
                                          //       color: Colors.black87,
                                          //     ),
                                          //   ),
                                          //   SizedBox(height: 4.h),
                                          //   ...displayedAddOns.map((addon) {
                                          //     final expanded =
                                          //         expandedRoomTypes["addon_${addon['title']}"] ??
                                          //         false;
                                          //     final hasTaxDetails =
                                          //         (addon['taxDetails']
                                          //                 as List?) !=
                                          //             null &&
                                          //         (addon['taxDetails'] as List)
                                          //             .isNotEmpty;
                                          //     return Column(
                                          //       children: [
                                          //         GestureDetector(
                                          //           onTap: () => setState(() {
                                          //             expandedRoomTypes["addon_${addon['title']}"] =
                                          //                 !expanded;
                                          //           }),
                                          //           child: Row(
                                          //             mainAxisAlignment:
                                          //                 MainAxisAlignment
                                          //                     .spaceBetween,
                                          //             crossAxisAlignment:
                                          //                 CrossAxisAlignment
                                          //                     .center,
                                          //             children: [
                                          //               Row(
                                          //                 children: [
                                          //                   Text(
                                          //                     addon['title'],
                                          //                     style: TextStyle(
                                          //                       fontSize: isTablet
                                          //                           ? 8.sp
                                          //                           : 12.sp,
                                          //                       color: Colors
                                          //                           .grey[700],
                                          //                       fontWeight:
                                          //                           FontWeight
                                          //                               .w500,
                                          //                     ),
                                          //                   ),
                                          //                   if (hasTaxDetails) ...[
                                          //                     SizedBox(
                                          //                       width: 1.w,
                                          //                     ),
                                          //                     Icon(
                                          //                       expanded
                                          //                           ? Icons
                                          //                                 .keyboard_arrow_up_rounded
                                          //                           : Icons
                                          //                                 .keyboard_arrow_down_rounded,
                                          //                       size: isTablet
                                          //                           ? 13.sp
                                          //                           : 16.sp,
                                          //                       color: Colors
                                          //                           .grey[700],
                                          //                     ),
                                          //                   ],
                                          //                 ],
                                          //               ),
                                          //               Text(
                                          //                 "₹${addon['price'].toStringAsFixed(2)}",
                                          //                 style: TextStyle(
                                          //                   fontSize: isTablet
                                          //                       ? 8.sp
                                          //                       : 12.sp,
                                          //                   fontWeight:
                                          //                       FontWeight.w500,
                                          //                 ),
                                          //               ),
                                          //             ],
                                          //           ),
                                          //         ),
                                          //         if (expanded &&
                                          //             (addon['taxDetails']
                                          //                     as List?) !=
                                          //                 null &&
                                          //             (addon['taxDetails']
                                          //                     as List)
                                          //                 .isNotEmpty)
                                          //           Padding(
                                          //             padding: EdgeInsets.only(
                                          //               left: 12.w,
                                          //               top: 4.h,
                                          //               bottom: 4.h,
                                          //             ),
                                          //             child: Column(
                                          //               children:
                                          //                   (addon['taxDetails']
                                          //                           as List?)
                                          //                       ?.map<Widget>((
                                          //                         tax,
                                          //                       ) {
                                          //                         return Padding(
                                          //                           padding:
                                          //                               EdgeInsets.only(
                                          //                                 bottom:
                                          //                                     2.h,
                                          //                               ),
                                          //                           child: Row(
                                          //                             mainAxisAlignment:
                                          //                                 MainAxisAlignment
                                          //                                     .spaceBetween,
                                          //                             children: [
                                          //                               Text(
                                          //                                 "${tax['taxName']} (${tax['taxPercentage'].toStringAsFixed(0)}%)",
                                          //                                 style: TextStyle(
                                          //                                   fontSize:
                                          //                                       isTablet
                                          //                                       ? 8.sp
                                          //                                       : 11.sp,
                                          //                                   color:
                                          //                                       Colors.grey[600],
                                          //                                 ),
                                          //                               ),
                                          //                               Text(
                                          //                                 "₹${tax['taxAmount'].toStringAsFixed(2)}",
                                          //                                 style: TextStyle(
                                          //                                   fontSize:
                                          //                                       isTablet
                                          //                                       ? 8.sp
                                          //                                       : 11.sp,
                                          //                                   color:
                                          //                                       Colors.grey[600],
                                          //                                 ),
                                          //                               ),
                                          //                             ],
                                          //                           ),
                                          //                         );
                                          //                       })
                                          //                       .toList() ??
                                          //                   [],
                                          //             ),
                                          //           ),
                                          //       ],
                                          //     );
                                          //   }),
                                          // ],
                                          // if (displayedServices.isNotEmpty) ...[
                                          //   SizedBox(height: 6.h),
                                          //   Text(
                                          //     "Services",
                                          //     style: TextStyle(
                                          //       fontSize: isTablet ? 8.sp : 12.sp,
                                          //       fontWeight: FontWeight.w700,
                                          //       color: Colors.black87,
                                          //     ),
                                          //   ),
                                          //   SizedBox(height: 4.h),
                                          //   ...displayedServices.map((service) {
                                          //     final expanded =
                                          //         expandedRoomTypes["service_${service['title']}"] ??
                                          //         false;
                                          //     final hasTaxDetails =
                                          //         (service['taxDetails']
                                          //                 as List?) !=
                                          //             null &&
                                          //         (service['taxDetails'] as List)
                                          //             .isNotEmpty;
                                          //     return Column(
                                          //       children: [
                                          //         GestureDetector(
                                          //           onTap: () => setState(() {
                                          //             expandedRoomTypes["service_${service['title']}"] =
                                          //                 !expanded;
                                          //           }),
                                          //           child: Row(
                                          //             mainAxisAlignment:
                                          //                 MainAxisAlignment
                                          //                     .spaceBetween,
                                          //             crossAxisAlignment:
                                          //                 CrossAxisAlignment
                                          //                     .center,
                                          //             children: [
                                          //               Row(
                                          //                 children: [
                                          //                   Text(
                                          //                     service['title'],
                                          //                     style: TextStyle(
                                          //                       fontSize: isTablet
                                          //                           ? 8.sp
                                          //                           : 12.sp,
                                          //                       color: Colors
                                          //                           .grey[700],
                                          //                       fontWeight:
                                          //                           FontWeight
                                          //                               .w500,
                                          //                     ),
                                          //                   ),
                                          //                   if (hasTaxDetails) ...[
                                          //                     SizedBox(
                                          //                       width: 1.w,
                                          //                     ),
                                          //                     Icon(
                                          //                       expanded
                                          //                           ? Icons
                                          //                                 .keyboard_arrow_up_rounded
                                          //                           : Icons
                                          //                                 .keyboard_arrow_down_rounded,
                                          //                       size: isTablet
                                          //                           ? 8.sp
                                          //                           : 16.sp,
                                          //                       color: Colors
                                          //                           .grey[700],
                                          //                     ),
                                          //                   ],
                                          //                 ],
                                          //               ),
                                          //               Text(
                                          //                 "₹${service['price'].toStringAsFixed(2)}",
                                          //                 style: TextStyle(
                                          //                   fontSize: isTablet
                                          //                       ? 8.sp
                                          //                       : 12.sp,
                                          //                   fontWeight:
                                          //                       FontWeight.w500,
                                          //                 ),
                                          //               ),
                                          //             ],
                                          //           ),
                                          //         ),
                                          //         if (expanded &&
                                          //             (service['taxDetails']
                                          //                     as List?) !=
                                          //                 null &&
                                          //             (service['taxDetails']
                                          //                     as List)
                                          //                 .isNotEmpty)
                                          //           Padding(
                                          //             padding: EdgeInsets.only(
                                          //               left: 12.w,
                                          //               top: 4.h,
                                          //               bottom: 4.h,
                                          //             ),
                                          //             child: Column(
                                          //               children:
                                          //                   (service['taxDetails']
                                          //                           as List?)
                                          //                       ?.map<Widget>((
                                          //                         tax,
                                          //                       ) {
                                          //                         return Padding(
                                          //                           padding:
                                          //                               EdgeInsets.only(
                                          //                                 bottom:
                                          //                                     2.h,
                                          //                               ),
                                          //                           child: Row(
                                          //                             mainAxisAlignment:
                                          //                                 MainAxisAlignment
                                          //                                     .spaceBetween,
                                          //                             children: [
                                          //                               Text(
                                          //                                 "${tax['taxName']} (${tax['taxPercentage'].toStringAsFixed(0)}%)",
                                          //                                 style: TextStyle(
                                          //                                   fontSize:
                                          //                                       isTablet
                                          //                                       ? 8.sp
                                          //                                       : 11.sp,
                                          //                                   color:
                                          //                                       Colors.grey[600],
                                          //                                 ),
                                          //                               ),
                                          //                               Text(
                                          //                                 "₹${tax['taxAmount'].toStringAsFixed(2)}",
                                          //                                 style: TextStyle(
                                          //                                   fontSize:
                                          //                                       isTablet
                                          //                                       ? 8.sp
                                          //                                       : 11.sp,
                                          //                                   color:
                                          //                                       Colors.grey[600],
                                          //                                 ),
                                          //                               ),
                                          //                             ],
                                          //                           ),
                                          //                         );
                                          //                       })
                                          //                       .toList() ??
                                          //                   [],
                                          //             ),
                                          //           ),
                                          //       ],
                                          //     );
                                          //   }),
                                          // ],
                                          // if (displayedPackages.isNotEmpty) ...[
                                          //   SizedBox(height: 6.h),
                                          //   Text(
                                          //     "Packages",
                                          //     style: TextStyle(
                                          //       fontSize: isTablet ? 8.sp : 12.sp,
                                          //       fontWeight: FontWeight.w700,
                                          //       color: Colors.black87,
                                          //     ),
                                          //   ),
                                          //   SizedBox(height: 4.h),
                                          //   ...displayedPackages.map((pkg) {
                                          //     final expanded =
                                          //         expandedRoomTypes["package_${pkg['title']}"] ??
                                          //         false;
                                          //     final hasTaxDetails =
                                          //         (pkg['taxDetails'] as List?) !=
                                          //             null &&
                                          //         (pkg['taxDetails'] as List)
                                          //             .isNotEmpty;
                                          //     return Column(
                                          //       children: [
                                          //         GestureDetector(
                                          //           onTap: () => setState(() {
                                          //             expandedRoomTypes["package_${pkg['title']}"] =
                                          //                 !expanded;
                                          //           }),
                                          //           child: Row(
                                          //             mainAxisAlignment:
                                          //                 MainAxisAlignment
                                          //                     .spaceBetween,
                                          //             crossAxisAlignment:
                                          //                 CrossAxisAlignment
                                          //                     .center,
                                          //             children: [
                                          //               Row(
                                          //                 children: [
                                          //                   Text(
                                          //                     pkg['title'],
                                          //                     style: TextStyle(
                                          //                       fontSize: isTablet
                                          //                           ? 8.sp
                                          //                           : 12.sp,
                                          //                       color: Colors
                                          //                           .grey[700],
                                          //                       fontWeight:
                                          //                           FontWeight
                                          //                               .w500,
                                          //                     ),
                                          //                   ),
                                          //                   if (hasTaxDetails) ...[
                                          //                     SizedBox(
                                          //                       width: 1.w,
                                          //                     ),
                                          //                     Icon(
                                          //                       expanded
                                          //                           ? Icons
                                          //                                 .keyboard_arrow_up_rounded
                                          //                           : Icons
                                          //                                 .keyboard_arrow_down_rounded,
                                          //                       size: isTablet
                                          //                           ? 13.sp
                                          //                           : 16.sp,
                                          //                       color: Colors
                                          //                           .grey[700],
                                          //                     ),
                                          //                   ],
                                          //                 ],
                                          //               ),
                                          //               Text(
                                          //                 "₹${pkg['price'].toStringAsFixed(2)}",
                                          //                 style: TextStyle(
                                          //                   fontSize: isTablet
                                          //                       ? 8.sp
                                          //                       : 12.sp,
                                          //                   fontWeight:
                                          //                       FontWeight.w500,
                                          //                 ),
                                          //               ),
                                          //             ],
                                          //           ),
                                          //         ),
                                          //         if (expanded &&
                                          //             (pkg['taxDetails']
                                          //                     as List?) !=
                                          //                 null &&
                                          //             (pkg['taxDetails'] as List)
                                          //                 .isNotEmpty)
                                          //           Padding(
                                          //             padding: EdgeInsets.only(
                                          //               left: 12.w,
                                          //               top: 4.h,
                                          //               bottom: 4.h,
                                          //             ),
                                          //             child: Column(
                                          //               children:
                                          //                   (pkg['taxDetails'] as List?)?.map<
                                          //                     Widget
                                          //                   >((tax) {
                                          //                     return Padding(
                                          //                       padding:
                                          //                           EdgeInsets.only(
                                          //                             bottom: 2.h,
                                          //                           ),
                                          //                       child: Row(
                                          //                         mainAxisAlignment:
                                          //                             MainAxisAlignment
                                          //                                 .spaceBetween,
                                          //                         children: [
                                          //                           Text(
                                          //                             "${tax['taxName']} (${tax['taxPercentage'].toStringAsFixed(0)}%)",
                                          //                             style: TextStyle(
                                          //                               fontSize:
                                          //                                   isTablet
                                          //                                   ? 8.sp
                                          //                                   : 11.sp,
                                          //                               color: Colors
                                          //                                   .grey[600],
                                          //                             ),
                                          //                           ),
                                          //                           Text(
                                          //                             "₹${tax['taxAmount'].toStringAsFixed(2)}",
                                          //                             style: TextStyle(
                                          //                               fontSize:
                                          //                                   isTablet
                                          //                                   ? 8.sp
                                          //                                   : 11.sp,
                                          //                               color: Colors
                                          //                                   .grey[600],
                                          //                             ),
                                          //                           ),
                                          //                         ],
                                          //                       ),
                                          //                     );
                                          //                   }).toList() ??
                                          //                   [],
                                          //             ),
                                          //           ),
                                          //       ],
                                          //     );
                                          //   }),
                                          // ],
                                          //
                                          // SizedBox(height: 7.h),
                                          // const DashedDivider(
                                          //   color: Color(0xffE1E5E1),
                                          //   dashSpace: 8,
                                          //   dashWidth: 8,
                                          // ),
                                          // SizedBox(height: 5.h),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                "Bill Total",
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 13.sp,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              Text(
                                                "₹${grandTotal.toStringAsFixed(2)}",
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 13.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color: const Color(
                                                    0xFF00A651,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 5.h),

                                          if (totalPayments > 0)
                                            Padding(
                                              padding: EdgeInsets.only(
                                                top: 4.h,
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    "Total Paid at Check-In",
                                                    style: TextStyle(
                                                      fontSize: isTablet
                                                          ? 8.sp
                                                          : 12.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Colors.black87,
                                                    ),
                                                  ),
                                                  Text(
                                                    "₹${totalPayments.toStringAsFixed(2)}",
                                                    style: TextStyle(
                                                      fontSize: isTablet
                                                          ? 8.sp
                                                          : 12.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: const Color(
                                                        0xFF00A651,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          SizedBox(height: 5.h),
                                          // if (_shouldShowPayableAtProperty())
                                          //   Padding(
                                          //     padding: EdgeInsets.only(
                                          //       bottom: 8.h,
                                          //     ),
                                          //     child: buildHypenLabeledField(
                                          //       "Payable to Property",
                                          //       "--Enter Amount --",
                                          //       controller:
                                          //           _payableAtPropertyController,
                                          //       labelColor: const Color(
                                          //         0xff3A3C43,
                                          //       ),
                                          //       keyboardType:
                                          //           TextInputType.number,
                                          //       readOnly:
                                          //           _payableAtPropertyLocked,
                                          //       hintColor: const Color(
                                          //         0xff6F7176,
                                          //       ),
                                          //       labelFontWeight:
                                          //           FontWeight.w600,
                                          //       inputFormatters: [
                                          //         FilteringTextInputFormatter.allow(
                                          //           RegExp(r'^\d*\.?\d{0,2}'),
                                          //         ),
                                          //       ],
                                          //       onChanged: (value) {
                                          //         setState(() {
                                          //           _payableAtProperty =
                                          //               double.tryParse(
                                          //                 value.replaceAll(
                                          //                   ',',
                                          //                   '',
                                          //                 ),
                                          //               ) ??
                                          //               0.0;
                                          //         });
                                          //       },
                                          //     ),
                                          //   ),
                                          // SizedBox(height: 5.h),
                                          const DashedDivider(
                                            color: Color(0xffE1E5E1),
                                            dashSpace: 8,
                                            dashWidth: 8,
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 13.h),
                                    SizedBox(
                                      width: double.infinity,
                                      height: isTablet ? 30.h : 40.h,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFF75985E,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              8.r,
                                            ),
                                          ),
                                        ),
                                        onPressed: _isProcessing
                                            ? null
                                            : () async {
                                                bool hasDiscount = false;
                                                for (var room in roomDetails) {
                                                  if (room["roomType"] !=
                                                      null) {
                                                    final ctrl =
                                                        room["discountController"];
                                                    double additionalDiscount =
                                                        0.0;
                                                    if (ctrl
                                                        is TextEditingController) {
                                                      additionalDiscount =
                                                          double.tryParse(
                                                            ctrl.text
                                                                .replaceAll(
                                                                  ',',
                                                                  '',
                                                                )
                                                                .trim(),
                                                          ) ??
                                                          0.0;
                                                    } else if (room["discount"] !=
                                                        null) {
                                                      additionalDiscount =
                                                          double.tryParse(
                                                            room["discount"]
                                                                .toString(),
                                                          ) ??
                                                          0.0;
                                                    }

                                                    if (additionalDiscount >
                                                        0) {
                                                      hasDiscount = true;
                                                      break;
                                                    }
                                                  }
                                                }
                                                final bool discountShow = true;
                                                if (discountShow) {
                                                  final isTablet =
                                                      ScreenUtil().screenWidth >
                                                      600;
                                                  final nights =
                                                      calculateNights();

                                                  // Calculate unit price and tax rate
                                                  final double unitPrice =
                                                      nights > 0
                                                      ? _currentGrandTotal /
                                                            nights
                                                      : _currentGrandTotal;
                                                  final double taxRate;
                                                  if (unitPrice <= 7500) {
                                                    taxRate = 0.05; // 5%
                                                  } else {
                                                    taxRate = 0.18; // 18%
                                                  }
                                                  final bool hasGST =
                                                      gstController.text
                                                          .trim()
                                                          .isNotEmpty;

                                                  double totalRoomCost = 0.0;
                                                  double totalDiscount = 0.0;
                                                  double totalTax = 0.0;
                                                  double grandTotal = 0.0;
                                                  double totalAddons = 0.0;
                                                  double totalServices = 0.0;
                                                  double totalPackages = 0.0;

                                                  List<Map<String, dynamic>>
                                                  roomBreakdowns = [];

                                                  for (
                                                    int i = 0;
                                                    i < roomDetails.length;
                                                    i++
                                                  ) {
                                                    var room = roomDetails[i];
                                                    if (room["roomType"] ==
                                                        null)
                                                      continue;

                                                    double roomDiscount = 0.0;
                                                    final ctrl =
                                                        room["discountController"];
                                                    if (ctrl
                                                        is TextEditingController) {
                                                      roomDiscount =
                                                          double.tryParse(
                                                            ctrl.text
                                                                .replaceAll(
                                                                  ',',
                                                                  '',
                                                                )
                                                                .trim(),
                                                          ) ??
                                                          0.0;
                                                    }

                                                    double roomBasePrice = 0.0;
                                                    double roomTaxAmount = 0.0;
                                                    double
                                                    roomTotalBeforeDiscount =
                                                        0.0;
                                                    double roomFinalTotal = 0.0;
                                                    Map<String, double>
                                                    taxComponents = {};

                                                    if (_availabilityProvider
                                                            .availabilityData !=
                                                        null) {
                                                      final roomType = _availabilityProvider
                                                          .availabilityData!
                                                          .availableCount
                                                          .firstWhere(
                                                            (e) =>
                                                                e.roomTypeName ==
                                                                room["roomType"],
                                                            orElse: () =>
                                                                AvailableByBranchRoomType(
                                                                  roomTypeId: 0,
                                                                  roomTypeName:
                                                                      '',
                                                                  description:
                                                                      '',
                                                                  adultCount: 0,
                                                                  childCount: 0,
                                                                  basePrice:
                                                                      0.0,
                                                                  discountDetails:
                                                                      [],
                                                                  taxAmount:
                                                                      0.0,
                                                                  branchId: 0,
                                                                  branchName:
                                                                      '',
                                                                  squareFeet:
                                                                      '',
                                                                  status: false,
                                                                  totalAmount:
                                                                      0.0,
                                                                  totalAvailableRooms:
                                                                      0,
                                                                  roomDetails:
                                                                      [],
                                                                  images: [],
                                                                  taxDetails:
                                                                      [],
                                                                  roomTypeAmenity:
                                                                      [],
                                                                  addon: [],
                                                                ),
                                                          );

                                                      if (roomType.roomTypeId !=
                                                          0) {
                                                        final amounts =
                                                            _computeRoomAmounts(
                                                              room: room,
                                                              roomType:
                                                                  roomType,
                                                              nights: nights,
                                                            );

                                                        roomTotalBeforeDiscount =
                                                            (amounts["baseForNights"] ??
                                                                0.0) +
                                                            (amounts["taxAmount"] ??
                                                                0.0);
                                                        roomFinalTotal =
                                                            amounts["total"] ??
                                                            0.0;

                                                        // Calculate tax based on unit price logic
                                                        final double payable =
                                                            roomFinalTotal;
                                                        final double base =
                                                            payable /
                                                            (1 + taxRate);
                                                        final double tax =
                                                            payable - base;

                                                        roomTaxAmount = tax;
                                                        roomBasePrice = base;

                                                        // Calculate tax components based on GST availability
                                                        if (hasGST) {
                                                          taxComponents = {
                                                            'IGST': tax,
                                                            'CGST': 0.0,
                                                            'SGST': 0.0,
                                                          };
                                                        } else {
                                                          if (unitPrice <=
                                                              7500) {
                                                            taxComponents = {
                                                              'IGST': 0.0,
                                                              'CGST': tax / 2,
                                                              'SGST': tax / 2,
                                                            };
                                                          } else {
                                                            taxComponents = {
                                                              'IGST': 0.0,
                                                              'CGST': tax / 2,
                                                              'SGST': tax / 2,
                                                            };
                                                          }
                                                        }
                                                      }
                                                    }

                                                    double roomAddonsTotal =
                                                        0.0;
                                                    double roomServicesTotal =
                                                        0.0;
                                                    double roomPackagesTotal =
                                                        0.0;
                                                    List<Map<String, dynamic>>
                                                    roomAddons = [];
                                                    List<Map<String, dynamic>>
                                                    roomServices = [];
                                                    Map<String, dynamic>?
                                                    roomPackage;

                                                    final selectedItems =
                                                        room["selectedItems"];
                                                    if (selectedItems != null) {
                                                      final addOnsList =
                                                          (selectedItems["addOns"] ??
                                                                  [])
                                                              as List;
                                                      final servicesList =
                                                          (selectedItems["services"] ??
                                                                  [])
                                                              as List;
                                                      final pkg =
                                                          selectedItems["package"];

                                                      for (var a
                                                          in addOnsList) {
                                                        final basePrice =
                                                            (a["price"] ?? 0.0)
                                                                .toDouble();
                                                        double taxAmt = 0.0;
                                                        if ((a["taxDetails"]
                                                                    as List?)
                                                                ?.isNotEmpty ??
                                                            false) {
                                                          for (var t
                                                              in a["taxDetails"]) {
                                                            taxAmt +=
                                                                (basePrice *
                                                                    (t["taxPercentage"] ??
                                                                            0.0)
                                                                        .toDouble()) /
                                                                100;
                                                          }
                                                        } else {
                                                          taxAmt =
                                                              (a["taxAmount"] ??
                                                                      0.0)
                                                                  .toDouble();
                                                        }
                                                        final totalWithTax =
                                                            basePrice + taxAmt;
                                                        roomAddonsTotal +=
                                                            totalWithTax;
                                                        totalAddons +=
                                                            totalWithTax;

                                                        roomAddons.add({
                                                          "title":
                                                              a["title"] ??
                                                              "Add-on",
                                                          "basePrice":
                                                              basePrice,
                                                          "taxAmount": taxAmt,
                                                          "total": totalWithTax,
                                                          "roomIndex": i + 1,
                                                        });
                                                      }

                                                      for (var s
                                                          in servicesList) {
                                                        final basePrice =
                                                            (s["price"] ?? 0.0)
                                                                .toDouble();
                                                        final int count =
                                                            (s["count"] ?? 1)
                                                                as int;
                                                        double taxAmt = 0.0;
                                                        if ((s["taxDetails"]
                                                                    as List?)
                                                                ?.isNotEmpty ??
                                                            false) {
                                                          for (var t
                                                              in s["taxDetails"]) {
                                                            taxAmt +=
                                                                ((basePrice *
                                                                        (t["taxPercentage"] ??
                                                                                0.0)
                                                                            .toDouble()) /
                                                                    100) *
                                                                count;
                                                          }
                                                        } else {
                                                          taxAmt =
                                                              (s["taxAmount"] ??
                                                                      0.0)
                                                                  .toDouble();
                                                        }
                                                        final totalWithTax =
                                                            (basePrice *
                                                                count) +
                                                            taxAmt;
                                                        roomServicesTotal +=
                                                            totalWithTax;
                                                        totalServices +=
                                                            totalWithTax;

                                                        roomServices.add({
                                                          "title":
                                                              s["title"] ??
                                                              "Service",
                                                          "basePrice":
                                                              basePrice,
                                                          "taxAmount": taxAmt,
                                                          "total": totalWithTax,
                                                          "count": count,
                                                          "roomIndex": i + 1,
                                                        });
                                                      }

                                                      if (pkg != null) {
                                                        final basePrice =
                                                            (pkg["price"] ??
                                                                    0.0)
                                                                .toDouble();
                                                        final int personCount =
                                                            (pkg["personCount"] ??
                                                                    1)
                                                                as int;
                                                        double taxAmt = 0.0;
                                                        if ((pkg["taxDetails"]
                                                                    as List?)
                                                                ?.isNotEmpty ??
                                                            false) {
                                                          for (var t
                                                              in pkg["taxDetails"]) {
                                                            taxAmt +=
                                                                ((basePrice *
                                                                        (t["taxPercentage"] ??
                                                                                0.0)
                                                                            .toDouble()) /
                                                                    100) *
                                                                personCount;
                                                          }
                                                        } else {
                                                          taxAmt =
                                                              (pkg["taxAmount"] ??
                                                                      0.0)
                                                                  .toDouble();
                                                        }
                                                        final totalWithTax =
                                                            (basePrice) +
                                                            taxAmt;
                                                        roomPackagesTotal +=
                                                            totalWithTax;
                                                        totalPackages +=
                                                            totalWithTax;

                                                        roomPackage = {
                                                          "title":
                                                              pkg["title"] ??
                                                              "Package",
                                                          "basePrice":
                                                              basePrice,
                                                          "taxAmount": taxAmt,
                                                          "total": totalWithTax,
                                                          "personCount":
                                                              personCount,
                                                          "roomIndex": i + 1,
                                                        };
                                                      }
                                                    }

                                                    totalRoomCost +=
                                                        roomBasePrice;
                                                    totalDiscount +=
                                                        roomDiscount;
                                                    totalTax += roomTaxAmount;

                                                    grandTotal +=
                                                        roomFinalTotal +
                                                        roomAddonsTotal +
                                                        roomServicesTotal +
                                                        roomPackagesTotal;

                                                    roomBreakdowns.add({
                                                      "roomType":
                                                          room["roomType"] ??
                                                          "Unknown Room",
                                                      "roomNumber":
                                                          room["roomNumber"] ??
                                                          "Not assigned",
                                                      "roomIndex": i + 1,
                                                      "basePrice":
                                                          roomBasePrice,
                                                      "taxAmount":
                                                          roomTaxAmount,
                                                      "taxComponents":
                                                          taxComponents,
                                                      "totalBeforeTax":
                                                          roomBasePrice +
                                                          roomTaxAmount,
                                                      "discount": roomDiscount,
                                                      "roomTotal":
                                                          roomFinalTotal,
                                                      "addonsTotal":
                                                          roomAddonsTotal,
                                                      "servicesTotal":
                                                          roomServicesTotal,
                                                      "packagesTotal":
                                                          roomPackagesTotal,
                                                      "roomGrandTotal":
                                                          roomFinalTotal +
                                                          roomAddonsTotal +
                                                          roomServicesTotal +
                                                          roomPackagesTotal,
                                                      "addons": roomAddons,
                                                      "services": roomServices,
                                                      "package": roomPackage,
                                                      "nights": nights,
                                                      "unitPrice": unitPrice,
                                                      "taxRate": taxRate * 100,
                                                      "hasGST": hasGST,
                                                    });
                                                  }
                                                  if (isVip) grandTotal = 0.0;
                                                  double totalPaidAmount =
                                                      _calculateTotalPayments();
                                                  bool?
                                                  proceed = await showDialog<bool>(
                                                    context: context,
                                                    barrierDismissible: false,
                                                    builder: (ctx) {
                                                      final double
                                                      dialogHeight =
                                                          MediaQuery.of(
                                                            context,
                                                          ).size.height *
                                                          0.8;
                                                      final double
                                                      totalPayableAtProperty =
                                                          _calculateTotalPayableAtProperty();

                                                      return Dialog(
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                16.r,
                                                              ),
                                                        ),
                                                        backgroundColor:
                                                            Colors.white,
                                                        child: ClipRRect(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                16.r,
                                                              ),
                                                          child: SizedBox(
                                                            height:
                                                                dialogHeight,
                                                            child: Column(
                                                              children: [
                                                                Container(
                                                                  width: double
                                                                      .infinity,
                                                                  height:
                                                                      isTablet
                                                                      ? 40.h
                                                                      : 50.h,
                                                                  decoration: const BoxDecoration(
                                                                    color: Color(
                                                                      0xFF75985E,
                                                                    ),
                                                                  ),
                                                                  child: Stack(
                                                                    children: [
                                                                      Center(
                                                                        child: Text(
                                                                          'Discount Applied',
                                                                          style: TextStyle(
                                                                            color:
                                                                                Colors.white,
                                                                            fontSize:
                                                                                isTablet
                                                                                ? 8.sp
                                                                                : 13.sp,
                                                                            fontWeight:
                                                                                FontWeight.w600,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      Positioned(
                                                                        right:
                                                                            12.w,
                                                                        top:
                                                                            isTablet
                                                                            ? 11.h
                                                                            : 12.h,
                                                                        child: GestureDetector(
                                                                          onTap: () =>
                                                                              Navigator.of(
                                                                                context,
                                                                              ).pop(
                                                                                false,
                                                                              ),
                                                                          child: Container(
                                                                            padding: EdgeInsets.all(
                                                                              isTablet
                                                                                  ? 3.w
                                                                                  : 4.w,
                                                                            ),
                                                                            decoration: const BoxDecoration(
                                                                              color: Colors.white,
                                                                              shape: BoxShape.circle,
                                                                            ),
                                                                            child: Icon(
                                                                              Icons.close,
                                                                              size: isTablet
                                                                                  ? 8.sp
                                                                                  : 16.sp,
                                                                              color: const Color(
                                                                                0xFF75985E,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),

                                                                Expanded(
                                                                  child: Padding(
                                                                    padding: EdgeInsets.all(
                                                                      isTablet
                                                                          ? 12.w
                                                                          : 16.w,
                                                                    ),
                                                                    child: SingleChildScrollView(
                                                                      physics:
                                                                          const BouncingScrollPhysics(),
                                                                      child: Column(
                                                                        mainAxisSize:
                                                                            MainAxisSize.min,
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.start,
                                                                        children: [
                                                                          if (guestNameController
                                                                              .text
                                                                              .isNotEmpty)
                                                                            _buildSummaryRow(
                                                                              "Guest:",
                                                                              guestNameController.text,
                                                                              isTablet,
                                                                            ),

                                                                          _buildSummaryRow(
                                                                            "Stay Duration:",
                                                                            "${nights} night${nights > 1 ? 's' : ''}",
                                                                            isTablet,
                                                                          ),

                                                                          _buildSummaryRow(
                                                                            "Check-in:",
                                                                            DateFormat(
                                                                              'dd MMM yyyy',
                                                                            ).format(
                                                                              checkInDate!,
                                                                            ),
                                                                            isTablet,
                                                                          ),

                                                                          _buildSummaryRow(
                                                                            "Check-out:",
                                                                            "${DateFormat('dd MMM yyyy').format(checkOutDate!)}",
                                                                            isTablet,
                                                                          ),

                                                                          _buildSummaryRow(
                                                                            "Tax Rate:",
                                                                            "${(taxRate * 100).toStringAsFixed(0)}% ",
                                                                            isTablet,
                                                                          ),
                                                                          if (hasGST) ...[
                                                                            _buildSummaryRow(
                                                                              "Guest GST Number",
                                                                              "${gstController.text.trim()}",
                                                                              isTablet,
                                                                            ),
                                                                          ],

                                                                          Text(
                                                                            "Room Breakdown:",
                                                                            style: TextStyle(
                                                                              fontSize: isTablet
                                                                                  ? 9.sp
                                                                                  : 13.sp,
                                                                              fontWeight: FontWeight.w700,
                                                                            ),
                                                                          ),
                                                                          SizedBox(
                                                                            height:
                                                                                8.h,
                                                                          ),

                                                                          for (var breakdown
                                                                              in roomBreakdowns)
                                                                            Container(
                                                                              margin: EdgeInsets.only(
                                                                                bottom: 16.h,
                                                                              ),
                                                                              padding: EdgeInsets.all(
                                                                                12.w,
                                                                              ),
                                                                              decoration: BoxDecoration(
                                                                                color: const Color(
                                                                                  0xFFF9FAFB,
                                                                                ),
                                                                                borderRadius: BorderRadius.circular(
                                                                                  8.r,
                                                                                ),
                                                                                border: Border.all(
                                                                                  color: const Color(
                                                                                    0xFFE5E7EB,
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                              child: Column(
                                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                                children: [
                                                                                  Row(
                                                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                    children: [
                                                                                      Expanded(
                                                                                        child: Row(
                                                                                          children: [
                                                                                            Flexible(
                                                                                              child: Text(
                                                                                                "${breakdown['roomType']}",
                                                                                                style: TextStyle(
                                                                                                  fontSize: isTablet
                                                                                                      ? 8.sp
                                                                                                      : 12.sp,
                                                                                                  fontWeight: FontWeight.w600,
                                                                                                  overflow: TextOverflow.ellipsis,
                                                                                                ),
                                                                                              ),
                                                                                            ),
                                                                                            Text(
                                                                                              breakdown['roomNumber'] !=
                                                                                                      "Not assigned"
                                                                                                  ? " ( ${breakdown['roomNumber']} )"
                                                                                                  : "(No Room)",
                                                                                              style: TextStyle(
                                                                                                fontSize: isTablet
                                                                                                    ? 8.sp
                                                                                                    : 12.sp,
                                                                                                color: const Color(
                                                                                                  0xFF6B7280,
                                                                                                ),
                                                                                              ),
                                                                                            ),
                                                                                          ],
                                                                                        ),
                                                                                      ),
                                                                                      Text(
                                                                                        (breakdown['basePrice'] +
                                                                                                breakdown['taxAmount'] +
                                                                                                breakdown['discount'])
                                                                                            .toStringAsFixed(
                                                                                              2,
                                                                                            ),
                                                                                        style: TextStyle(
                                                                                          fontSize: isTablet
                                                                                              ? 8.sp
                                                                                              : 13.sp,
                                                                                          fontWeight: FontWeight.w600,
                                                                                        ),
                                                                                      ),
                                                                                    ],
                                                                                  ),
                                                                                  SizedBox(
                                                                                    height: 8.h,
                                                                                  ),

                                                                                  if (breakdown['discount'] >
                                                                                      0)
                                                                                    _buildPriceRow2(
                                                                                      "Applied discount:",
                                                                                      breakdown['discount'],
                                                                                      isTablet,
                                                                                      isDiscount: true,
                                                                                    ),

                                                                                  _buildPriceRow(
                                                                                    "Room charges (${breakdown['nights']} nights):",
                                                                                    breakdown['basePrice'],
                                                                                    isTablet,
                                                                                  ),

                                                                                  if (breakdown['hasGST'])
                                                                                    _buildPriceRow(
                                                                                      "IGST (${breakdown['taxRate'].toStringAsFixed(0)}%):",
                                                                                      breakdown['taxAmount'],
                                                                                      isTablet,
                                                                                    )
                                                                                  else
                                                                                    Column(
                                                                                      children: [
                                                                                        _buildPriceRow(
                                                                                          "CGST (${(breakdown['taxRate'] / 2).toStringAsFixed(1)}%):",
                                                                                          breakdown['taxComponents']['CGST'] ??
                                                                                              0.0,
                                                                                          isTablet,
                                                                                        ),
                                                                                        _buildPriceRow(
                                                                                          "SGST (${(breakdown['taxRate'] / 2).toStringAsFixed(1)}%):",
                                                                                          breakdown['taxComponents']['SGST'] ??
                                                                                              0.0,
                                                                                          isTablet,
                                                                                        ),
                                                                                      ],
                                                                                    ),

                                                                                  if ((breakdown['addons']
                                                                                          as List)
                                                                                      .isNotEmpty) ...[
                                                                                    SizedBox(
                                                                                      height: 8.h,
                                                                                    ),
                                                                                    Text(
                                                                                      "Add-ons:",
                                                                                      style: TextStyle(
                                                                                        fontSize: isTablet
                                                                                            ? 8.sp
                                                                                            : 12.sp,
                                                                                        fontWeight: FontWeight.w600,
                                                                                        color: const Color(
                                                                                          0xFF4B5563,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                    for (var addon in breakdown['addons'])
                                                                                      Padding(
                                                                                        padding: EdgeInsets.only(
                                                                                          left: 12.w,
                                                                                          top: 4.h,
                                                                                        ),
                                                                                        child: _buildPriceRow(
                                                                                          "• ${addon['title']}:",
                                                                                          addon['total'],
                                                                                          isTablet,
                                                                                        ),
                                                                                      ),
                                                                                  ],

                                                                                  if ((breakdown['services']
                                                                                          as List)
                                                                                      .isNotEmpty) ...[
                                                                                    SizedBox(
                                                                                      height: 8.h,
                                                                                    ),
                                                                                    Text(
                                                                                      "Services:",
                                                                                      style: TextStyle(
                                                                                        fontSize: isTablet
                                                                                            ? 8.sp
                                                                                            : 12.sp,
                                                                                        fontWeight: FontWeight.w600,
                                                                                        color: const Color(
                                                                                          0xFF4B5563,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                    for (var service in breakdown['services'])
                                                                                      Padding(
                                                                                        padding: EdgeInsets.only(
                                                                                          left: 12.w,
                                                                                          top: 4.h,
                                                                                        ),
                                                                                        child: _buildPriceRow(
                                                                                          "• ${service['count']} × ${service['title']}:",
                                                                                          service['total'],
                                                                                          isTablet,
                                                                                        ),
                                                                                      ),
                                                                                  ],

                                                                                  if (breakdown['package'] !=
                                                                                      null) ...[
                                                                                    SizedBox(
                                                                                      height: 8.h,
                                                                                    ),
                                                                                    Text(
                                                                                      "Package:",
                                                                                      style: TextStyle(
                                                                                        fontSize: isTablet
                                                                                            ? 8.sp
                                                                                            : 12.sp,
                                                                                        fontWeight: FontWeight.w600,
                                                                                        color: const Color(
                                                                                          0xFF4B5563,
                                                                                        ),
                                                                                      ),
                                                                                    ),
                                                                                    Padding(
                                                                                      padding: EdgeInsets.only(
                                                                                        left: 12.w,
                                                                                        top: 4.h,
                                                                                      ),
                                                                                      child: _buildPriceRow(
                                                                                        "• ${breakdown['package']['title']} (${breakdown['package']['personCount']} Pax):",
                                                                                        breakdown['package']['total'],
                                                                                        isTablet,
                                                                                      ),
                                                                                    ),
                                                                                  ],

                                                                                  const Divider(),
                                                                                  _buildPriceRow(
                                                                                    "Room ${breakdown['roomIndex']} Total:",
                                                                                    (breakdown['basePrice'] +
                                                                                        breakdown['taxAmount'] +
                                                                                        breakdown['discount'] +
                                                                                        breakdown['addonsTotal'] +
                                                                                        breakdown['servicesTotal'] +
                                                                                        breakdown['packagesTotal'] -
                                                                                        breakdown['discount']),
                                                                                    isTablet,
                                                                                    isBold: true,
                                                                                  ),
                                                                                ],
                                                                              ),
                                                                            ),

                                                                          Container(
                                                                            padding: EdgeInsets.all(
                                                                              12.w,
                                                                            ),
                                                                            decoration: BoxDecoration(
                                                                              color: const Color(
                                                                                0xFFF3F4F6,
                                                                              ),
                                                                              borderRadius: BorderRadius.circular(
                                                                                8.r,
                                                                              ),
                                                                              border: Border.all(
                                                                                color: const Color(
                                                                                  0xFFE5E7EB,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                            child: Column(
                                                                              children: [
                                                                                _buildPriceRow(
                                                                                  "Before Discount:",
                                                                                  grandTotal +
                                                                                      totalDiscount,
                                                                                  isTablet,
                                                                                ),
                                                                                if (totalDiscount >
                                                                                    0)
                                                                                  _buildPriceRow2(
                                                                                    "Total discount:",
                                                                                    totalDiscount,
                                                                                    isTablet,
                                                                                    isDiscount: true,
                                                                                  ),
                                                                                _buildPriceRow(
                                                                                  "Grand Total:",
                                                                                  grandTotal,
                                                                                  isTablet,
                                                                                  isBold: true,
                                                                                ),
                                                                                if (totalPaidAmount >
                                                                                    0) ...[
                                                                                  SizedBox(
                                                                                    height: 8.h,
                                                                                  ),
                                                                                  _buildPriceRow(
                                                                                    "Total Paid:",
                                                                                    totalPaidAmount,
                                                                                    isTablet,
                                                                                    isBold: false,
                                                                                  ),
                                                                                  // if (_shouldShowPayableAtProperty() && _calculateTotalPayableAtProperty() > 0)
                                                                                  //   if (totalPayableAtProperty > 0)
                                                                                  //     _buildPriceRow(
                                                                                  //       "Payable to Property:",
                                                                                  //       totalPayableAtProperty,
                                                                                  //       isTablet,
                                                                                  //       isBold: false,
                                                                                  //     ),
                                                                                  const Divider(
                                                                                    color: Colors.grey,
                                                                                  ),
                                                                                  _buildPriceRow(
                                                                                    isVip
                                                                                        ? "VIP Guest (Free)"
                                                                                        : "Net Due:",
                                                                                    isVip
                                                                                        ? 0.0
                                                                                        : (grandTotal -
                                                                                              totalPaidAmount),
                                                                                    isTablet,
                                                                                    isBold: true,
                                                                                  ),
                                                                                ] else if (!isVip) ...[
                                                                                  _buildPriceRow(
                                                                                    "Net Due:",
                                                                                    grandTotal,
                                                                                    isTablet,
                                                                                    isBold: true,
                                                                                  ),
                                                                                ] else ...[
                                                                                  _buildPriceRow(
                                                                                    "VIP Guest (Free)",
                                                                                    0.0,
                                                                                    isTablet,
                                                                                    isBold: true,
                                                                                  ),
                                                                                ],
                                                                              ],
                                                                            ),
                                                                          ),
                                                                          SizedBox(
                                                                            height:
                                                                                20.h,
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),

                                                                Container(
                                                                  padding: EdgeInsets.all(
                                                                    isTablet
                                                                        ? 12.w
                                                                        : 16.w,
                                                                  ),
                                                                  decoration: BoxDecoration(
                                                                    color: Colors
                                                                        .white,
                                                                    border: Border(
                                                                      top: BorderSide(
                                                                        color: const Color(
                                                                          0xFFE5E7EB,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  child: Row(
                                                                    children: [
                                                                      Expanded(
                                                                        child: TextButton(
                                                                          onPressed: () =>
                                                                              Navigator.of(
                                                                                context,
                                                                              ).pop(
                                                                                false,
                                                                              ),
                                                                          style: TextButton.styleFrom(
                                                                            backgroundColor: const Color(
                                                                              0xFFF5F5F5,
                                                                            ),
                                                                            shape: RoundedRectangleBorder(
                                                                              borderRadius: BorderRadius.circular(
                                                                                8.r,
                                                                              ),
                                                                            ),
                                                                            padding: EdgeInsets.symmetric(
                                                                              vertical: isTablet
                                                                                  ? 8.h
                                                                                  : 8.h,
                                                                            ),
                                                                          ),
                                                                          child: Text(
                                                                            'Cancel',
                                                                            style: TextStyle(
                                                                              fontSize: isTablet
                                                                                  ? 8.sp
                                                                                  : 13.sp,
                                                                              color: const Color(
                                                                                0xFF3A3C43,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      SizedBox(
                                                                        width:
                                                                            12.w,
                                                                      ),
                                                                      Expanded(
                                                                        child: ElevatedButton(
                                                                          onPressed: () =>
                                                                              Navigator.of(
                                                                                context,
                                                                              ).pop(
                                                                                true,
                                                                              ),
                                                                          style: ElevatedButton.styleFrom(
                                                                            backgroundColor: const Color(
                                                                              0xFF75985E,
                                                                            ),
                                                                            shape: RoundedRectangleBorder(
                                                                              borderRadius: BorderRadius.circular(
                                                                                8.r,
                                                                              ),
                                                                            ),
                                                                            padding: EdgeInsets.symmetric(
                                                                              vertical: isTablet
                                                                                  ? 8.h
                                                                                  : 8.h,
                                                                            ),
                                                                            elevation:
                                                                                0,
                                                                          ),
                                                                          child: Text(
                                                                            'Proceed',
                                                                            style: TextStyle(
                                                                              fontSize: isTablet
                                                                                  ? 8.sp
                                                                                  : 13.sp,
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
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                  );

                                                  if (proceed != true) return;
                                                }
                                                setState(
                                                  () => _isProcessing = true,
                                                );
                                                if (amountFocusNode.hasFocus) {
                                                  amountFocusNode.unfocus();
                                                  await Future.delayed(
                                                    const Duration(
                                                      milliseconds: 100,
                                                    ),
                                                  );
                                                }
                                                if (checkInDate == null ||
                                                    checkOutDate == null) {
                                                  ToastService.showError(
                                                    context,
                                                    'Please select Check-In and Check-Out dates',
                                                  );
                                                  setState(
                                                    () => _isProcessing = false,
                                                  );
                                                  return;
                                                }
                                                if (guestNameController
                                                    .text
                                                    .isEmpty) {
                                                  ToastService.showError(
                                                    context,
                                                    'Guest name is mandatory',
                                                  );
                                                  setState(
                                                    () => _isProcessing = false,
                                                  );
                                                  return;
                                                }
                                                final totalGuests = roomDetails
                                                    .fold<int>(
                                                      0,
                                                      (sum, room) =>
                                                          sum +
                                                          ((room["adultCount"] ??
                                                                  0)
                                                              as int) +
                                                          ((room["childrenCount"] ??
                                                                  0)
                                                              as int),
                                                    );
                                                if (totalGuests == 0) {
                                                  ToastService.showError(
                                                    context,
                                                    'Please select at least one adult or child.',
                                                  );

                                                  setState(
                                                    () => _isProcessing = false,
                                                  );
                                                  return;
                                                }
                                                if (guestMobileController
                                                    .text
                                                    .isEmpty) {
                                                  ToastService.showError(
                                                    context,
                                                    'Mobile number is mandatory',
                                                  );
                                                  setState(
                                                    () => _isProcessing = false,
                                                  );
                                                  return;
                                                }
                                                final totalRooms =
                                                    int.tryParse(
                                                      noOfRoomsController.text,
                                                    ) ??
                                                    0;
                                                final totalAdults = roomDetails
                                                    .fold<int>(
                                                      0,
                                                      (sum, room) =>
                                                          sum +
                                                          ((room["adultCount"] ??
                                                                  0)
                                                              as int),
                                                    );
                                                final totalChildren =
                                                    roomDetails.fold<int>(
                                                      0,
                                                      (sum, room) =>
                                                          sum +
                                                          ((room["childrenCount"] ??
                                                                  0)
                                                              as int),
                                                    );

                                                final subTotal =
                                                    roomsBaseTotal +
                                                    addonsBaseTotal +
                                                    servicesBaseTotal +
                                                    packagesBaseTotal;
                                                final taxTotal =
                                                    roomTaxTotal +
                                                    displayedAddOns
                                                        .fold<double>(
                                                          0.0,
                                                          (sum, a) =>
                                                              sum +
                                                              (a["taxAmount"] ??
                                                                  0.0),
                                                        ) +
                                                    displayedServices
                                                        .fold<double>(
                                                          0.0,
                                                          (sum, s) =>
                                                              sum +
                                                              (s["taxAmount"] ??
                                                                  0.0),
                                                        ) +
                                                    displayedPackages
                                                        .fold<double>(
                                                          0.0,
                                                          (sum, p) =>
                                                              sum +
                                                              (p["taxAmount"] ??
                                                                  0.0),
                                                        );
                                                final grandTotalApi = isVip
                                                    ? 0.0
                                                    : (subTotal + taxTotal);
                                                final bookingProvider =
                                                    Provider.of<
                                                      CreateBookingProvider
                                                    >(context, listen: false);
                                                final availabilityProvider =
                                                    Provider.of<
                                                      CheckAvailablityBybranchProvider
                                                    >(context, listen: false);
                                                final bool isReservation =
                                                    selectedTab ==
                                                    "Reservation";
                                                final List<RoomDetail>
                                                roomList = [];
                                                for (var room in roomDetails) {
                                                  final roomType = availabilityProvider
                                                      .availabilityData
                                                      ?.availableCount
                                                      .firstWhere(
                                                        (e) =>
                                                            e.roomTypeName ==
                                                            room["roomType"],
                                                        orElse: () =>
                                                            AvailableByBranchRoomType(
                                                              roomTypeId: 0,
                                                              roomTypeName: '',
                                                              description: '',
                                                              adultCount: 0,
                                                              childCount: 0,
                                                              basePrice: 0.0,
                                                              discountDetails:
                                                                  [],
                                                              taxAmount: 0.0,
                                                              branchId: 0,
                                                              branchName: '',
                                                              squareFeet: '',
                                                              status: false,
                                                              totalAmount: 0.0,
                                                              totalAvailableRooms:
                                                                  0,
                                                              roomDetails: [],
                                                              images: [],
                                                              taxDetails: [],
                                                              roomTypeAmenity:
                                                                  [],
                                                              addon: [],
                                                            ),
                                                      );
                                                  if (roomType!.roomTypeId == 0)
                                                    continue;
                                                  AvailableByBranchRoomDetail?
                                                  roomDetail;

                                                  if (room["roomNumber"] !=
                                                      null) {
                                                    roomDetail = roomType
                                                        .roomDetails
                                                        .firstWhere(
                                                          (d) =>
                                                              d.roomNo ==
                                                              room["roomNumber"],
                                                          orElse: () =>
                                                              AvailableByBranchRoomDetail(
                                                                roomId: 0,
                                                                roomNo: '',
                                                                roomStatusId: 0,
                                                                roomStatus: '',
                                                              ),
                                                        );
                                                  } else {
                                                    roomDetail = null;
                                                  }

                                                  final amounts =
                                                      _computeRoomAmounts(
                                                        room: room,
                                                        roomType: roomType,
                                                        nights: nights,
                                                      );
                                                  final basePriceForApi =
                                                      amounts["unitAfterAdditional"] ??
                                                      0.0;
                                                  final totalTaxForApi =
                                                      amounts["taxAmount"] ??
                                                      0.0;
                                                  final totalRoomPriceForApi =
                                                      amounts["total"] ?? 0.0;

                                                  AddOnDetails? addOnDetails;
                                                  final selectedItems =
                                                      room["selectedItems"];
                                                  if (selectedItems != null &&
                                                      selectedItems["addOns"] !=
                                                          null) {
                                                    final List addOns =
                                                        selectedItems["addOns"] ??
                                                        [];
                                                    if (addOns.isNotEmpty) {
                                                      final firstAddOn =
                                                          addOns.first;
                                                      final addOnTitle =
                                                          firstAddOn["title"];
                                                      final matchedAddOn = roomType
                                                          .addon
                                                          .firstWhere(
                                                            (a) =>
                                                                a.addOnName ==
                                                                addOnTitle,
                                                            orElse: () =>
                                                                AvailableByBranchAddOnModel(
                                                                  addOnId: 0,
                                                                  addOnName: '',
                                                                  description:
                                                                      '',
                                                                  price: 0.0,
                                                                  addOnTaxAmount:
                                                                      0.0,
                                                                  totalPrice:
                                                                      0.0,
                                                                  roomPricewithExcludedTax:
                                                                      0.0,
                                                                  totalPriceWithRoom:
                                                                      0.0,
                                                                  tax: [],
                                                                ),
                                                          );
                                                      if (matchedAddOn
                                                              .addOnId !=
                                                          0) {
                                                        final addOnTaxTotal =
                                                            matchedAddOn.tax
                                                                .fold<double>(
                                                                  0.0,
                                                                  (sum, t) =>
                                                                      sum +
                                                                      t.taxAmount,
                                                                );
                                                        final addOnTotalWithTax =
                                                            matchedAddOn.price +
                                                            addOnTaxTotal;
                                                        addOnDetails = AddOnDetails(
                                                          addOnId: matchedAddOn
                                                              .addOnId,
                                                          basePrice:
                                                              matchedAddOn
                                                                  .price,
                                                          totalPrice:
                                                              addOnTotalWithTax,
                                                          addOnTaxDetails: matchedAddOn
                                                              .tax
                                                              .map(
                                                                (
                                                                  t,
                                                                ) => AddOnTaxDetail(
                                                                  taxId:
                                                                      t.taxId,
                                                                  taxName:
                                                                      t.taxName,
                                                                  taxPercentage:
                                                                      t.taxPercentage,
                                                                  taxAmount: t
                                                                      .taxAmount,
                                                                ),
                                                              )
                                                              .toList(),
                                                        );
                                                      }
                                                    }
                                                  }

                                                  List<ServiceDetail>
                                                  serviceDetails = [];
                                                  if (selectedItems != null &&
                                                      selectedItems["services"] !=
                                                          null) {
                                                    final List services =
                                                        selectedItems["services"] ??
                                                        [];
                                                    if (services.isNotEmpty) {
                                                      final serviceProvider =
                                                          Provider.of<
                                                            GetAllServiceProvider
                                                          >(
                                                            context,
                                                            listen: false,
                                                          );
                                                      final List<ServiceModel>
                                                      allServices =
                                                          serviceProvider
                                                              .serviceList;
                                                      for (var s in services) {
                                                        final serviceTitle =
                                                            s["title"];
                                                        final count =
                                                            (s["count"] ?? 1)
                                                                as int;
                                                        final matchedService =
                                                            allServices.firstWhere(
                                                              (srv) =>
                                                                  srv.serviceName ==
                                                                  serviceTitle,
                                                              orElse: () => ServiceModel(
                                                                serviceId: 0,
                                                                serviceName: '',
                                                                serviceCategoryId:
                                                                    0,
                                                                serviceCategoryName:
                                                                    '',
                                                                isFreeService:
                                                                    false,
                                                                description: '',
                                                                tax: [],
                                                                serviceCost:
                                                                    0.0,
                                                                totalPrice: 0.0,
                                                                status: false,
                                                              ),
                                                            );
                                                        if (matchedService
                                                                .serviceId !=
                                                            0) {
                                                          final double
                                                          unitPrice =
                                                              matchedService
                                                                  .serviceCost;
                                                          final List<
                                                            ServiceTaxDetail
                                                          >
                                                          taxDetails = matchedService.tax.map((
                                                            t,
                                                          ) {
                                                            final taxAmount =
                                                                (unitPrice *
                                                                    (t.taxPercentage /
                                                                        100)) *
                                                                count;
                                                            return ServiceTaxDetail(
                                                              taxId: t.taxId,
                                                              taxName:
                                                                  t.taxName,
                                                              taxPercentage: t
                                                                  .taxPercentage,
                                                              taxAmount:
                                                                  taxAmount,
                                                            );
                                                          }).toList();
                                                          final double
                                                          totalTax = taxDetails
                                                              .fold(
                                                                0.0,
                                                                (sum, t) =>
                                                                    sum +
                                                                    t.taxAmount,
                                                              );
                                                          final double
                                                          totalPrice =
                                                              (unitPrice *
                                                                  count) +
                                                              totalTax;
                                                          serviceDetails.add(
                                                            ServiceDetail(
                                                              bookingServiceMapId:
                                                                  null,
                                                              serviceId:
                                                                  matchedService
                                                                      .serviceId,
                                                              quantity: count,
                                                              basePrice:
                                                                  unitPrice,
                                                              totalPrice:
                                                                  totalPrice,
                                                              serviceTaxDetails:
                                                                  taxDetails,
                                                            ),
                                                          );
                                                        }
                                                      }
                                                    }
                                                  }

                                                  PackageDetail? packageDetail;
                                                  if (selectedItems != null &&
                                                      selectedItems["package"] !=
                                                          null) {
                                                    final pkgData =
                                                        selectedItems["package"];
                                                    final int
                                                    selectedPackageId =
                                                        pkgData["packageId"] ??
                                                        0;
                                                    final packageProvider =
                                                        Provider.of<
                                                          TouristPackageProvider
                                                        >(
                                                          context,
                                                          listen: false,
                                                        );
                                                    final matchedPackage = packageProvider
                                                        .touristPackageList
                                                        .firstWhere(
                                                          (p) =>
                                                              p.packageId ==
                                                              selectedPackageId,
                                                          orElse: () => PackageModel(
                                                            packageId: 0,
                                                            packageName: '',
                                                            branchId: 0,
                                                            branchName: '',
                                                            packageCategoryId:
                                                                0,
                                                            packageCategoryName:
                                                                '',
                                                            numberOfDays: 0,
                                                            maximumNoOfPerson:
                                                                0,
                                                            quickItinerary: '',
                                                            packagePricePerPerson:
                                                                0.0,
                                                            status: false,
                                                            inclusions: [],
                                                            exclusions: [],
                                                            images: [],
                                                            taxes: [],
                                                            discounts: [],
                                                            taxAmount: 0.0,
                                                            totalAmountWithTax:
                                                                0.0,
                                                            itinerary: [],
                                                          ),
                                                        );
                                                    final int totalPersons =
                                                        ((room["adultCount"] ??
                                                                        0)
                                                                    as int) +
                                                                ((room["childrenCount"] ??
                                                                        0)
                                                                    as int) >
                                                            0
                                                        ? (((room["adultCount"] ??
                                                                      0)
                                                                  as int) +
                                                              ((room["childrenCount"] ??
                                                                      0)
                                                                  as int))
                                                        : (pkgData["personCount"] ??
                                                              1);
                                                    if (matchedPackage
                                                            .packageId !=
                                                        0) {
                                                      final List<
                                                        PackageTaxDetail
                                                      >
                                                      taxDetails = matchedPackage.taxes.map((
                                                        t,
                                                      ) {
                                                        final taxAmount =
                                                            (matchedPackage
                                                                    .packagePricePerPerson *
                                                                (t.taxPercentage /
                                                                    100)) *
                                                            totalPersons;
                                                        return PackageTaxDetail(
                                                          taxId: t.taxId,
                                                          taxName: t.taxName,
                                                          taxPercentage:
                                                              t.taxPercentage,
                                                          taxAmount: taxAmount,
                                                        );
                                                      }).toList();
                                                      final double basePrice =
                                                          matchedPackage
                                                              .packagePricePerPerson *
                                                          totalPersons;
                                                      final double
                                                      totalTax = taxDetails
                                                          .fold<double>(
                                                            0.0,
                                                            (sum, tax) =>
                                                                sum +
                                                                tax.taxAmount,
                                                          );
                                                      final double
                                                      totalWithTax =
                                                          basePrice + totalTax;
                                                      packageDetail = PackageDetail(
                                                        packageId:
                                                            matchedPackage
                                                                .packageId,
                                                        totalNoOfPerson:
                                                            totalPersons,
                                                        discountPercentage:
                                                            matchedPackage
                                                                .discounts
                                                                .isNotEmpty
                                                            ? matchedPackage
                                                                  .discounts
                                                                  .first
                                                                  .discountPercentage
                                                            : 0.0,
                                                        discountPrice:
                                                            matchedPackage
                                                                .discounts
                                                                .isNotEmpty
                                                            ? matchedPackage
                                                                  .discounts
                                                                  .first
                                                                  .discountAmount
                                                            : 0.0,
                                                        basePrice: matchedPackage
                                                            .packagePricePerPerson,
                                                        totalPrice:
                                                            totalWithTax,
                                                        packageTaxDetails:
                                                            taxDetails,
                                                      );
                                                    }
                                                  }

                                                  final roomTaxDetails = roomType
                                                      .taxDetails
                                                      .map(
                                                        (t) => RoomTaxDetail(
                                                          taxId: t.taxId,
                                                          taxName: t.taxName,
                                                          taxPercentage:
                                                              t.taxPercentage,
                                                          taxAmount:
                                                              ((amounts["baseForNights"] ??
                                                                  0.0) *
                                                              (t.taxPercentage /
                                                                  100)),
                                                        ),
                                                      )
                                                      .toList();
                                                  final double
                                                  roomTotalFromAmounts =
                                                      (amounts["total"] ?? 0.0);
                                                  final double
                                                  addOnTotalForRoom =
                                                      addOnDetails
                                                          ?.totalPrice ??
                                                      0.0;
                                                  final double
                                                  servicesTotalForRoom =
                                                      serviceDetails
                                                          .fold<double>(
                                                            0.0,
                                                            (sum, s) =>
                                                                sum +
                                                                (s.totalPrice),
                                                          );
                                                  final double
                                                  packageTotalForRoom =
                                                      packageDetail
                                                          ?.totalPrice ??
                                                      0.0;
                                                  final double
                                                  perRoomGrandTotal = isVip
                                                      ? 0.0
                                                      : roomTotalFromAmounts +
                                                            addOnTotalForRoom +
                                                            servicesTotalForRoom +
                                                            packageTotalForRoom;

                                                  roomList.add(
                                                    RoomDetail(
                                                      roomTypeId:
                                                          roomType.roomTypeId,
                                                      adultCount:
                                                          room["adultCount"],
                                                      childCount:
                                                          room["childrenCount"],
                                                      checkInDate: checkInDate!
                                                          .toIso8601String(),
                                                      checkOutDate: checkOutDate!
                                                          .toIso8601String(),
                                                      basePrice:
                                                          basePriceForApi,
                                                      roomId:
                                                          roomDetail?.roomId,
                                                      roomsNo:
                                                          roomDetail?.roomNo,
                                                      discountPercentage:
                                                          roomType
                                                              .discountDetails
                                                              .isNotEmpty
                                                          ? roomType
                                                                .discountDetails
                                                                .first
                                                                .discountPercentage
                                                          : 0.0,
                                                      discountAmount:
                                                          roomType
                                                              .discountDetails
                                                              .isNotEmpty
                                                          ? roomType
                                                                .discountDetails
                                                                .first
                                                                .discountAmount
                                                          : 0.0,
                                                      totalPrice:
                                                          totalRoomPriceForApi,
                                                      paidwithProperty:
                                                          _payableAtProperty,
                                                      roomTaxDetails:
                                                          roomTaxDetails,
                                                      addOnDetails:
                                                          addOnDetails,
                                                      packageDetail:
                                                          packageDetail,
                                                      serviceDetails:
                                                          serviceDetails,
                                                      checkedIn: !isReservation,
                                                      isAdditionalDiscountPercentage:
                                                          false,
                                                      additionalDiscountValue:
                                                          double.tryParse(
                                                            (room["discountController"]
                                                                        as TextEditingController?)
                                                                    ?.text ??
                                                                '0',
                                                          ) ??
                                                          0.0,
                                                      grandTotal:
                                                          perRoomGrandTotal,
                                                    ),
                                                  );
                                                }

                                                List<GuestDocument>
                                                guestDocuments = [];
                                                for (PlatformFile file
                                                    in _selectedFiles) {
                                                  try {
                                                    final fileBytes =
                                                        file.bytes;
                                                    if (fileBytes != null) {
                                                      final documentBase64 =
                                                          "${getMimePrefix(file)}${base64Encode(fileBytes)}";
                                                      final fileSize =
                                                          file.size;
                                                      guestDocuments.add(
                                                        GuestDocument(
                                                          guestDocumentId: null,
                                                          size: fileSize
                                                              .toDouble(),
                                                          documentType:
                                                              selectedIdProof ??
                                                              "",
                                                          idNumber:
                                                              idNumberController
                                                                  .text
                                                                  .toString(),
                                                          document:
                                                              documentBase64,
                                                        ),
                                                      );
                                                    }
                                                  } catch (e) {
                                                    debugPrint(
                                                      'Error processing file ${file.name}: $e',
                                                    );
                                                  }
                                                }
                                                if (guestDocuments.isEmpty) {
                                                  guestDocuments.add(
                                                    GuestDocument(
                                                      guestDocumentId: null,
                                                      size: null,
                                                      documentType:
                                                          selectedIdProof ?? "",
                                                      idNumber:
                                                          idNumberController
                                                              .text
                                                              .trim(),
                                                      document: "",
                                                    ),
                                                  );
                                                }
                                                if (selectedDate != null &&
                                                    dateController.text
                                                        .trim()
                                                        .isEmpty) {
                                                  dateController.text =
                                                      "${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}";
                                                }
                                                String? guestSignatureBase64;
                                                if (_customerSignatureBytes !=
                                                    null) {
                                                  guestSignatureBase64 =
                                                      "data:image/png;base64,${base64Encode(_customerSignatureBytes!)}";
                                                }

                                                final customerList = [
                                                  CustomerDetail(
                                                    customerId: null,
                                                    bookRoomMapId: null,
                                                    name: guestNameController
                                                        .text,
                                                    gender: "",
                                                    email: guestEmailController
                                                        .text,
                                                    mobileNo:
                                                        int.tryParse(
                                                          guestMobileController
                                                              .text,
                                                        ) ??
                                                        0,
                                                    specialRequest: "",
                                                    country: "",
                                                    state: "",
                                                    city: "",
                                                    address:
                                                        notesController.text,
                                                    guestSignature:
                                                        guestSignatureBase64,
                                                    dateOfBirth:
                                                        dateController.text
                                                            .trim()
                                                            .isEmpty
                                                        ? null
                                                        : dateController.text
                                                              .trim(),
                                                    primaryGuest: false,
                                                    guestDocuments:
                                                        guestDocuments,
                                                  ),
                                                ];

                                                for (
                                                  int i = 0;
                                                  i < paymentEntries.length;
                                                  i++
                                                ) {
                                                  final entry =
                                                      paymentEntries[i];
                                                  final amountText =
                                                      entry["amountController"]
                                                          .text
                                                          .trim();
                                                  final amount =
                                                      double.tryParse(
                                                        amountText,
                                                      ) ??
                                                      0.0;
                                                  final method =
                                                      entry["paymentMethod"];
                                                  if (amount > 0 &&
                                                      _requiresBankAccount(
                                                        method,
                                                      )) {
                                                    if (entry["selectedAccountId"] ==
                                                        null) {
                                                      ToastService.showError(
                                                        context,
                                                        "Please select bank account for Payment ${i + 1}.",
                                                      );
                                                      setState(
                                                        () => _isProcessing =
                                                            false,
                                                      );
                                                      return;
                                                    }
                                                  }

                                                  final refNo =
                                                      entry["refController"]
                                                          .text
                                                          .trim();
                                                  final methodStr =
                                                      (method ?? '').toString();
                                                  final bool isOnline =
                                                      methodStr == 'UPI' ||
                                                      methodStr == 'Card';
                                                  final bool isLocked =
                                                      entry["isLocked"] == true;

                                                  if (method != null &&
                                                      methodStr.isNotEmpty) {
                                                    if (amount <= 0) {
                                                      ScaffoldMessenger.of(
                                                        context,
                                                      ).showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                            "Please enter a valid amount for Payment ${i + 1}.",
                                                          ),
                                                          backgroundColor:
                                                              Colors.red,
                                                        ),
                                                      );
                                                      setState(
                                                        () => _isProcessing =
                                                            false,
                                                      );
                                                      return;
                                                    }
                                                  }

                                                  if (amount > 0 &&
                                                      methodStr.isEmpty) {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          "Please select a payment method for Payment ${i + 1}.",
                                                        ),
                                                        backgroundColor:
                                                            Colors.red,
                                                      ),
                                                    );
                                                    setState(
                                                      () =>
                                                          _isProcessing = false,
                                                    );
                                                    return;
                                                  }
                                                  // if (_shouldShowPayableAtProperty()) {
                                                  //   final val =
                                                  //       double.tryParse(
                                                  //         _payableAtPropertyController
                                                  //             .text
                                                  //             .replaceAll(
                                                  //           ',',
                                                  //           '',
                                                  //         )
                                                  //             .trim(),
                                                  //       ) ??
                                                  //           0.0;
                                                  //
                                                  //   // if (val <= 0) {
                                                  //   //   ToastService.showError(
                                                  //   //     context,
                                                  //   //     "Please enter Payable to Property amount",
                                                  //   //   );
                                                  //   //   setState(
                                                  //   //     () => _isProcessing =
                                                  //   //         false,
                                                  //   //   );
                                                  //   //   return;
                                                  //   // }
                                                  //   _payableAtProperty = val;
                                                  // }
                                                  final totalPayments =
                                                      paymentEntries.fold<
                                                        double
                                                      >(
                                                        0.0,
                                                        (sum, e) =>
                                                            sum +
                                                            (double.tryParse(
                                                                  e["amountController"]
                                                                      .text,
                                                                ) ??
                                                                0.0),
                                                      );
                                                  if (totalPayments >
                                                      _currentGrandTotal) {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          "Total payments cannot exceed ₹${_currentGrandTotal.toStringAsFixed(2)}",
                                                        ),
                                                        backgroundColor:
                                                            Colors.red,
                                                      ),
                                                    );
                                                    setState(
                                                      () =>
                                                          _isProcessing = false,
                                                    );
                                                    return;
                                                  }
                                                }

                                                final paymentList = paymentEntries.map((
                                                  entry,
                                                ) {
                                                  final amount =
                                                      double.tryParse(
                                                        entry["amountController"]
                                                            .text,
                                                      ) ??
                                                      0.0;
                                                  final method =
                                                      entry["paymentMethod"] ??
                                                      "";
                                                  final ref =
                                                      entry["refController"]
                                                          .text ??
                                                      "";
                                                  final bankAccount =
                                                      entry["selectedBankAccount"]
                                                          as AccountModel?;
                                                  final accountId =
                                                      bankAccount?.accountId;
                                                  double payableAtProperty =
                                                      0.0;
                                                  final payableController =
                                                      entry["payableAtPropertyController"];
                                                  if (payableController
                                                      is TextEditingController) {
                                                    payableAtProperty =
                                                        double.tryParse(
                                                          payableController.text
                                                              .replaceAll(
                                                                ',',
                                                                '',
                                                              )
                                                              .trim(),
                                                        ) ??
                                                        0.0;
                                                  }
                                                  String? otaPaymentStatus;
                                                  if (method == "OTA") {
                                                    final otaType =
                                                        entry["otaPaymentType"];
                                                    if (otaType ==
                                                        "Prepaid with OTA") {
                                                      otaPaymentStatus =
                                                          "Prepaid with OTA";
                                                    } else if (otaType ==
                                                            "Cash" ||
                                                        otaType == "Card" ||
                                                        otaType == "POS" ||
                                                        otaType == "UPI") {
                                                      otaPaymentStatus =
                                                          otaType;
                                                    } else {
                                                      otaPaymentStatus = null;
                                                    }
                                                  } else {
                                                    otaPaymentStatus = null;
                                                  }

                                                  return PaymentDetail(
                                                    amount: amount,
                                                    paymentType: method,
                                                    otaPaymentStatus:
                                                        otaPaymentStatus,
                                                    paymentReference: ref,
                                                    accountId: accountId,
                                                  );
                                                }).toList();

                                                final totalPaidAmount =
                                                    paymentEntries.fold<double>(
                                                      0.0,
                                                      (sum, entry) =>
                                                          sum +
                                                          (double.tryParse(
                                                                entry["amountController"]
                                                                    .text,
                                                              ) ??
                                                              0.0),
                                                    );

                                                String paymentStatus;
                                                if (isVip) {
                                                  paymentStatus = "Paid";
                                                } else if (totalPaidAmount <=
                                                    0) {
                                                  paymentStatus = "pending";
                                                } else if (totalPaidAmount >=
                                                    grandTotalApi) {
                                                  paymentStatus = "Paid";
                                                } else {
                                                  paymentStatus = "partial";
                                                }

                                                final selectedBranchProvider =
                                                    Provider.of<
                                                      SelectedBranchProvider
                                                    >(context, listen: false);
                                                final branchId = int.tryParse(
                                                  selectedBranchProvider
                                                          .selectedBranchId ??
                                                      '',
                                                );
                                                if (branchId == null) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        "Please select a branch before creating an employee type.",
                                                      ),
                                                      backgroundColor:
                                                          Colors.red,
                                                    ),
                                                  );
                                                  setState(
                                                    () => _isProcessing = false,
                                                  );
                                                  return;
                                                }

                                                final travelAgentProvider =
                                                    Provider.of<
                                                      TravelAgentProvider
                                                    >(context, listen: false);
                                                int? selectedAgentId;
                                                if (selectedAgent != null &&
                                                    selectedAgent!.isNotEmpty) {
                                                  final matchedAgents =
                                                      travelAgentProvider
                                                          .activeAgents
                                                          .where(
                                                            (a) =>
                                                                a.agentName ==
                                                                selectedAgent,
                                                          )
                                                          .toList();
                                                  if (matchedAgents
                                                      .isNotEmpty) {
                                                    selectedAgentId =
                                                        matchedAgents.first.id;
                                                  }
                                                }

                                                final booking = BookingModel(
                                                  branchId: branchId,
                                                  totalAdultCount: totalAdults,
                                                  totalChildCount:
                                                      totalChildren,
                                                  totalNoOfRooms: totalRooms,
                                                  noOfDays: calculateNights(),
                                                  isCheckedIn: !isReservation,
                                                  source: "Walk-In",
                                                  checkInDate: checkInDate!
                                                      .toIso8601String(),
                                                  checkOutDate: checkOutDate!
                                                      .toIso8601String(),
                                                  roomDetails: roomList,
                                                  customerDetails: customerList,
                                                  subTotal: subTotal,
                                                  grandTotal: grandTotalApi,
                                                  specialRequest: "",
                                                  totalPaid: totalPaidAmount,
                                                  bookedBy: userName,
                                                  paymentStatus: paymentStatus,
                                                  paymentDetails: paymentList,
                                                  billTo:
                                                      companyController.text,
                                                  agentId: selectedAgentId,
                                                  gstNo: gstController.text,
                                                  discount: 0,
                                                  isDiscountPercentage: false,
                                                  isVipGuest: isVip,
                                                );

                                                final success =
                                                    await bookingProvider
                                                        .createBooking(booking);
                                                if (!mounted) return;
                                                setState(
                                                  () => _isProcessing = false,
                                                );
                                                if (success) {
                                                  ToastService.showSuccess(
                                                    context,
                                                    bookingProvider
                                                            .successMessage ??
                                                        'Booking created successfully',
                                                  );
                                                  final bookingProviders =
                                                      Provider.of<
                                                        RoomSeparatedBookingProvider
                                                      >(context, listen: false);
                                                  if (isReservation) {
                                                    bookingProviders.setFilters(
                                                      bookingStatusId: [
                                                        1,
                                                        4,
                                                        5,
                                                        6,
                                                      ],
                                                    );
                                                    await bookingProviders
                                                        .fetchBookings();
                                                    pushAndRemoveUntilFast(
                                                      context,
                                                      LatestReservationListScreen(),
                                                      (route) => route.isFirst,
                                                      ms: 100,
                                                    );
                                                  } else {
                                                    bookingProviders.setFilters(
                                                      bookingStatusId: [2],
                                                    );
                                                    await bookingProviders
                                                        .fetchBookings();
                                                    pushAndRemoveUntilFast(
                                                      context,
                                                      CheckedInReservationListScreen(),
                                                      (route) => route.isFirst,
                                                      ms: 100,
                                                    );
                                                  }
                                                } else {
                                                  ToastService.showError(
                                                    context,
                                                    bookingProvider
                                                            .errorMessage ??
                                                        'Failed to create booking',
                                                  );
                                                }
                                              },
                                        child: _isProcessing
                                            ? SizedBox(
                                                width: 20.w,
                                                height: isTablet ? 10.h : 20.h,
                                                child:
                                                    const CircularProgressIndicator(
                                                      color: Colors.white,
                                                      strokeWidth: 2.0,
                                                    ),
                                              )
                                            : Text(
                                                selectedTab == "Reservation"
                                                    ? "Reserve All Guests"
                                                    : "Confirm & Check-in All Guests",
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 14.sp,
                                                  color: Colors.white,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      appBar: PreferredSize(
                        preferredSize: Size.fromHeight(120.h),
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF75985E), Color(0xFF75985E)],
                            ),
                          ),
                          padding: EdgeInsets.only(
                            top: 45.h,
                            left: 12.w,
                            right: 12.w,
                            bottom: 5.h,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  final canPop = await _handleWillPop();
                                  if (canPop) {
                                    Navigator.pop(context);
                                  }
                                },
                                child: SizedBox(
                                  height: isTablet ? 20.h : 28.h,
                                  width: isTablet ? 20.w : 28.w,
                                  child: Image.asset(
                                    'assets/images/white_back_button.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  widget.isReservation
                                      ? "Reservation"
                                      : "Direct Walk-In",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: isTablet ? 20.h : 28.h,
                                width: isTablet ? 20.w : 28.w,
                              ),
                            ],
                          ),
                        ),
                      ),
                      body: SingleChildScrollView(
                        padding: EdgeInsets.all(14.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 240.w,
                              height: 32.h,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFFFF),
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 4.h,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  buildTab("Reservation"),
                                  buildTab("Direct Walk -In"),
                                ],
                              ),
                            ),
                            SizedBox(height: 14.h),
                            GestureDetector(
                              onTap: () => _openCalendarDialog(),
                              child: Container(
                                width: double.infinity,
                                height: 70.h,
                                padding: EdgeInsets.all(10.w),
                                decoration: BoxDecoration(
                                  color: Color(0xffFFFFFF),
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () => _openCalendarDialog(),
                                        child: buildDateColumn(
                                          label: "Check In",
                                          date: checkInDate,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 16.w),
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () => _openCalendarDialog(),
                                        child: buildDateColumn(
                                          label: "Check Out",
                                          date: checkOutDate,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  "Room Details",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    color: const Color(0xff000000),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            Column(
                              children: List.generate(roomDetails.length, (
                                index,
                              ) {
                                final room = roomDetails[index];
                                TextEditingController roomDiscountCtrl;
                                if (room["discountController"] == null ||
                                    room["discountController"]
                                        is! TextEditingController) {
                                  roomDiscountCtrl = TextEditingController(
                                    text: (room["discount"]?.toString() ?? ''),
                                  );
                                  room["discountController"] = roomDiscountCtrl;
                                } else {
                                  roomDiscountCtrl =
                                      room["discountController"]
                                          as TextEditingController;
                                }

                                return Container(
                                  width: double.infinity,
                                  margin: EdgeInsets.only(bottom: 12.h),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: double.infinity,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF75985E),
                                          borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(10),
                                            topRight: Radius.circular(10),
                                          ),
                                        ),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 12.w,
                                          vertical: 6.h,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "Room ${(index + 1).toString().padLeft(2, '0')}",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                                fontSize: isTablet
                                                    ? 7.sp
                                                    : 12.sp,
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                GestureDetector(
                                                  onTap: () {
                                                    setState(() {
                                                      final totalInventoryAvailable =
                                                          _availabilityProvider
                                                              .availabilityData
                                                              ?.availableCount
                                                              .fold<int>(
                                                                0,
                                                                (sum, e) =>
                                                                    sum +
                                                                    (e.totalAvailableRooms ??
                                                                        0),
                                                              ) ??
                                                          0;

                                                      if (roomDetails.length >=
                                                          totalInventoryAvailable) {
                                                        ToastService.showError(
                                                          context,
                                                          "Cannot add more rooms. Total available inventory is $totalInventoryAvailable.",
                                                        );
                                                        return;
                                                      }

                                                      final newDiscountCtrl =
                                                          TextEditingController();
                                                      final newRoom = {
                                                        "roomType": null,
                                                        "roomNumber": null,
                                                        "selectedItems": null,
                                                        "adultCount": 0,
                                                        "childrenCount": 0,
                                                        "maxAdultCount": 0,
                                                        "maxChildCount": 0,
                                                        "discountController":
                                                            newDiscountCtrl,
                                                      };
                                                      roomDetails.add(newRoom);
                                                      noOfRoomsController.text =
                                                          roomDetails.length
                                                              .toString()
                                                              .padLeft(2, '0');
                                                    });
                                                  },
                                                  child: Padding(
                                                    padding: EdgeInsets.only(
                                                      right: 8.w,
                                                    ),
                                                    child: Image.asset(
                                                      'assets/images/add_green.png',
                                                      width: isTablet
                                                          ? 15.w
                                                          : 20.w,
                                                      height: isTablet
                                                          ? 15.h
                                                          : 20.h,
                                                      fit: BoxFit.contain,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),

                                                if (index != 0)
                                                  GestureDetector(
                                                    onTap: () {
                                                      if (roomDetails.length ==
                                                          1) {
                                                        ToastService.showError(
                                                          context,
                                                          "Please add at least one room.",
                                                        );
                                                        return;
                                                      }
                                                      setState(() {
                                                        final removed =
                                                            roomDetails
                                                                .removeAt(
                                                                  index,
                                                                );
                                                        final ctrl =
                                                            removed["discountController"]
                                                                as TextEditingController?;
                                                        ctrl?.dispose();
                                                        noOfRoomsController
                                                            .text = roomDetails
                                                            .length
                                                            .toString()
                                                            .padLeft(2, '0');
                                                      });
                                                    },
                                                    child: Image.asset(
                                                      'assets/images/resclose.png',
                                                      width: isTablet
                                                          ? 10.w
                                                          : 20.w,
                                                      height: isTablet
                                                          ? 10.h
                                                          : 20.h,
                                                      fit: BoxFit.contain,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: 8.h),
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 12.w,
                                          vertical: 5.h,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: GestureDetector(
                                                onTap: () async {
                                                  if (availabilityProvider
                                                          .isLoading ||
                                                      !availabilityProvider
                                                          .isAvailable) {
                                                    ToastService.showError(
                                                      context,
                                                      "Please check availability first.",
                                                    );
                                                    return;
                                                  }
                                                  setState(
                                                    () => _isModalOpen = true,
                                                  );
                                                  FocusScope.of(
                                                    context,
                                                  ).unfocus();
                                                  final value =
                                                      await showRoomTypeBottomSheetUI(
                                                        context,
                                                        room["roomType"],
                                                      );
                                                  setState(
                                                    () => _isModalOpen = false,
                                                  );
                                                  WidgetsBinding.instance
                                                      .addPostFrameCallback((
                                                        _,
                                                      ) {
                                                        if (mounted) {
                                                          FocusScope.of(
                                                            context,
                                                          ).unfocus();
                                                        }
                                                      });
                                                  if (value != null) {
                                                    final selectedType =
                                                        availabilityProvider
                                                            .availabilityData
                                                            ?.availableCount
                                                            .firstWhere(
                                                              (e) =>
                                                                  e.roomTypeName ==
                                                                  value,
                                                            );

                                                    setState(() {
                                                      room["roomType"] = value;
                                                      room["roomNumber"] = null;
                                                      room["selectedItems"] =
                                                          null;

                                                      room["adultCount"] = 0;
                                                      room["childrenCount"] = 0;
                                                      room["maxAdultCount"] =
                                                          selectedType
                                                              ?.adultCount ??
                                                          0;
                                                      room["maxChildCount"] =
                                                          selectedType
                                                              ?.childCount ??
                                                          0;
                                                      final discountCtrl =
                                                          room["discountController"];
                                                      if (discountCtrl
                                                          is TextEditingController) {
                                                        discountCtrl.text = '';
                                                      } else {
                                                        room["discountController"] =
                                                            TextEditingController(
                                                              text: '',
                                                            );
                                                      }
                                                    });
                                                  }
                                                },
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "Room Type",
                                                      style: TextStyle(
                                                        fontSize: isTablet
                                                            ? 8.sp
                                                            : 11.sp,
                                                        color: const Color(
                                                          0xFF9B9B9B,
                                                        ),
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                    SizedBox(height: 4.h),
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: Text(
                                                            room["roomType"] ??
                                                                "Select Room Type",
                                                            style: TextStyle(
                                                              fontSize: isTablet
                                                                  ? 8.sp
                                                                  : 12.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              color:
                                                                  const Color(
                                                                    0xFF000000,
                                                                  ),
                                                            ),
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                        ),
                                                        Icon(
                                                          Icons
                                                              .keyboard_arrow_down_rounded,
                                                          color: Colors.black,
                                                          size: isTablet
                                                              ? 12.sp
                                                              : 18.sp,
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            SizedBox(width: 22.w),
                                            Expanded(
                                              child: GestureDetector(
                                                onTap:
                                                    selectedTab == "Reservation"
                                                    ? null
                                                    : () async {
                                                        if (availabilityProvider
                                                                .isLoading ||
                                                            !availabilityProvider
                                                                .isAvailable) {
                                                          ToastService.showError(
                                                            context,
                                                            "Please check availability first.",
                                                          );

                                                          return;
                                                        }
                                                        if (room["roomType"] ==
                                                            null) {
                                                          ToastService.showError(
                                                            context,
                                                            "Please select room type first.",
                                                          );

                                                          return;
                                                        }
                                                        setState(
                                                          () => _isModalOpen =
                                                              true,
                                                        );
                                                        FocusScope.of(
                                                          context,
                                                        ).unfocus();
                                                        final value =
                                                            await showRoomNumberBottomSheetUI(
                                                              context,
                                                              room["roomType"],
                                                            );
                                                        setState(
                                                          () => _isModalOpen =
                                                              false,
                                                        );
                                                        WidgetsBinding.instance
                                                            .addPostFrameCallback(
                                                              (_) {
                                                                if (mounted) {
                                                                  FocusScope.of(
                                                                    context,
                                                                  ).unfocus();
                                                                }
                                                              },
                                                            );
                                                        if (value != null) {
                                                          setState(
                                                            () =>
                                                                room["roomNumber"] =
                                                                    value,
                                                          );
                                                        }
                                                      },
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "Room",
                                                      style: TextStyle(
                                                        fontSize: isTablet
                                                            ? 8.sp
                                                            : 11.sp,
                                                        color: const Color(
                                                          0xFF9B9B9B,
                                                        ),
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                    SizedBox(height: 4.h),
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: Text(
                                                            room["roomNumber"] ??
                                                                "Select Room",
                                                            style: TextStyle(
                                                              fontSize: isTablet
                                                                  ? 8.sp
                                                                  : 12.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              color:
                                                                  selectedTab ==
                                                                      "Reservation"
                                                                  ? const Color(
                                                                      0xFF9B9B9B,
                                                                    )
                                                                  : const Color(
                                                                      0xFF000000,
                                                                    ),
                                                            ),
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                        ),
                                                        Icon(
                                                          Icons
                                                              .keyboard_arrow_down_rounded,
                                                          color:
                                                              selectedTab ==
                                                                  "Reservation"
                                                              ? Colors.grey
                                                              : Colors.black,
                                                          size: isTablet
                                                              ? 15.sp
                                                              : 18.sp,
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: 6.h),
                                      const Divider(
                                        color: Color(0xffEEEEEE),
                                        thickness: 1,
                                        height: 1,
                                      ),
                                      SizedBox(height: 6.h),
                                      _buildCounterRow(
                                        img: 'assets/images/dirper.png',
                                        iconColor: const Color(0xFFFFB74D),
                                        label: "Adult",
                                        count: room["adultCount"],
                                        maxCount: room["maxAdultCount"] ?? 0,
                                        roomTypeSelected:
                                            selectedTab == "Reservation"
                                            ? room["roomType"] != null
                                            : room["roomType"] != null &&
                                                  room["roomNumber"] != null,

                                        onIncrease: () {
                                          if (room["roomType"] == null ||
                                              (_isDirectWalkIn &&
                                                  room["roomNumber"] == null)) {
                                            ToastService.showError(
                                              context,
                                              _isDirectWalkIn
                                                  ? "Please select room type and room first."
                                                  : "Please select room type first.",
                                            );

                                            return;
                                          }

                                          final maxAdult =
                                              (room["maxAdultCount"] ?? 0)
                                                  as int;
                                          final current =
                                              (room["adultCount"] ?? 0) as int;
                                          if (current < maxAdult) {
                                            setState(() {
                                              room["adultCount"] = current + 1;
                                              final int newPersons =
                                                  ((room["adultCount"] ?? 0)
                                                      as int) +
                                                  ((room["childrenCount"] ?? 0)
                                                      as int);
                                              if (room["selectedItems"] !=
                                                      null &&
                                                  room["selectedItems"]["package"] !=
                                                      null) {
                                                room["selectedItems"]["package"]["personCount"] =
                                                    newPersons;
                                              }
                                            });
                                          }
                                        },
                                        onDecrease: () {
                                          final current =
                                              (room["adultCount"] ?? 0) as int;
                                          if (current > 0) {
                                            setState(() {
                                              room["adultCount"] = current - 1;
                                              final int newPersons =
                                                  ((room["adultCount"] ?? 0)
                                                      as int) +
                                                  ((room["childrenCount"] ?? 0)
                                                      as int);
                                              if (room["selectedItems"] !=
                                                      null &&
                                                  room["selectedItems"]["package"] !=
                                                      null) {
                                                room["selectedItems"]["package"]["personCount"] =
                                                    newPersons;
                                              }
                                            });
                                          }
                                        },
                                      ),
                                      _buildCounterRow(
                                        img: 'assets/images/dirchild.png',
                                        iconColor: const Color(0xFF8E24AA),
                                        label: "Children",
                                        count: room["childrenCount"],
                                        maxCount: room["maxChildCount"] ?? 0,
                                        roomTypeSelected:
                                            selectedTab == "Reservation"
                                            ? room["roomType"] != null
                                            : room["roomType"] != null &&
                                                  room["roomNumber"] != null,

                                        onIncrease: () {
                                          if (room["roomType"] == null ||
                                              (_isDirectWalkIn &&
                                                  room["roomNumber"] == null)) {
                                            ToastService.showError(
                                              context,
                                              _isDirectWalkIn
                                                  ? "Please select room type and room first."
                                                  : "Please select room type first.",
                                            );
                                            return;
                                          }

                                          final maxChild =
                                              (room["maxChildCount"] ?? 0)
                                                  as int;
                                          final current =
                                              (room["childrenCount"] ?? 0)
                                                  as int;
                                          if (current < maxChild) {
                                            setState(() {
                                              room["childrenCount"] =
                                                  current + 1;
                                              final int newPersons =
                                                  ((room["adultCount"] ?? 0)
                                                      as int) +
                                                  ((room["childrenCount"] ?? 0)
                                                      as int);
                                              if (room["selectedItems"] !=
                                                      null &&
                                                  room["selectedItems"]["package"] !=
                                                      null) {
                                                room["selectedItems"]["package"]["personCount"] =
                                                    newPersons;
                                              }
                                            });
                                          }
                                        },
                                        onDecrease: () {
                                          final current =
                                              (room["childrenCount"] ?? 0)
                                                  as int;
                                          if (current > 0) {
                                            setState(() {
                                              room["childrenCount"] =
                                                  current - 1;
                                              final int newPersons =
                                                  ((room["adultCount"] ?? 0)
                                                      as int) +
                                                  ((room["childrenCount"] ?? 0)
                                                      as int);
                                              if (room["selectedItems"] !=
                                                      null &&
                                                  room["selectedItems"]["package"] !=
                                                      null) {
                                                room["selectedItems"]["package"]["personCount"] =
                                                    newPersons;
                                              }
                                            });
                                          }
                                        },
                                      ),
                                      SizedBox(height: 6.h),

                                      buildHypenLabeledField(
                                        "Discount",
                                        "--Enter Discount--",
                                        onChanged: (value) {
                                          if (value != null &&
                                              value.isNotEmpty) {
                                            final discountValue =
                                                double.tryParse(value) ?? 0.0;

                                            final roomType = _availabilityProvider
                                                .availabilityData
                                                ?.availableCount
                                                .firstWhere(
                                                  (e) =>
                                                      e.roomTypeName ==
                                                      room["roomType"],
                                                  orElse: () =>
                                                      AvailableByBranchRoomType(
                                                        roomTypeId: 0,
                                                        roomTypeName: '',
                                                        description: '',
                                                        adultCount: 0,
                                                        childCount: 0,
                                                        basePrice: 0.0,
                                                        discountDetails: [],
                                                        taxAmount: 0.0,
                                                        branchId: 0,
                                                        branchName: '',
                                                        squareFeet: '',
                                                        status: false,
                                                        totalAmount: 0.0,
                                                        totalAvailableRooms: 0,
                                                        roomDetails: [],
                                                        images: [],
                                                        taxDetails: [],
                                                        roomTypeAmenity: [],
                                                        addon: [],
                                                      ),
                                                );

                                            if (roomType != null &&
                                                roomType.roomTypeId != 0) {
                                              double roomUnitPrice =
                                                  roomType.basePrice;
                                              if (roomType
                                                  .discountDetails
                                                  .isNotEmpty) {
                                                final d = roomType
                                                    .discountDetails
                                                    .first;
                                                final dp =
                                                    (d.discountedPrice ?? 0.0);
                                                if (dp > 0) roomUnitPrice = dp;
                                              }

                                              final nights = calculateNights();
                                              final maxAllowedDiscount =
                                                  roomUnitPrice * nights;

                                              if (discountValue >
                                                  maxAllowedDiscount) {
                                                WidgetsBinding.instance
                                                    .addPostFrameCallback((_) {
                                                      roomDiscountCtrl.text =
                                                          maxAllowedDiscount
                                                              .toStringAsFixed(
                                                                2,
                                                              );
                                                      roomDiscountCtrl
                                                              .selection =
                                                          TextSelection.fromPosition(
                                                            TextPosition(
                                                              offset:
                                                                  roomDiscountCtrl
                                                                      .text
                                                                      .length,
                                                            ),
                                                          );
                                                    });
                                              }
                                            }
                                          }
                                        },

                                        hintImagePath:
                                            'assets/images/discount_green.png',
                                        keyboardType: TextInputType.number,
                                        controller: roomDiscountCtrl,
                                        inputFormatters: [
                                          FilteringTextInputFormatter.allow(
                                            RegExp(r'^\d*\.?\d*$'),
                                          ),
                                        ],
                                        suffixIcon: Container(
                                          height: isTablet ? 12.sp : 20.sp,
                                          width: isTablet ? 12.sp : 20.sp,
                                          margin: EdgeInsets.only(
                                            right: isTablet ? 4.w : 8.w,
                                          ),
                                          child: Image.asset(
                                            "assets/images/rupees_sym.png",
                                            height: isTablet ? 8.sp : 20.sp,
                                            width: isTablet ? 8.sp : 20.sp,
                                          ),
                                        ),
                                        imagePadding: EdgeInsets.only(
                                          right: 8.w,
                                          left: 12.w,
                                        ),
                                        labelColor: Color(0xff3A3C43),
                                        hintColor: Color(0xff6F7176),
                                        labelFontWeight: FontWeight.w600,
                                        horizontalPadding: 14.w,
                                      ),
                                      SizedBox(height: 6.h),
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 12.w,
                                          vertical: 8.h,
                                        ),
                                        child: Column(
                                          children: [
                                            if (room["selectedItems"] == null)
                                              GestureDetector(
                                                onTap: () async {
                                                  final provider =
                                                      Provider.of<
                                                        CheckAvailablityBybranchProvider
                                                      >(context, listen: false);
                                                  if (checkOutDate == null ||
                                                      provider.isLoading ||
                                                      !provider.isAvailable ||
                                                      room["roomType"] ==
                                                          null ||
                                                      (_isDirectWalkIn &&
                                                          room["roomNumber"] ==
                                                              null)) {
                                                    ToastService.showError(
                                                      context,
                                                      "Please select room type and room first.",
                                                    );

                                                    return;
                                                  }
                                                  final selectedType = availabilityProvider
                                                      .availabilityData
                                                      ?.availableCount
                                                      .firstWhere(
                                                        (e) =>
                                                            e.roomTypeName ==
                                                            room["roomType"],
                                                        orElse: () =>
                                                            AvailableByBranchRoomType(
                                                              roomTypeId: 0,
                                                              roomTypeName: '',
                                                              description: '',
                                                              adultCount: 0,
                                                              childCount: 0,
                                                              basePrice: 0.0,
                                                              discountDetails:
                                                                  [],
                                                              taxAmount: 0.0,
                                                              branchId: 0,
                                                              branchName: '',
                                                              squareFeet: '',
                                                              status: false,
                                                              totalAmount: 0.0,
                                                              totalAvailableRooms:
                                                                  0,
                                                              roomDetails: [],
                                                              images: [],
                                                              taxDetails: [],
                                                              roomTypeAmenity:
                                                                  [],
                                                              addon: [],
                                                            ),
                                                      );
                                                  final personCount =
                                                      (room["adultCount"] ??
                                                          0) +
                                                      (room["childrenCount"] ??
                                                          0);
                                                  final result = await pushFast(
                                                    context,
                                                    SelectMoreScreen(
                                                      previousSelection:
                                                          room["selectedItems"],
                                                      addOnData:
                                                          selectedType?.addon,
                                                      personCount:
                                                          personCount > 0
                                                          ? personCount
                                                          : 1,
                                                    ),
                                                    ms: 100,
                                                  );
                                                  if (result != null) {
                                                    setState(() {
                                                      room["selectedItems"] =
                                                          result;
                                                    });
                                                  }
                                                },
                                                child: Container(),

                                                // child: Container(
                                                //   width: double.infinity,
                                                //   decoration: BoxDecoration(
                                                //     color: const Color(
                                                //       0xFFFFF5F5,
                                                //     ),
                                                //     borderRadius:
                                                //         BorderRadius.circular(
                                                //           6.r,
                                                //         ),
                                                //   ),
                                                //   padding: EdgeInsets.symmetric(
                                                //     vertical: 8.h,
                                                //   ),
                                                //   alignment: Alignment.center,
                                                //   child: Row(
                                                //     mainAxisAlignment:
                                                //         MainAxisAlignment
                                                //             .center,
                                                //     children: [
                                                //       Text(
                                                //         "Select More",
                                                //         style: TextStyle(
                                                //           color: const Color(
                                                //             0xFFEB5569,
                                                //           ),
                                                //           fontWeight:
                                                //               FontWeight.w600,
                                                //           fontSize: isTablet
                                                //               ? 7.sp
                                                //               : 13.sp,
                                                //         ),
                                                //       ),
                                                //       SizedBox(
                                                //         width: isTablet
                                                //             ? 3.w
                                                //             : 4.w,
                                                //       ),
                                                //       Image.asset(
                                                //         'assets/images/addred.png',
                                                //         width: isTablet
                                                //             ? 10.w
                                                //             : 16.w,
                                                //         height: isTablet
                                                //             ? 10.sp
                                                //             : 16.h,
                                                //         fit: BoxFit.contain,
                                                //       ),
                                                //     ],
                                                //   ),
                                                // ),
                                              ),
                                            if (room["selectedItems"] != null)
                                              _buildSelectedItemsCard(
                                                room["selectedItems"],
                                                room,
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              "Guest Details",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: isTablet ? 8.sp : 13.sp,
                                color: const Color(0xff000000),
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 10.h,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: AlwaysOnTopDropdownField<String>(
                                          label: "ID Proof",
                                          value: selectedIdProof,
                                          items: _idProof,
                                          onChanged: (v) {
                                            setState(() {
                                              selectedIdProof = v;
                                              idNumberController.clear();
                                              notesController.clear();
                                              _selectedFiles.clear();
                                              dateController.clear();
                                            });
                                            if (v != null) {
                                              _handleScanButtonTap();
                                            }
                                          },
                                          suffixImagePath:
                                              "assets/images/dropdown_arrow.png",
                                          validator: (value) {
                                            if (value == null) {
                                              return "Please select guest type";
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: AlwaysOnTopTextField(
                                          label: "Id Number",
                                          suffixImagePath:
                                              "assets/images/id_icon.png",
                                          textInputFormatter:
                                              selectedIdProof == 'Aadhar Card'
                                              ? [
                                                  FilteringTextInputFormatter
                                                      .digitsOnly,
                                                  Aadharinputformatter(),
                                                ]
                                              : [],

                                          controller: idNumberController,
                                          maxLength: getidlength(
                                            selectedIdProof,
                                          ),
                                          validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                              return "Please enter id number";
                                            }
                                            return null;
                                          },
                                          onSuffixTap: () {
                                            print("Suffix icon clicked!");
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 10.h),
                                  AlwaysOnTopTextField(
                                    isRequired: true,
                                    label: "Guest Name",
                                    suffixImagePath:
                                        "assets/images/first_name.png",
                                    controller: guestNameController,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return "Please enter guest name";
                                      }
                                      return null;
                                    },
                                    onSuffixTap: () {
                                      print("Suffix icon clicked!");
                                    },
                                  ),
                                  SizedBox(height: 10.h),
                              IntlPhoneField(
                                controller: guestMobileController,
                                initialCountryCode: 'IN',
                                onChanged: (phone) {
                                  print(guestMobileController.text);
                                  print(
                                    phone.completeNumber,
                                  ); // +919876543210
                                  print(phone.countryCode); // +91
                                  print(phone.number); // 9876543210

                                  countryCode = phone.countryCode;
                                },
                                validator: (phone) {
                                  if (phone == null ) {
                                    return 'Enter valid number';
                                  }
                                  return null;
                                },

                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                ),

                                dropdownTextStyle: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  color: Colors.black,
                                ),

                                decoration: InputDecoration(
                                  // counterText: '',
                                  isDense: true,
                                  floatingLabelBehavior: FloatingLabelBehavior.always,
                                  label: RichText(
                                    text: TextSpan(
                                      text: "mobile Number",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: ' *',
                                          style: TextStyle(
                                            color: Colors.red,
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                          ),
                                        ),
                                      ]

                                    ),
                                  ),

                                  contentPadding:
                                  EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),

                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.r),
                                    borderSide: const BorderSide(color: Color(0xffE0E0E0)),
                                  ),

                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.r),
                                    borderSide: const BorderSide(color: Colors.green, width: 1.2),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.r),
                                    borderSide: const BorderSide(
                                      color: Colors.red,
                                      width: 1,
                                    ),
                                  ),

                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.r),
                                    borderSide: const BorderSide(
                                      color: Colors.red,
                                      width: 1.2,
                                    ),
                                  ),),
                              ),
                                  SizedBox(height: 10.h),
                                  // AlwaysOnTopTextField(
                                  //   keyboardType: TextInputType.number,
                                  //   maxLength: 10,
                                  //   isRequired: true,
                                  //   label: "Mobile Number",
                                  //   suffixImagePath:
                                  //       "assets/images/mobile_icon.png",
                                  //   controller: guestMobileController,
                                  //   validator: (value) {
                                  //     if (value == null || value.isEmpty) {
                                  //       return "Please enter Mobile Number";
                                  //     }
                                  //     return null;
                                  //   },
                                  //   onSuffixTap: () {
                                  //     print("Suffix icon clicked!");
                                  //   },
                                  // ),
                                  // SizedBox(height: 10.h),
                                  AlwaysOnTopDatePickerField(
                                    label: "DOB",
                                    value: selectedDate,
                                    controller: dateController,
                                    suffixImagePath:
                                        "assets/images/date_picker_direc.png",
                                    allowFutureDates: false,
                                    dateOnly: true,
                                    onChanged: (picked) {
                                      setState(() {
                                        selectedDate = picked;
                                      });
                                    },
                                  ),
                                  SizedBox(height: 10.h),
                                  AlwaysOnTopTextField(
                                    label: "Email Address",
                                    suffixImagePath:
                                        "assets/images/email_icons.png",
                                    controller: guestEmailController,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return "Please enter Email";
                                      }
                                      return null;
                                    },
                                    onSuffixTap: () {
                                      print("Suffix icon clicked!");
                                    },
                                  ),
                                  SizedBox(height: 10.h),
                                  AlwaysOnTopTextField(
                                    label: "Address",
                                    maxLines: 4,
                                    controller: notesController,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return "Please enter Address";
                                      }
                                      return null;
                                    },
                                    onSuffixTap: () {
                                      print("Suffix icon clicked!");
                                    },
                                  ),
                                  SizedBox(height: 10.h),
                                  Text(
                                    "Attachments",
                                    style: TextStyle(
                                      color: Color(0xFF121319),
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                    ),
                                  ),
                                  SizedBox(height: 5.h),
                                  Column(
                                    children: [
                                      for (
                                        int i = 0;
                                        i < _selectedFiles.length;
                                        i++
                                      )
                                        Padding(
                                          padding: EdgeInsets.only(bottom: 8.h),
                                          child: GestureDetector(
                                            onTap: () {
                                              if (_selectedFiles[i].bytes !=
                                                  null) {
                                                _showFilePreview(
                                                  _selectedFiles[i],
                                                );
                                              } else {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Cannot preview ${_selectedFiles[i].name} - file data is missing',
                                                    ),
                                                    backgroundColor: Colors.red,
                                                  ),
                                                );
                                              }
                                            },
                                            child: Container(
                                              width: double.infinity,
                                              height: 35.h,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFE5EAE6),
                                                borderRadius:
                                                    BorderRadius.circular(6.r),
                                              ),
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 8.w,
                                                ),
                                                child: Row(
                                                  children: [
                                                    _getFileIcon(
                                                      _selectedFiles[i],
                                                    ),
                                                    SizedBox(width: 6.w),
                                                    Expanded(
                                                      child: Column(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            _selectedFiles[i]
                                                                .name,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: TextStyle(
                                                              fontSize: isTablet
                                                                  ? 8.sp
                                                                  : 12.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              color:
                                                                  const Color(
                                                                    0xFF263238,
                                                                  ),
                                                            ),
                                                          ),
                                                          if (_selectedFiles[i]
                                                                  .bytes ==
                                                              null)
                                                            Text(
                                                              'No file data',
                                                              style: TextStyle(
                                                                fontSize:
                                                                    isTablet
                                                                    ? 8.sp
                                                                    : 10.sp,
                                                                color:
                                                                    Colors.red,
                                                              ),
                                                            ),
                                                        ],
                                                      ),
                                                    ),
                                                    GestureDetector(
                                                      onTap: () {
                                                        setState(() {
                                                          _selectedFiles
                                                              .removeAt(i);
                                                        });
                                                      },
                                                      child: Icon(
                                                        Icons.close,
                                                        size: 14.sp,
                                                        color: const Color(
                                                          0xFF263238,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      if (_selectedFiles.isEmpty)
                                        GestureDetector(
                                          onTap: () =>
                                              _showAttachmentOptions(context),
                                          child: CustomPaint(
                                            painter: DashedBorderPainter(),
                                            child: Container(
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(8.r),
                                              ),
                                              child: Center(
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    SizedBox(height: 10.h),
                                                    Text(
                                                      "Click to Upload",
                                                      style: TextStyle(
                                                        fontSize: isTablet
                                                            ? 8.sp
                                                            : 12.sp,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                        color: const Color(
                                                          0xFF0B0B0B,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(height: 2.h),
                                                    Text(
                                                      "Supports: JPG, PNG, PDF Up to 500KB",
                                                      style: TextStyle(
                                                        fontSize: isTablet
                                                            ? 8.sp
                                                            : 12.sp,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                        color: const Color(
                                                          0xFF767676,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(height: 10.h),
                                                    Container(
                                                      width: isTablet
                                                          ? 70.w
                                                          : 88.w,
                                                      height: isTablet
                                                          ? 20.h
                                                          : 30.h,
                                                      decoration: BoxDecoration(
                                                        color: Colors.white,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              6.r,
                                                            ),
                                                        border: Border.all(
                                                          color: const Color(
                                                            0xFF1FA155,
                                                          ),
                                                          width: 1,
                                                        ),
                                                      ),
                                                      child: Center(
                                                        child: Text(
                                                          "Browse files",
                                                          style: TextStyle(
                                                            fontSize: isTablet
                                                                ? 7.sp
                                                                : 12.sp,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: const Color(
                                                              0xFF1FA155,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(height: 10.h),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        )
                                      else
                                        GestureDetector(
                                          onTap: () =>
                                              _showAttachmentOptions(context),
                                          child: Container(
                                            margin: EdgeInsets.only(top: 8.h),
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFFF5F5),
                                              borderRadius:
                                                  BorderRadius.circular(6.r),
                                            ),
                                            padding: EdgeInsets.symmetric(
                                              vertical: 8.h,
                                            ),
                                            alignment: Alignment.center,
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  "Select More Files",
                                                  style: TextStyle(
                                                    color: const Color(
                                                      0xFFEB5569,
                                                    ),
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 13.sp,
                                                  ),
                                                ),
                                                SizedBox(width: 4.w),
                                                Image.asset(
                                                  'assets/images/addred.png',
                                                  width: isTablet ? 13.w : 16.w,
                                                  height: isTablet
                                                      ? 13.h
                                                      : 16.h,
                                                  fit: BoxFit.contain,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  SizedBox(height: 8.h),
                                  selectedTab == "Reservation"
                                      ? const SizedBox()
                                      : Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Digital Signature",
                                              style: TextStyle(
                                                color: const Color(0xFF121319),
                                                fontSize: isTablet
                                                    ? 8.sp
                                                    : 12.sp,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            SizedBox(height: 4.h),

                                            _customerSignatureBytes == null
                                                ? InkWell(
                                                    onTap: () {
                                                      pushFast(
                                                        context,
                                                        SignatureCaptureScreen(
                                                          onSignatureDone:
                                                              (
                                                                Uint8List bytes,
                                                              ) {
                                                                setState(() {
                                                                  _customerSignatureBytes =
                                                                      bytes;
                                                                });
                                                              },
                                                        ),
                                                        ms: 100,
                                                      );
                                                    },
                                                    child: Container(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                            horizontal: 8.w,
                                                            vertical: 6.h,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        border: Border.all(
                                                          color: const Color(
                                                            0xFFEBEBEB,
                                                          ),
                                                        ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              5.r,
                                                            ),
                                                        color: Colors.white,
                                                      ),
                                                      child: Row(
                                                        children: [
                                                          Image.asset(
                                                            "assets/images/signature.png",
                                                            height: isTablet
                                                                ? 18.h
                                                                : 22.h,
                                                            width: isTablet
                                                                ? 20.w
                                                                : 26.w,
                                                          ),
                                                          SizedBox(width: 10.w),
                                                          Text(
                                                            "Add Digital Signature",
                                                            style: TextStyle(
                                                              fontSize: isTablet
                                                                  ? 8.sp
                                                                  : 12.5.sp,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              color:
                                                                  const Color(
                                                                    0xff374151,
                                                                  ),
                                                            ),
                                                          ),
                                                          const Spacer(),
                                                          Image.asset(
                                                            "assets/images/add.png",
                                                            height: isTablet
                                                                ? 14.h
                                                                : 22.h,
                                                            width: isTablet
                                                                ? 14.w
                                                                : 22.w,
                                                            color: const Color(
                                                              0xff475CB2,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  )
                                                : Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          horizontal: isTablet
                                                              ? 6.w
                                                              : 8.w,
                                                          vertical: isTablet
                                                              ? 4.h
                                                              : 6.h,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            5.r,
                                                          ),
                                                      border: Border.all(
                                                        color: const Color(
                                                          0xFFE5E7EB,
                                                        ),
                                                      ),
                                                      color: Colors.white,
                                                    ),
                                                    child: Row(
                                                      children: [
                                                        GestureDetector(
                                                          onTap: () =>
                                                              _showSignaturePreview(
                                                                context,
                                                              ),
                                                          child: Container(
                                                            decoration: BoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    7.r,
                                                                  ),
                                                              border: Border.all(
                                                                color: Color(
                                                                  0xffEBEBEB,
                                                                ),
                                                                width: 0.8.w,
                                                              ),
                                                            ),
                                                            child: ClipRRect(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    7.r,
                                                                  ),
                                                              child: Image.memory(
                                                                _customerSignatureBytes!,
                                                                height: isTablet
                                                                    ? 24.h
                                                                    : 32.h,
                                                                width: isTablet
                                                                    ? 28.w
                                                                    : 38.w,
                                                                fit: BoxFit
                                                                    .contain,
                                                              ),
                                                            ),
                                                          ),
                                                        ),

                                                        SizedBox(width: 5.w),
                                                        Expanded(
                                                          child: GestureDetector(
                                                            onTap: () =>
                                                                _showSignaturePreview(
                                                                  context,
                                                                ),
                                                            child: Text(
                                                              "signature.png",
                                                              style: TextStyle(
                                                                fontSize:
                                                                    isTablet
                                                                    ? 8.sp
                                                                    : 14.sp,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color:
                                                                    const Color(
                                                                      0xff111827,
                                                                    ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),

                                                        GestureDetector(
                                                          onTap: () {
                                                            setState(() {
                                                              _customerSignatureBytes =
                                                                  null;
                                                            });
                                                          },
                                                          child: Image.asset(
                                                            "assets/images/resclose.png",
                                                            height: isTablet
                                                                ? 16.h
                                                                : 22.h,
                                                            width: isTablet
                                                                ? 16.w
                                                                : 22.w,
                                                            color: const Color(
                                                              0xffEB5569,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                          ],
                                        ),
                                ],
                              ),
                            ),
                            SizedBox(height: 14.h),
                            Text(
                              "Company Details",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: isTablet ? 8.sp : 13.sp,
                                color: const Color(0xff000000),
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 10.h,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Transform.translate(
                                    offset: Offset(-12.w, 0),
                                    child: Row(
                                      children: [
                                        Transform.scale(
                                          scale: 1,
                                          child: Checkbox(
                                            value: isVip,
                                            onChanged: (value) {
                                              setState(() {
                                                isVip = value ?? false;
                                              });
                                            },
                                            side:
                                                MaterialStateBorderSide.resolveWith(
                                                  (states) {
                                                    if (states.contains(
                                                      MaterialState.selected,
                                                    )) {
                                                      return BorderSide(
                                                        color: Color(
                                                          0xFF75985E,
                                                        ),
                                                        width: 1.w,
                                                      );
                                                    }
                                                    return BorderSide(
                                                      color: Color(0xFFD9D9D9),
                                                      width: 1.w,
                                                    );
                                                  },
                                                ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(4.r),
                                            ),
                                            activeColor: const Color(
                                              0xFF75985E,
                                            ),
                                            checkColor: Colors.white,
                                            materialTapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                          ),
                                        ),
                                        SizedBox(width: 4.w),
                                        Text(
                                          "VIP Guest – Apply Free Stay",
                                          style: AppTextStyles.baseTextStyle()
                                              .copyWith(
                                                fontSize: isTablet
                                                    ? 8.sp
                                                    : 13.sp,
                                                color: const Color(0xFF3A3C43),
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  buildHypenLabeledField(
                                    "Company Name",
                                    "--Enter Company--",
                                    hintImagePath: 'assets/images/company.png',
                                    controller: companyController,
                                    labelColor: Color(0xff3A3C43),
                                    hintColor: Color(0xff6F7176),
                                    labelFontWeight: FontWeight.w600,
                                  ),
                                  Consumer<TravelAgentProvider>(
                                    builder: (context, travelAgentProvider, _) {
                                      final agentItems = travelAgentProvider
                                          .activeAgents
                                          .map(
                                            (agent) =>
                                                agent.agentName ??
                                                'Unknown Agent',
                                          )
                                          .toList();

                                      // ✅ Print full list
                                      debugPrint(
                                        'Agent Items List: $agentItems',
                                      );

                                      // ✅ Print each agent name separately
                                      for (var name in agentItems) {
                                        debugPrint('Agent Name: $name');
                                      }

                                      final allAgentItems = [...agentItems];

                                      return buildDirectWalkInDropdown(
                                        label: "Agent",
                                        value: selectedAgent,
                                        items: allAgentItems,
                                        onChanged: (v) {
                                          setState(() {
                                            selectedAgent = v;
                                          });
                                        },
                                        iconPath: 'assets/images/company.png',
                                        labelFontSize: isTablet
                                            ? 8.sp
                                            : 12.5.sp,
                                        arrowIconSize: isTablet ? 10.sp : 20.sp,
                                        labelFontWeight: FontWeight.w600,
                                      );
                                    },
                                  ),
                                  buildHypenLabeledField(
                                    "GST Number",
                                    "--Enter GST No--",
                                    hintImagePath: 'assets/images/gst.png',
                                    controller: gstController,
                                    labelColor: const Color(0xff3A3C43),
                                    hintColor: const Color(0xff6F7176),
                                    labelFontWeight: FontWeight.w600,
                                    keyboardType: TextInputType.text,
                                    inputFormatters: [
                                      LengthLimitingTextInputFormatter(15),
                                      FilteringTextInputFormatter.allow(
                                        RegExp(r'[0-9A-Za-z]'),
                                      ),
                                      TextInputFormatter.withFunction((
                                        oldValue,
                                        newValue,
                                      ) {
                                        final upper = newValue.text
                                            .toUpperCase();
                                        return newValue.copyWith(
                                          text: upper,
                                          selection: newValue.selection,
                                        );
                                      }),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 7.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Collect Payment",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    color: const Color(0xff000000),
                                  ),
                                ),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      final controller =
                                          TextEditingController();
                                      controller.addListener(
                                        () => setState(() {}),
                                      );
                                      paymentEntries.add({
                                        "amountController": controller,
                                        "paymentMethod": null,
                                        "refController":
                                            TextEditingController(),
                                        "payableAtPropertyController":
                                            TextEditingController(),
                                        "isLocked": false,
                                        "selectedBankAccount": null,
                                        "selectedAccountId": null,
                                      });
                                    });
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFFFFFF),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6.r),
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 6.w,
                                    ),
                                    minimumSize: Size(0.w, 26.h),
                                    elevation: 0,
                                  ),
                                  icon: Padding(
                                    padding: EdgeInsets.zero,
                                    child: Icon(
                                      Icons.add,
                                      color: const Color(0xff2A2A2A),
                                      size: isTablet ? 8.sp : 18.sp,
                                      weight: 900,
                                    ),
                                  ),
                                  label: Text(
                                    "Add Payment",
                                    style: TextStyle(
                                      fontSize: isTablet ? 7.sp : 11.sp,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xff2A2A2A),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 3.h),
                            Column(
                              children: List.generate(paymentEntries.length, (
                                index,
                              ) {
                                final payment = paymentEntries[index];
                                final bool entryHasAmount =
                                    (payment["amountController"]
                                            as TextEditingController)
                                        .text
                                        .trim()
                                        .isNotEmpty;
                                final double entryAmount =
                                    double.tryParse(
                                      (payment["amountController"]
                                              as TextEditingController)
                                          .text
                                          .replaceAll(',', ''),
                                    ) ??
                                    0.0;
                                final bool canPayThisEntry =
                                    !_isProcessing &&
                                    _hasGuestDetails &&
                                    entryAmount > 0 &&
                                    totalDue > 0;

                                return Container(
                                  margin: EdgeInsets.only(bottom: 10.h),
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 10.h,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "Payment ${index + 1}",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: isTablet ? 8.sp : 12.sp,
                                              color: const Color(0xFF000000),
                                            ),
                                          ),

                                          Row(
                                            children: [
                                              if (payment["paymentMethod"] !=
                                                      null &&
                                                  payment["isLocked"] != true)
                                                GestureDetector(
                                                  onTap: () {
                                                    setState(() {
                                                      payment["paymentMethod"] =
                                                          null;
                                                      payment["otaPaymentType"] =
                                                          null;
                                                      payment["selectedBankAccount"] =
                                                          null;
                                                      payment["selectedAccountId"] =
                                                          null;
                                                    });
                                                  },
                                                  child: Icon(
                                                    Icons.clear,
                                                    size: isTablet
                                                        ? 10.sp
                                                        : 18.sp,
                                                    color: Colors.red,
                                                    weight: 900,
                                                  ),
                                                ),

                                              SizedBox(width: 8.w),
                                              if (paymentEntries.length > 1 &&
                                                  payment["isLocked"] != true)
                                                GestureDetector(
                                                  onTap: () {
                                                    setState(() {
                                                      paymentEntries.removeAt(
                                                        index,
                                                      );
                                                    });
                                                  },
                                                  child: Image.asset(
                                                    'assets/images/resclose.png',
                                                    width: isTablet
                                                        ? 12.w
                                                        : 18.w,
                                                    height: isTablet
                                                        ? 12.h
                                                        : 18.h,
                                                    fit: BoxFit.contain,
                                                    color: Colors.black,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),

                                      SizedBox(height: 8.h),
                                      buildHypenLabeledField(
                                        "Amount",
                                        "--Enter Amount--",
                                        hintImagePath:
                                            'assets/images/first_name.png',
                                        controller: payment["amountController"],
                                        labelColor: const Color(0xff3A3C43),
                                        keyboardType: TextInputType.number,
                                        readOnly: payment["isLocked"] == true,
                                        hintColor: const Color(0xff6F7176),
                                        labelFontWeight: FontWeight.w600,
                                        inputFormatters: [
                                          FilteringTextInputFormatter.allow(
                                            RegExp(r'^\d*\.?\d{0,2}'),
                                          ),
                                        ],
                                        onChanged: (value) {
                                          setState(() {
                                            final amount = double.tryParse(
                                              value,
                                            );
                                            final totalDue =
                                                _currentGrandTotal -
                                                paymentEntries
                                                    .where((p) => p != payment)
                                                    .fold<double>(
                                                      0.0,
                                                      (sum, p) =>
                                                          sum +
                                                          (double.tryParse(
                                                                p["amountController"]
                                                                    .text,
                                                              ) ??
                                                              0.0),
                                                    );

                                            if (amount != null &&
                                                amount > totalDue) {
                                              final controller =
                                                  payment["amountController"]
                                                      as TextEditingController;
                                              controller.text = totalDue
                                                  .toStringAsFixed(2);
                                              controller.selection =
                                                  TextSelection.fromPosition(
                                                    TextPosition(
                                                      offset: controller
                                                          .text
                                                          .length,
                                                    ),
                                                  );
                                              ToastService.showError(
                                                context,
                                                "Amount cannot be more than total due.",
                                              );
                                            }
                                          });
                                        },
                                      ),
                                      SizedBox(height: 6.h),
                                      Consumer<PaymentMethodProvider>(
                                        builder: (context, paymentMethodProvider, _) {
                                          final paymentMethods =
                                              paymentMethodProvider
                                                  .activePaymentMethods;

                                          final paymentMethodItems =
                                              paymentMethods
                                                  .map((method) => method.name)
                                                  .toList();

                                          return buildDirectWalkInDropdown(
                                            label: "Payment Method",
                                            value: payment["paymentMethod"],
                                            items: paymentMethodItems,
                                            onChanged: (v) {
                                              setState(() {
                                                payment["paymentMethod"] = v;
                                                if (!_requiresBankAccount(v)) {
                                                  payment["selectedBankAccount"] =
                                                      null;
                                                  payment["selectedAccountId"] =
                                                      null;
                                                }
                                              });
                                            },
                                            enabled:
                                                payment["isLocked"] != true,
                                            iconPath:
                                                'assets/images/reservation_payment.png',
                                            labelFontSize: isTablet
                                                ? 8.sp
                                                : 12.5.sp,
                                            arrowIconSize: isTablet
                                                ? 8.sp
                                                : 20.sp,
                                            labelFontWeight: FontWeight.w600,
                                          );
                                        },
                                      ),

                                      // if (payment["paymentMethod"] ==
                                      //     "OTA") ...[
                                      //   SizedBox(height: 8.h),
                                      //   buildDirectWalkInDropdown(
                                      //     label: "OTA Payment",
                                      //     value: payment["otaPaymentType"],
                                      //     items: const [
                                      //       'Prepaid with OTA',
                                      //       'Cash',
                                      //       'Card',
                                      //       'POS - Indian Bank',
                                      //       'UPI',
                                      //     ],
                                      //     onChanged: (v) {
                                      //       setState(() {
                                      //         payment["otaPaymentType"] = v;
                                      //
                                      //         if (v == "Prepaid with OTA") {
                                      //           _payableAtProperty = 0.0;
                                      //           _payableAtPropertyController
                                      //                   .text =
                                      //               '';
                                      //           _payableAtPropertyLocked =
                                      //               false;
                                      //         } else {}
                                      //       });
                                      //     },
                                      //     enabled: payment["isLocked"] != true,
                                      //     iconPath:
                                      //         'assets/images/reservation_payment.png',
                                      //     labelFontSize: isTablet
                                      //         ? 8.sp
                                      //         : 12.5.sp,
                                      //     arrowIconSize: isTablet
                                      //         ? 8.sp
                                      //         : 20.sp,
                                      //     labelFontWeight: FontWeight.w600,
                                      //   ),
                                      // ],
                                      // if (payment["isLocked"] != true &&
                                      //     payment["amountController"].text.isNotEmpty &&
                                      //     (payment["paymentMethod"] == "Card" ||
                                      //         payment["paymentMethod"] == "UPI")) ...[
                                      //   Padding(
                                      //     padding: EdgeInsets.only(top: 5.h),
                                      //     child: GestureDetector(
                                      //       onTap: () async {
                                      //         final amtText = (payment["amountController"] as TextEditingController).text.trim();
                                      //         final parsed = double.tryParse(
                                      //           amtText.replaceAll(',', ''),
                                      //         );
                                      //         if (parsed == null ||
                                      //             parsed <= 0) {
                                      //           ScaffoldMessenger.of(
                                      //             context,
                                      //           ).showSnackBar(
                                      //             const SnackBar(
                                      //               content: Text(
                                      //                 'Please enter a valid amount',
                                      //               ),
                                      //               backgroundColor: Colors.red,
                                      //             ),
                                      //           );
                                      //           return;
                                      //         }
                                      //         final amountInPaise =
                                      //             (parsed * 100).round();
                                      //         // final amountInPaise = 100;
                                      //         final razorpayOrderProvider =
                                      //             Provider.of<
                                      //               CreateRazorpayOrderId
                                      //             >(context, listen: false);
                                      //         final created =
                                      //             await razorpayOrderProvider
                                      //                 .createRazorpayOrderId(
                                      //                   amountInPaise,
                                      //                 );
                                      //
                                      //         if (!created) {
                                      //           final err =
                                      //               razorpayOrderProvider
                                      //                   .error ??
                                      //               'Failed to create order';
                                      //           debugPrint(
                                      //             "CreateOrder failed: $err",
                                      //           );
                                      //           ScaffoldMessenger.of(
                                      //             context,
                                      //           ).showSnackBar(
                                      //             SnackBar(
                                      //               content: Text(err),
                                      //               backgroundColor: Colors.red,
                                      //             ),
                                      //           );
                                      //           return;
                                      //         }
                                      //         final orderId =
                                      //             razorpayOrderProvider.orderId;
                                      //         debugPrint(
                                      //           "CreateOrder succeeded: orderId=$orderId",
                                      //         );
                                      //         _showPaymentChoiceSheet(
                                      //           amountInPaise: amountInPaise,
                                      //           payEntryIndex: index,
                                      //           orderId: orderId,
                                      //         );
                                      //       },
                                      //       child: Container(
                                      //         height: 28.h,
                                      //         width: 85.w,
                                      //         padding: EdgeInsets.symmetric(
                                      //           horizontal: 6.w,
                                      //         ),
                                      //         decoration: BoxDecoration(
                                      //           color: const Color(0xFFFF7766),
                                      //           borderRadius:
                                      //               BorderRadius.circular(8.r),
                                      //         ),
                                      //         child: Row(
                                      //           mainAxisSize: MainAxisSize.min,
                                      //           children: [
                                      //             Image.asset(
                                      //               'assets/images/pointer.png',
                                      //               width: 14.w,
                                      //             ),
                                      //             SizedBox(width: 4.w),
                                      //             Text(
                                      //               "Pay Now",
                                      //               style: TextStyle(
                                      //                 color: Colors.white,
                                      //                 fontWeight:
                                      //                     FontWeight.w600,
                                      //                 fontSize: isTablet
                                      //                     ? 8.sp
                                      //                     : 11.sp,
                                      //               ),
                                      //             ),
                                      //           ],
                                      //         ),
                                      //       ),
                                      //     ),
                                      //   ),
                                      // ],
                                      // SizedBox(height: 10.h),
                                      SizedBox(height: 6.h),
                                      Consumer<AccountsListProvider>(
                                        builder: (context, provider, _) {
                                          final activeAccounts = provider
                                              .accounts
                                              .where(
                                                (account) =>
                                                    account.status == true,
                                              )
                                              .toList();
                                          final accounts = provider.accounts;
                                          final currentEntry =
                                              paymentEntries[index];
                                          final selectedBankAccount =
                                              currentEntry["selectedBankAccount"];
                                          final selectedAccountId =
                                              currentEntry["selectedAccountId"];
                                          final shouldShowBankAccount =
                                              _requiresBankAccount(
                                                currentEntry["paymentMethod"],
                                              );
                                          if (!shouldShowBankAccount) {
                                            return SizedBox.shrink();
                                          }
                                          return buildDropdownWithIconSearch<
                                            AccountModel
                                          >(
                                            label: "Bank Account",
                                            hint: "Select Bank Account",
                                            isSearchable: true,
                                            searchHint:
                                                "Search by name or account...",
                                            value: selectedBankAccount,
                                            iconPath:
                                                'assets/images/department.png',
                                            items: activeAccounts,
                                            isRequired: false,
                                            getItemLabel: (acc) {
                                              final nick = acc.bankNickName
                                                  ?.trim();
                                              return nick == null ||
                                                      nick.isEmpty
                                                  ? acc.bankAccountNo
                                                  : "${acc.bankAccountNo} ($nick)";
                                            },
                                            onChanged: (acc) {
                                              setState(() {
                                                currentEntry["selectedBankAccount"] =
                                                    acc;
                                                currentEntry["selectedAccountId"] =
                                                    acc?.accountId;
                                              });
                                            },
                                            showField: _showBankAccountIdField,
                                            onTapToggle: () {
                                              setState(() {
                                                _showBankAccountIdField =
                                                    !_showBankAccountIdField;
                                              });
                                            },
                                            searchController:
                                                _bankSearchController,
                                            externalFocusNode:
                                                _bankSearchFocusNode,
                                          );
                                        },
                                      ),

                                      buildHypenLabeledField(
                                        "Reference No",
                                        "--Enter Reference No--",
                                        hintImagePath:
                                            'assets/images/reservation_payment.png',
                                        controller: payment["refController"],
                                        readOnly: payment["isLocked"] == true,
                                        labelColor: const Color(0xff3A3C43),
                                        hintColor: const Color(0xff6F7176),
                                        labelFontWeight: FontWeight.w600,
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ),
                            SizedBox(height: 4.h),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (availabilityProvider.isLoading)
                    Positioned.fill(
                      child: AbsorbPointer(
                        absorbing: true,
                        child: Container(
                          color: Colors.black26,
                          child: Center(
                            child: SizedBox(
                              width: 48.w,
                              height: 48.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 3.0,
                              ),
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
    );
  }

  void _showSignaturePreview(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          insetPadding: EdgeInsets.all(20.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              color: Colors.white,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Signature Preview",
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 15.h),
                Image.memory(
                  _customerSignatureBytes!,
                  width: double.infinity,
                  height: 200.h,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: 15.h),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      "Close",
                      style: TextStyle(
                        color: Color(0xff475CB2),
                        fontSize: 14.sp,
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

  Future<bool> _handleWillPop() async {
    bool hasPayments = false;
    for (final entry in paymentEntries) {
      final bool locked = entry["isLocked"] == true;
      final TextEditingController? ctrl =
          entry["amountController"] as TextEditingController?;
      final String text = ctrl?.text ?? '';
      final double amount =
          double.tryParse(text.replaceAll(',', '').trim()) ?? 0.0;
      if (locked || amount > 0) {
        hasPayments = true;
        break;
      }
    }

    if (!hasPayments) {
      return true;
    }

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final bool isTablet = ScreenUtil().screenWidth > 600;
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          backgroundColor: Colors.white,
          title: Text(
            'Discard payment?',
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 16.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            "You have entered or received payments on this booking. If you go back now, these payment entries will be discarded.",
            style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: Text(
                'Discard',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF75985E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                elevation: 0,
              ),
              child: Text(
                'Stay',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );

    return result == true;
  }

  Widget _buildSummaryRow(String label, String value, bool isTablet) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF6B7280),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF111827),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(
    String label,
    double amount,
    bool isTablet, {
    bool isDiscount = false,
    bool isBold = false,
  }) {
    final displayLabel = label.length > 18
        ? '${label.substring(0, 18)}...'
        : label;
    return Padding(
      padding: EdgeInsets.only(bottom: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            displayLabel,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
              color: isDiscount
                  ? const Color(0xFF75985E)
                  : const Color(0xFF6B7280),
            ),
          ),
          Text(
            isDiscount
                ? "+₹${amount.toStringAsFixed(2)}"
                : "₹${amount.toStringAsFixed(2)}",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 13.sp,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
              color: isDiscount
                  ? const Color(0xFF75985E)
                  : const Color(0xFF111827),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow2(
    String label,
    double amount,
    bool isTablet, {
    bool isDiscount = false,
    bool isBold = false,
  }) {
    final displayLabel = label.length > 18
        ? '${label.substring(0, 18)}...'
        : label;
    return Padding(
      padding: EdgeInsets.only(bottom: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            displayLabel,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
              color: isDiscount ? Colors.red : const Color(0xFF6B7280),
            ),
          ),
          Text(
            isDiscount
                ? "-₹${amount.toStringAsFixed(2)}"
                : "₹${amount.toStringAsFixed(2)}",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 13.sp,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
              color: isDiscount ? Colors.red : const Color(0xFF111827),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _fetchTravelAgents() async {
    try {
      final travelAgentProvider = Provider.of<TravelAgentProvider>(
        context,
        listen: false,
      );
      await travelAgentProvider.fetchTravelAgents(statusType: "active");
    } catch (e) {
      debugPrint('Error fetching travel agents: $e');
    }
  }

  Future<void> openSelectedFile() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.rear,
    );
    if (image != null) {
      setState(() {
        final file = File(image.path);
        _selectedFiles = [
          PlatformFile(
            name: image.name,
            path: image.path,
            size: file.lengthSync(),
            bytes: file.readAsBytesSync(),
          ),
        ];
      });
    }
  }

  void _startQrPolling({required String qrId, required int payEntryIndex}) {
    _stopQrPolling();
    _currentQrId = qrId;
    _qrPollingAttempts = 0;
    _isPollingInProgress = false;

    debugPrint(
      '[QR Poll] start qrId=$qrId interval=${_qrPollingInterval.inSeconds}s maxAttempts=$_qrMaxPollingAttempts',
    );

    _qrPollingTimer = Timer.periodic(_qrPollingInterval, (timer) async {
      if (_isPollingInProgress) {
        debugPrint(
          '[QR Poll] skipping attempt because previous poll still running',
        );
        return;
      }
      _isPollingInProgress = true;

      _qrPollingAttempts++;
      debugPrint('[QR Poll] attempt #$_qrPollingAttempts for qrId=$qrId');

      try {
        final statusProvider = Provider.of<GetPaymentStatusProvider>(
          context,
          listen: false,
        );
        final ok = await statusProvider.fetchPaymentStatus(qrCodeId: qrId);
        debugPrint('[QR Poll] fetchPaymentStatus returned ok=$ok');

        if (ok && statusProvider.paymentStatus != null) {
          final rawStatus = statusProvider.paymentStatus!.status ?? '';
          final paidAt = statusProvider.paymentStatus!.paidAt;
          debugPrint(
            '[QR Poll] paymentStatus: status="$rawStatus" paidAt="$paidAt"',
          );

          final statusLower = rawStatus.toLowerCase();
          final paid =
              statusLower.contains('paid') ||
              statusLower.contains('success') ||
              statusLower.contains('captured') ||
              statusLower.contains('completed');

          if (paid) {
            debugPrint(
              '[QR Poll] PAYMENT DETECTED for qrId=$qrId (attempt=$_qrPollingAttempts)',
            );

            final entry = paymentEntries.asMap().containsKey(payEntryIndex)
                ? paymentEntries[payEntryIndex]
                : null;
            if (entry != null) {
              final refController =
                  entry["refController"] as TextEditingController?;
              if (refController != null) {
                refController.text = qrId;
                debugPrint(
                  '[QR Poll] set refController for entry $payEntryIndex to "${refController.text}"',
                );
              }
              entry["paymentMethod"] ??= entry["paymentMethod"];
              entry["isLocked"] = true;
            }

            if (mounted && _isQrDialogOpen) {
              try {
                final didPop = Navigator.of(
                  context,
                  rootNavigator: true,
                ).canPop();
                debugPrint(
                  '[QR Poll] rootNavigator.canPop() = $didPop; attempting pop() for expiry',
                );
                Navigator.of(context, rootNavigator: true).pop();
                debugPrint(
                  '[QR Poll] Navigator.pop() called for expiry qrId=$qrId',
                );
              } catch (e) {
                debugPrint('[QR Poll] Navigator.pop() failed on expiry: $e');
                try {
                  Navigator.of(context).pop();
                  debugPrint(
                    '[QR Poll] fallback Navigator.pop() called for expiry qrId=$qrId',
                  );
                } catch (e2) {
                  debugPrint(
                    '[QR Poll] fallback Navigator.pop() failed on expiry: $e2',
                  );
                }
              }
            } else {
              debugPrint('[QR Poll] dialog not open at expiry; skipping pop');
            }

            try {
              await _removePendingQrIdAndPersist(payEntryIndex);
              debugPrint(
                '[QR Poll] removed persisted entry for payIndex=$payEntryIndex',
              );
            } catch (e) {
              debugPrint('[QR Poll] failed removing persisted entry: $e');
            }
            _stopQrPolling();

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Payment received (QR).'),
                  backgroundColor: Colors.green,
                ),
              );
            }
            _isPollingInProgress = false;
            return;
          }
        }
      } catch (e) {
        debugPrint('[QR Poll] exception during poll: $e');
      } finally {
        _isPollingInProgress = false;
      }

      if (_qrPollingAttempts >= _qrMaxPollingAttempts) {
        debugPrint(
          '[QR Poll] reached max attempts ($_qrPollingAttempts) for qrId=$qrId => expiring',
        );

        if (mounted) {
          try {
            final didPop = Navigator.of(context, rootNavigator: true).canPop();
            debugPrint(
              '[QR Poll] rootNavigator.canPop() = $didPop; attempting pop() for expiry',
            );
            Navigator.of(context, rootNavigator: true).pop();
            debugPrint(
              '[QR Poll] Navigator.pop() called for expiry qrId=$qrId',
            );
          } catch (e) {
            debugPrint('[QR Poll] Navigator.pop() failed on expiry: $e');
            try {
              Navigator.of(context).pop();
              debugPrint(
                '[QR Poll] fallback Navigator.pop() called for expiry qrId=$qrId',
              );
            } catch (e2) {
              debugPrint(
                '[QR Poll] fallback Navigator.pop() failed on expiry: $e2',
              );
            }
          }
        } else {
          debugPrint('[QR Poll] widget not mounted at expiry; skipping pop');
        }

        _stopQrPolling();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('QR expired or payment not received.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    });
  }

  Future<void> _savePendingQrIdsToSecureStorage() async {
    try {
      final jsonMap = _activeQrIds.map((k, v) => MapEntry(k.toString(), v));
      final encoded = jsonEncode(jsonMap);
      await _secureStorage.write(key: _secureStoreKey, value: encoded);
      debugPrint('[Persist] saved ${_activeQrIds.length} pending qrIds');
    } catch (e) {
      debugPrint('[Persist] save failed: $e');
    }
  }

  Future<void> _loadPendingQrIdsFromSecureStorage() async {
    try {
      final raw = await _secureStorage.read(key: _secureStoreKey);
      if (raw == null || raw.isEmpty) {
        debugPrint('[Persist] no pending qrIds in secure storage');
        return;
      }
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _activeQrIds.clear();
      decoded.forEach((k, v) {
        final idx = int.tryParse(k);
        if (idx != null && v is String && v.isNotEmpty) {
          _activeQrIds[idx] = v;
        }
      });
      debugPrint('[Persist] loaded ${_activeQrIds.length} pending qrIds');
      if (_activeQrIds.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _recheckPendingQrStatuses();
        });
      }
    } catch (e) {
      debugPrint('[Persist] load failed: $e');
    }
  }

  Future<void> _recheckPendingQrStatuses() async {
    if (_activeQrIds.isEmpty) {
      debugPrint('[Recheck] no pending qrIds to check');
      return;
    }

    debugPrint('[Recheck] checking ${_activeQrIds.length} pending qrIds');

    final statusProvider = Provider.of<GetPaymentStatusProvider>(
      context,
      listen: false,
    );

    final entries = Map<int, String>.from(_activeQrIds);
    for (final kv in entries.entries) {
      final payIndex = kv.key;
      final qrId = kv.value;

      try {
        debugPrint('[Recheck] checking payIndex=$payIndex qrId=$qrId');
        final ok = await statusProvider.fetchPaymentStatus(qrCodeId: qrId);
        debugPrint('[Recheck] fetch returned ok=$ok for qrId=$qrId');

        if (ok && statusProvider.paymentStatus != null) {
          final status = (statusProvider.paymentStatus!.status ?? '')
              .toLowerCase();
          final paidAt = statusProvider.paymentStatus!.paidAt;
          final paid =
              status.contains('paid') ||
              status.contains('success') ||
              status.contains('captured') ||
              status.contains('completed');

          if (paid) {
            debugPrint(
              '[Recheck] payment detected for qrId=$qrId payIndex=$payIndex',
            );

            if (mounted) {
              final entry = paymentEntries.asMap().containsKey(payIndex)
                  ? paymentEntries[payIndex]
                  : null;
              if (entry != null) {
                final refController =
                    entry["refController"] as TextEditingController?;
                if (refController != null) {
                  refController.text = qrId ?? "";
                  debugPrint(
                    '[Recheck] set refController for entry $payIndex to "${refController.text}"',
                  );
                }
                entry["paymentMethod"] ??= entry["paymentMethod"];
                entry["isLocked"] = true;
                setState(() {});
              }
            }
            await _removePendingQrIdAndPersist(payIndex);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Payment received (QR).'),
                  backgroundColor: Colors.green,
                ),
              );
            }
          } else {
            debugPrint(
              '[Recheck] still not paid for qrId=$qrId status=$status',
            );
          }
        }
      } catch (e) {
        debugPrint('[Recheck] exception while rechecking qrId=$qrId : $e');
      }
    }
  }

  Future<void> _removePendingQrIdAndPersist(int payIndex) async {
    try {
      if (_activeQrIds.containsKey(payIndex)) {
        _activeQrIds.remove(payIndex);
        await _savePendingQrIdsToSecureStorage();
        debugPrint('[Persist] removed pending qrId for index $payIndex');
      }
    } catch (e) {
      debugPrint('[Persist] remove failed: $e');
    }
  }

  void _stopQrPolling() {
    debugPrint(
      '[QR Poll] stop called (currentQrId=$_currentQrId attempts=$_qrPollingAttempts)',
    );
    try {
      _qrPollingTimer?.cancel();
    } catch (e) {
      debugPrint('[QR Poll] error cancelling timer: $e');
    }
    _qrPollingTimer = null;
    _currentQrId = null;
    _qrPollingAttempts = 0;
    _isQrDialogOpen = false;
    _isPollingInProgress = false;
  }

  Widget _getFileIcon(PlatformFile file) {
    if (file.extension?.toLowerCase() == 'pdf') {
      return Image.asset(
        'assets/images/doc.png',
        width: 16.w,
        height: 16.h,
        fit: BoxFit.contain,
      );
    } else {
      return Image.asset(
        'assets/images/doc.png',
        width: 16.w,
        height: 16.h,
        fit: BoxFit.contain,
      );
    }
  }

  void _showFilePreview(PlatformFile file) {
    if (file.extension?.toLowerCase() == 'pdf') {
      _showPdfPreview(file);
    } else {
      _showImagePreview(file);
    }
  }

  void _showPdfPreview(PlatformFile file) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.grey[900],
          appBar: AppBar(
            backgroundColor: Colors.black,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(file.name, style: const TextStyle(color: Colors.white)),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.white),
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    _selectedFiles.remove(file);
                  });
                },
              ),
            ],
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.picture_as_pdf, size: 80.sp, color: Colors.red),
                SizedBox(height: 16.h),
                Text(
                  file.name,
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),
                Text(
                  'PDF Document',
                  style: TextStyle(fontSize: 14.sp, color: Colors.white70),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Size: ${(file.size / 1024).toStringAsFixed(2)} KB',
                  style: TextStyle(fontSize: 12.sp, color: Colors.white54),
                ),
                SizedBox(height: 24.h),
                ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('PDF: ${file.name}'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text('PDF File - Cannot Preview'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String getMimePrefix(PlatformFile file) {
    final extension = file.extension?.toLowerCase();

    if (extension == 'pdf') return "data:application/pdf;base64,";
    if (extension == 'jpg' || extension == 'jpeg') {
      return "data:image/jpeg;base64,";
    }
    if (extension == 'png') return "data:image/png;base64,";
    if (extension == 'doc') return "data:application/msword;base64,";
    if (extension == 'docx') {
      return "data:application/vnd.openxmlformats-officedocument.wordprocessingml.document;base64,";
    }

    return "data:application/octet-stream;base64,";
  }

  void _showImagePreview(PlatformFile file) {
    if (file.bytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Cannot preview ${file.name} - file data is missing'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.white),
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    _selectedFiles.remove(file);
                  });
                },
              ),
            ],
          ),
          body: Center(
            child: InteractiveViewer(
              panEnabled: true,
              minScale: 0.5,
              maxScale: 3.0,
              child: Image.memory(
                file.bytes!,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  debugPrint('Image loading error: $error');
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 50.sp,
                        color: Colors.white,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'Failed to load image',
                        style: TextStyle(fontSize: 16.sp, color: Colors.white),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Error: $error',
                        style: TextStyle(fontSize: 12.sp, color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onGuestFieldsChanged() {
    if (!mounted) return;

    final bool hasDetails = _hasGuestDetails;

    if (!hasDetails && _prevHasGuestDetails) {
      setState(() {
        final retained = <Map<String, dynamic>>[];
        for (var entry in paymentEntries) {
          if (entry["isLocked"] == true) {
            retained.add(entry);
          } else {
            try {
              (entry["amountController"] as TextEditingController?)?.dispose();
              (entry["refController"] as TextEditingController?)?.dispose();
            } catch (_) {}
          }
        }
        paymentEntries = retained.isNotEmpty
            ? retained
            : [
                {
                  "amountController": TextEditingController(),
                  "paymentMethod": null,
                  "refController": TextEditingController(),
                  "payableAtPropertyController": TextEditingController(),
                  "isLocked": false,
                },
              ];
      });
    } else {
      if (hasDetails) {
        setState(() {});
      }
    }

    _prevHasGuestDetails = hasDetails;
  }

  void _handleRazorpaySuccess(PaymentSuccessResponse response) async {
    if (_currentPayIndex != null) {
      _removePendingQrIdAndPersist(_currentPayIndex!).catchError((e) {
        debugPrint('[RazorpaySuccess] failed to remove persisted QR: $e');
      });
    }

    if (_currentPayIndex != null && _currentPayIndex! < paymentEntries.length) {
      final entry = paymentEntries[_currentPayIndex!];

      final refController = entry["refController"] as TextEditingController?;
      if (refController != null) {
        refController.text = response.paymentId ?? '';
      }

      entry["paymentMethod"] ??= entry["paymentMethod"];
      entry["isLocked"] = true;

      setState(() {});
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Payment successful — verifying...'),
        backgroundColor: Colors.green,
      ),
    );

    Future(() async {
      try {
        final model = RazorpayResponseModel(
          razorpayOrderId: response.orderId ?? '',
          razorpayPaymentId: response.paymentId ?? '',
          razorpaySignature: response.signature ?? '',
        );
        final razorpayProvider = Provider.of<RazorpayResponseProvider>(
          context,
          listen: false,
        );
        final success = await razorpayProvider.razorpayResponseProvider(model);
        if (!success) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(razorpayProvider.error ?? 'Verification failed'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Verification error: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        _razorpayOpen = false;
      }
    });

    _razorpayOpen = false;
  }

  void _handleRazorpayError(PaymentFailureResponse response) {
    debugPrint(
      "Razorpay Failure: code=${response.code}, message=${response.message}, data=${response.error}",
    );
    final message =
        'Payment failed: ${response.message ?? 'Unknown error'} (code ${response.code})';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
    _razorpayOpen = false;
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('External wallet selected: ${response.walletName}'),
      ),
    );
    _razorpayOpen = false;
  }

  void _openRazorpayCheckout({
    required String orderId,
    required int amountInPaise,
    required int payEntryIndex,
  }) {
    if (_razorpayOpen) return;
    _razorpayOpen = true;
    _currentPayIndex = payEntryIndex;
    FocusScope.of(context).unfocus();

    final contact = guestMobileController.text.trim();
    print("contact number is $contact");
    final namePrefill = guestNameController.text.trim().isNotEmpty
        ? guestNameController.text.trim()
        : 'Intellistay';
    final options = <String, dynamic>{
      'key': 'rzp_live_oh5EvAYNRPzxLQ',

      ///rzp_live_RvQFoaXebRu32O-hotel hariet
      'order_id': orderId,
      'amount': amountInPaise,
      'currency': 'INR',
      'name': 'Intellistay',

      /// 'Intellistay',
      'description': 'Booking Payment',
      'prefill': {
        'contact': contact,
        'email': guestEmailController.text.trim(),
        'name': namePrefill,
      },
      'notes': {
        'booking_type': selectedTab ?? 'Direct Walk-in',
        'branch':
            Provider.of<SelectedBranchProvider>(
              context,
              listen: false,
            ).selectedBranchId ??
            '',
      },
      'theme': {'color': '#75985E'},
    };
    try {
      debugPrint('Opening Razorpay with options: ${jsonEncode(options)}');
      _razorpay.open(options);
    } catch (e, st) {
      debugPrint('Error opening Razorpay: $e\n$st');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open payment gateway: $e'),
          backgroundColor: Colors.red,
        ),
      );
      _razorpayOpen = false;
    }
  }

  Future<void> _loadUserData() async {
    try {
      final user = await _secureStorage.read(key: 'userName') ?? "";
      setState(() {
        userName = user;
      });
    } catch (e) {
      setState(() {
        userName = "User";
      });
    }
  }

  void _updateRoomList() {
    if (_isModalOpen) return;
    final roomCount = int.tryParse(noOfRoomsController.text) ?? 0;
    if (roomCount < 1) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        if (roomCount > roomDetails.length) {
          for (int i = roomDetails.length; i < roomCount; i++) {
            roomDetails.add({
              "roomType": null,
              "roomNumber": null,
              "adultCount": 0,
              "childrenCount": 0,
            });
          }
        } else if (roomCount < roomDetails.length) {
          roomDetails.removeRange(roomCount, roomDetails.length);
        }
      });
    });
  }

  void _handleScanButtonTap() {
    if (selectedIdProof == null || selectedIdProof!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an ID Proof type first')),
      );
      return;
    }
    final bool scanOnlyAddress = !_isNameOrIdEmpty && _isAddressEmpty;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => IDCardScannerWidget(
          selectedIdProof: selectedIdProof,
          scanOnlyAddress: scanOnlyAddress,
          onScanComplete: (name, idNumber, address, dob, capturedImage) async {
            setState(() {
              if (name.isNotEmpty) guestNameController.text = name;
              if (idNumber.isNotEmpty) idNumberController.text = idNumber;
              if (address.isNotEmpty) notesController.text = address;
              if (dob.isNotEmpty) {
                _setDateFromString(dob);
              }
              if (capturedImage != null) {
                _selectedFiles.add(
                  PlatformFile(
                    name: capturedImage.name,
                    path: capturedImage.path,
                    size: File(capturedImage.path).lengthSync(),
                    bytes: File(capturedImage.path).readAsBytesSync(),
                  ),
                );
              }
            });
          },
          onClose: () => Navigator.pop(context),
        ),
      ),
    );
  }

  Widget buildTab(String title) {
    final bool isSelected = selectedTab == title;
    final bool isTablet = MediaQuery.of(context).size.width > 600;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          final now = DateTime.now();

          setState(() {
            selectedTab = title;

            if (title == "Reservation") {
              final checkIn = DateTime(
                now.year,
                now.month,
                now.day + 1,
                checkInTod.hour,
                checkInTod.minute,
              );

              final checkOut = DateTime(
                now.year,
                now.month,
                now.day + 2,
                checkOutTod.hour,
                checkOutTod.minute,
              );

              checkInDate = checkIn;
              checkOutDate = checkOut;

              _backendCheckInDate = checkIn;
              _backendCheckOutDate = checkOut;

              _userManuallyPickedTime = false;
            } else {
              final uiCheckIn = DateTime(
                now.year,
                now.month,
                now.day,
                checkInTod.hour,
                checkInTod.minute,
              );

              final uiCheckOut = DateTime(
                now.year,
                now.month,
                now.day + 1,
                checkOutTod.hour,
                checkOutTod.minute,
              );

              checkInDate = uiCheckIn;
              checkOutDate = uiCheckOut;

              _backendCheckInDate = DateTime.now();
              _backendCheckOutDate = uiCheckOut;

              _userManuallyPickedTime = false;
            }
          });

          _refreshAvailability();
        },
        child: Container(
          height: isTablet ? 22.h : 28.h,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF75985E) : Colors.transparent,
            borderRadius: BorderRadius.circular(6.r),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  void _showPaymentChoiceSheet({
    required int amountInPaise,
    required int payEntryIndex,
    required String? orderId,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.all(14.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        "Pay Now",
                        style: AppTextStyles.baseTextStyle().copyWith(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Image.asset(
                      'assets/images/close.png',
                      width: 22.w,
                      height: 22.h,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 5.h),
              InkWell(
                onTap: () {
                  Navigator.pop(ctx);
                  _createAndShowQr(
                    amountInPaise: amountInPaise,
                    payEntryIndex: payEntryIndex,
                  );
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 8.w),
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/images/qr.png',
                        width: 25.w,
                        height: 25.h,
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pay by QR (UPI Scan)',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13.sp,
                                color: Color(0xff000000),
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'Generate a one-time UPI QR for ₹${(amountInPaise / 100).toStringAsFixed(2)}',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 11.5.sp,
                                color: Color(0xff6E6E6E),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              InkWell(
                onTap: () {
                  Navigator.pop(ctx);
                  if (orderId != null && orderId.isNotEmpty) {
                    _openRazorpayCheckout(
                      orderId: orderId,
                      amountInPaise: amountInPaise,
                      payEntryIndex: payEntryIndex,
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Unable to open checkout (missing order id)',
                        ),
                      ),
                    );
                  }
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 8.w),
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/images/upi.png',
                        width: 25.w,
                        height: 25.h,
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Other options (UPI / Card / Wallet)',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13.sp,
                                color: Color(0xff000000),
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'Open Razorpay checkout',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 11.5.sp,
                                color: Color(0xff6E6E6E),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 8.h),
            ],
          ),
        );
      },
    );
  }

  Future<void> _createAndShowQr({
    required int amountInPaise,
    required int payEntryIndex,
  }) async {
    final provider = Provider.of<CreateRazorpayQrCodeProvider>(
      context,
      listen: false,
    );
    final name =
        'Intellistay - ${guestNameController.text.trim().isNotEmpty ? guestNameController.text.trim() : 'Guest'}';
    final ok = await provider.createQrCode(
      name: name,
      amountInPaise: amountInPaise,
    );
    if (!ok) {
      debugPrint('[Screen] createQrCode failed error=${provider.error}');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Failed to create QR')),
      );
      return;
    }

    final imageUrl = provider.imageUrl;
    final qrId = provider.qrId;

    debugPrint('[Screen] createQrCode OK qrId=$qrId imageUrl=$imageUrl');

    if (imageUrl == null || qrId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("QR created but image or id missing")),
      );
      return;
    }

    _currentQrId = qrId;
    _activeQrIds[payEntryIndex] = qrId;
    await _savePendingQrIdsToSecureStorage();
    debugPrint(
      '[Screen] persisted pending qrId for payIndex=$payEntryIndex qrId=$qrId',
    );

    _startQrPolling(qrId: qrId, payEntryIndex: payEntryIndex);
    _isQrDialogOpen = true;
    showDialog(
      context: context,
      useRootNavigator: true,
      barrierDismissible: true,
      builder: (_) {
        return Dialog(
          insetPadding: EdgeInsets.zero,
          backgroundColor: Colors.white,
          child: SizedBox(
            width: double.infinity,
            height: MediaQuery.of(context).size.height,
            child: RazorpayQrView(imageUrl: imageUrl),
          ),
        );
      },
    ).then((_) {
      debugPrint('[Screen] QR dialog closed by user (then). qrId=$qrId');
      _isQrDialogOpen = false;
    });
  }

  void _showAttachmentOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (BuildContext bc) {
        final bool isTablet = MediaQuery.of(context).size.width > 600;
        return SafeArea(
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
            child: Wrap(
              children: <Widget>[
                ListTile(
                  leading: Icon(
                    Icons.camera_alt,
                    color: const Color(0xFF75985E),
                    size: isTablet ? 18.sp : 24.sp,
                  ),
                  title: Text(
                    'Take Photo',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(context).pop();
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.photo_library,
                    color: const Color(0xFF75985E),
                    size: isTablet ? 18.sp : 24.sp,
                  ),
                  title: Text(
                    'Choose from Files',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(context).pop();
                    handleAttachDocument();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      debugPrint('Starting image picker with source: $source');

      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker
          .pickImage(
            source: source,
            maxWidth: 1024,
            maxHeight: 1024,
            imageQuality: 70,
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              debugPrint('Image picker timeout');
              return null;
            },
          );

      if (image != null) {
        debugPrint('Image selected: ${image.name}, path: ${image.path}');

        await _processAndAddImage(image);
      } else {
        debugPrint('No image selected or picker cancelled');
      }
    } catch (e, stackTrace) {
      debugPrint('Image picker error: $e');
      debugPrint('Stack trace: $stackTrace');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to ${source == ImageSource.camera ? 'capture photo' : 'pick image'}: ${e.toString()}',
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _processAndAddImage(XFile image) async {
    try {
      final file = File(image.path);
      if (!await file.exists()) {
        throw Exception('File does not exist at path: ${image.path}');
      }

      final fileSize = await file.length();
      debugPrint('File size: ${fileSize / 1024} KB');

      if (fileSize > 500 * 1024) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('File is too large. Maximum size is 500KB.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      final bytes = await file.readAsBytes();

      if (bytes.isEmpty) {
        throw Exception('File bytes are empty');
      }

      debugPrint('Successfully read ${bytes.length} bytes from image');

      if (mounted) {
        setState(() {
          _selectedFiles.add(
            PlatformFile(
              name: image.name,
              path: image.path,
              size: fileSize,
              bytes: bytes,
            ),
          );
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Photo added successfully'),
            backgroundColor: const Color(0xFF1FA155),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('Error processing image: $e');
      debugPrint('Processing stack trace: $stackTrace');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to process image: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _setDateFromString(String dateString) {
    try {
      DateTime? parsedDate;

      if (dateString.contains('/')) {
        final parts = dateString.split('/');
        if (parts.length == 3) {
          final day = int.tryParse(parts[0]);
          final month = int.tryParse(parts[1]);
          final year = int.tryParse(parts[2]);
          if (day != null && month != null && year != null) {
            parsedDate = DateTime(year, month, day);
          }
        }
      } else if (dateString.contains('-')) {
        final parts = dateString.split('-');
        if (parts.length == 3) {
          final day = int.tryParse(parts[0]);
          final month = int.tryParse(parts[1]);
          final year = int.tryParse(parts[2]);
          if (day != null && month != null && year != null) {
            parsedDate = DateTime(year, month, day);
          }
        }
      } else if (RegExp(r'\d{4}-\d{2}-\d{2}').hasMatch(dateString)) {
        parsedDate = DateTime.tryParse(dateString);
      }

      if (parsedDate != null) {
        setState(() {
          selectedDate = parsedDate;
          dateController.text =
              "${parsedDate!.year}-${parsedDate!.month.toString().padLeft(2, '0')}-${parsedDate.day.toString().padLeft(2, '0')}";
        });
      }
    } catch (e) {
      print('Error parsing date: $e');
    }
  }

  Future<void> handleAttachDocument() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
        allowMultiple: true,
      );

      if (result != null && result.files.isNotEmpty) {
        List<PlatformFile> validFiles = [];

        for (var file in result.files) {
          try {
            if (file.size > 500 * 1024) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'File ${file.name} is too large. Maximum size is 500KB.',
                  ),
                  backgroundColor: Colors.red,
                ),
              );
              continue;
            }

            if (file.path != null) {
              final fileData = File(file.path!);
              if (await fileData.exists()) {
                final bytes = await fileData.readAsBytes();
                validFiles.add(
                  PlatformFile(
                    name: file.name,
                    size: file.size,
                    bytes: bytes,
                    path: file.path,
                  ),
                );
                debugPrint('Successfully loaded file: ${file.name}');
              } else {
                debugPrint('File does not exist at path: ${file.path}');
              }
            } else {
              debugPrint('File path is null for: ${file.name}');
            }
          } catch (e) {
            debugPrint('Error processing file ${file.name}: $e');
          }
        }

        if (validFiles.isNotEmpty) {
          setState(() {
            _selectedFiles.addAll(validFiles);
          });
        }
      }
    } catch (e) {
      debugPrint('File picker error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to pick files: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Widget _buildSelectedItemsCard(
    Map<String, dynamic> selectedItems,
    Map<String, dynamic> room,
  ) {
    final addOns = (selectedItems["addOns"] as List?) ?? [];
    final services = (selectedItems["services"] as List?) ?? [];
    final hasPackage = selectedItems["package"] != null;
    final isTablet = ScreenUtil().screenWidth > 600;

    if (addOns.isEmpty && services.isEmpty && !hasPackage) {
      return GestureDetector(
        onTap: () async {
          final provider = Provider.of<CheckAvailablityBybranchProvider>(
            context,
            listen: false,
          );
          final selectedRoomType = room["roomType"];
          if (selectedRoomType == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Please select room type first."),
                backgroundColor: Colors.orange,
              ),
            );
            return;
          }
          final selectedType = provider.availabilityData?.availableCount
              .firstWhere(
                (e) => e.roomTypeName == selectedRoomType,
                orElse: () => AvailableByBranchRoomType(
                  roomTypeId: 0,
                  roomTypeName: '',
                  description: '',
                  adultCount: 0,
                  childCount: 0,
                  basePrice: 0.0,
                  discountDetails: [],
                  taxAmount: 0.0,
                  branchId: 0,
                  branchName: '',
                  squareFeet: '',
                  status: false,
                  totalAmount: 0.0,
                  totalAvailableRooms: 0,
                  roomDetails: [],
                  images: [],
                  taxDetails: [],
                  roomTypeAmenity: [],
                  addon: [],
                ),
              );
          final personCount =
              (room["adultCount"] ?? 0) + (room["childrenCount"] ?? 0);
          final result = await pushFast(
            context,
            SelectMoreScreen(
              previousSelection: selectedItems,
              addOnData: selectedType?.addon,
              personCount: personCount > 0 ? personCount : 1,
            ),
            ms: 100,
          );
          if (result != null) {
            setState(() {
              selectedItems
                ..clear()
                ..addAll(result);
            });
          }
        },
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF5F5),
            borderRadius: BorderRadius.circular(6.r),
          ),
          padding: EdgeInsets.symmetric(vertical: 8.h),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Select More",
                style: TextStyle(
                  color: const Color(0xFFEB5569),
                  fontWeight: FontWeight.w600,
                  fontSize: isTablet ? 8.sp : 13.sp,
                ),
              ),
              SizedBox(width: 4.w),
              Image.asset(
                'assets/images/addred.png',
                width: 16.w,
                height: 16.h,
                fit: BoxFit.contain,
              ),
            ],
          ),
        ),
      );
    }

    bool isExpanded = selectedItems["isExpanded"] ?? true;
    final items = [
      ...addOns,
      ...services,
      if (selectedItems["package"] != null) selectedItems["package"],
    ];

    return Column(
      children: [
        InkWell(
          onTap: () {
            setState(() {
              selectedItems["isExpanded"] = !isExpanded;
            });
          },
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 3.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 26.w,
                      height: 22.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8EFE8),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: isTablet ? 14.sp : 18.sp,
                        color: const Color(0xFF000000),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      "Selected Items - ${items.length.toString().padLeft(2, '0')}",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF000000),
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () async {
                    final provider =
                        Provider.of<CheckAvailablityBybranchProvider>(
                          context,
                          listen: false,
                        );
                    final selectedRoomTypeName = room["roomType"];
                    if (selectedRoomTypeName == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            "Please select room type and room first.",
                          ),
                          backgroundColor: Colors.orange,
                        ),
                      );
                      return;
                    }
                    final selectedType = provider
                        .availabilityData
                        ?.availableCount
                        .firstWhere(
                          (e) => e.roomTypeName == selectedRoomTypeName,
                          orElse: () => AvailableByBranchRoomType(
                            roomTypeId: 0,
                            roomTypeName: '',
                            description: '',
                            adultCount: 0,
                            childCount: 0,
                            basePrice: 0.0,
                            discountDetails: [],
                            taxAmount: 0.0,
                            branchId: 0,
                            branchName: '',
                            squareFeet: '',
                            status: false,
                            totalAmount: 0.0,
                            totalAvailableRooms: 0,
                            roomDetails: [],
                            images: [],
                            taxDetails: [],
                            roomTypeAmenity: [],
                            addon: [],
                          ),
                        );
                    final currentAdult = room["adultCount"] ?? 0;
                    final currentChild = room["childrenCount"] ?? 0;
                    final totalPersons =
                        (currentAdult as int) + (currentChild as int);
                    final previousPackageCount =
                        selectedItems["package"]?["personCount"] ?? 1;
                    final effectivePersonCount = totalPersons > 0
                        ? totalPersons
                        : previousPackageCount;
                    final result = await pushFast(
                      context,
                      SelectMoreScreen(
                        previousSelection: selectedItems,
                        addOnData: selectedType?.addon,
                        personCount: effectivePersonCount,
                      ),
                      ms: 100,
                    );
                    if (result != null) {
                      setState(() {
                        selectedItems
                          ..clear()
                          ..addAll(result);
                      });
                    }
                  },
                  child: Row(
                    children: [
                      Text(
                        "Select More",
                        style: TextStyle(
                          color: const Color(0xFFEB5569),
                          fontWeight: FontWeight.w600,
                          fontSize: isTablet ? 8.sp : 13.sp,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Image.asset(
                        'assets/images/addred.png',
                        width: isTablet ? 13.w : 16.w,
                        height: isTablet ? 13.h : 16.h,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (isExpanded)
          Padding(
            padding: EdgeInsets.only(left: 3.w, right: 3.w, bottom: 10.h),
            child: Column(
              children: items.map<Widget>((item) {
                final String title = item["title"] ?? "Unnamed Item";
                final String type = item["type"] ?? "Add-On";
                String subtitle =
                    item["description"] ??
                    (type == "Service"
                        ? (item["subtitle"] ?? "Additional service charge")
                        : (item["subtitle"] ?? "Additional add-on charge"));

                if (type == "Package") {
                  final int currentAdult = (room["adultCount"] ?? 0) as int;
                  final int currentChild = (room["childrenCount"] ?? 0) as int;
                  final int personsFromRoom = currentAdult + currentChild;
                  final int pkgPersonCount =
                      (item["personCount"] ??
                              (personsFromRoom > 0 ? personsFromRoom : 1))
                          as int;
                  subtitle = "Package charge $pkgPersonCount Persons";
                }

                double unitPrice = (item["price"] ?? 0.0).toDouble();
                double total = (item["totalPrice"] ?? 0.0).toDouble();
                int count = (item["count"] ?? 1) as int;

                if (type == "Package") {
                  final int packageId = (item["packageId"] ?? 0) as int;
                  final int currentAdult = (room["adultCount"] ?? 0) as int;
                  final int currentChild = (room["childrenCount"] ?? 0) as int;
                  final int personsFromRoom = currentAdult + currentChild;
                  final int pkgPersonCount =
                      (item["personCount"] ??
                              (personsFromRoom > 0 ? personsFromRoom : 1))
                          as int;
                  final matchedPackage = context
                      .read<TouristPackageProvider>()
                      .touristPackageList
                      .firstWhereOrNull((p) => p.packageId == packageId);

                  if (matchedPackage != null) {
                    unitPrice = matchedPackage.packagePricePerPerson;
                    final int persons = pkgPersonCount > 0 ? pkgPersonCount : 1;
                    final double packageBase = unitPrice * persons;
                    final double packageTax = matchedPackage.taxes.fold<double>(
                      0.0,
                      (sum, t) {
                        return sum +
                            ((matchedPackage.packagePricePerPerson *
                                    (t.taxPercentage / 100)) *
                                persons);
                      },
                    );
                    total = packageBase + packageTax;
                  } else {
                    unitPrice = (item["price"] ?? unitPrice).toDouble();
                    total = (item["totalPrice"] ?? total).toDouble();
                  }
                } else if (type == "Service") {
                  final matchedService = context
                      .read<GetAllServiceProvider>()
                      .serviceList
                      .firstWhereOrNull((s) => s.serviceName == title);
                  if (matchedService != null) {
                    final int cnt = (item["count"] ?? 1) as int;
                    unitPrice = matchedService.serviceCost;
                    final double serviceTax = matchedService.tax.fold<double>(
                      0.0,
                      (sum, t) {
                        final totalBase = unitPrice * cnt;

                        return sum + (totalBase * (t.taxPercentage / 100));
                      },
                    );
                    total = (unitPrice * cnt) + serviceTax;
                    count = cnt;
                  } else {
                    final int cnt = (item["count"] ?? 1) as int;
                    total = (item["totalPrice"] ?? (unitPrice * cnt))
                        .toDouble();
                  }
                } else {
                  final int cnt = (item["count"] ?? 1) as int;
                  total = (item["totalPrice"] ?? (unitPrice * cnt)).toDouble();
                  count = cnt;
                }

                return Container(
                  margin: EdgeInsets.only(top: 8.h),
                  padding: EdgeInsets.symmetric(
                    horizontal: 8.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: const Color(0xFFE8E8E8)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              type == "Service" ? "$count × $title" : title,
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF000000),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              subtitle,
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 11.sp,
                                color: const Color(0xFF70757A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            "₹${total.toStringAsFixed(0)}",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF00A651),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          if (type == "Service")
                            Text(
                              "₹${unitPrice.toStringAsFixed(0)} per service",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 11.sp,
                                color: const Color(0xFF70757A),
                              ),
                            )
                          else if (type == "Add-On")
                            Text(
                              "per add-on",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 11.sp,
                                color: const Color(0xFF70757A),
                              ),
                            )
                          else if (type == "Package")
                            Text(
                              "₹${unitPrice.toStringAsFixed(0)} per person",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 11.sp,
                                color: const Color(0xFF70757A),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(width: 8.w),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            if (type == "Add-On") {
                              (selectedItems["addOns"] as List).removeWhere(
                                (a) => a["title"] == title,
                              );
                            } else if (type == "Service") {
                              (selectedItems["services"] as List).removeWhere(
                                (a) => a["title"] == title,
                              );
                            } else if (type == "Package" &&
                                selectedItems["package"]?["title"] == title) {
                              selectedItems["package"] = null;
                            }
                            if ((selectedItems["addOns"] as List).isEmpty &&
                                (selectedItems["services"] as List?)?.isEmpty !=
                                    false &&
                                selectedItems["package"] == null) {
                              selectedItems.clear();
                            }
                          });
                        },
                        child: Container(
                          width: isTablet ? 20.w : 30.w,
                          height: isTablet ? 20.h : 30.h,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF1F2),
                            borderRadius: BorderRadius.circular(5.r),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(4.w),
                            child: Image.asset(
                              'assets/images/trash.png',
                              width: isTablet ? 10.w : 18.w,
                              height: isTablet ? 10.h : 18.h,
                              fit: BoxFit.contain,
                              color: const Color(0xffE13535),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  Future<String?> showRoomTypeBottomSheetUI(
    BuildContext context,
    String? currentSelection,
  ) async {
    final isTablet = ScreenUtil().screenWidth > 600;
    final provider = Provider.of<CheckAvailablityBybranchProvider>(
      context,
      listen: false,
    );
    final availableRoomTypes = (provider.availabilityData?.availableCount ?? [])
        .where((e) => e.status == true)
        .toList();

    if (availableRoomTypes.isEmpty) {
      ToastService.showError(context, "No available room types found.");
      return null;
    }

    return await showModalBottomSheet<String>(
      context: context,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(isTablet ? 18 : 24),
        ),
      ),
      builder: (ctx) {
        final isTablet = ScreenUtil().screenWidth > 600;
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 24.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(isTablet ? 18.r : 16.r),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/room.png',
                          height: isTablet ? 12.w : 22.w,
                          width: isTablet ? 12.w : 22.w,
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            'Select Room Type',
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 13.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: Icon(
                            Icons.close,
                            size: isTablet ? 10.sp : 20.sp,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),

                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: 500.h),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: availableRoomTypes.length,
                        separatorBuilder: (_, __) => SizedBox(height: 4.h),
                        itemBuilder: (context, index) {
                          final roomType = availableRoomTypes[index];
                          final isSelected =
                              roomType.roomTypeName == currentSelection;
                          final hasDiscount =
                              roomType.discountDetails.isNotEmpty;
                          final displayPrice = hasDiscount
                              ? (roomType.basePrice -
                                    roomType
                                        .discountDetails
                                        .first
                                        .discountAmount)
                              : roomType.basePrice;
                          final bool isDisabled =
                              roomType.totalAvailableRooms == 0;
                          return GestureDetector(
                            onTap: () {
                              int alreadySelectedCount = roomDetails
                                  .where(
                                    (element) =>
                                        element["roomType"] ==
                                        roomType.roomTypeName,
                                  )
                                  .length;

                              if (alreadySelectedCount >=
                                  (roomType.totalAvailableRooms ?? 0)) {
                                ToastService.showError(
                                  context,
                                  "All ${roomType.totalAvailableRooms} available units of ${roomType.roomTypeName} are already selected.",
                                );
                                return;
                              }

                              if (isDisabled) return;

                              Navigator.pop(context, roomType.roomTypeName);
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                vertical: 8.h,
                                horizontal: 14.w,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFE9F3E3)
                                    : isDisabled
                                    ? const Color(0xFFF2F2F2)
                                    : Colors.white,

                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF75985E)
                                      : Colors.transparent,
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF000000,
                                    ).withOpacity(0.05),
                                    blurRadius: 32,
                                    offset: const Offset(0, 0),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8.r),
                                    child: Image.asset(
                                      'assets/images/rooms.png',
                                      height: isTablet ? 35.w : 50.w,
                                      width: isTablet ? 35.w : 50.w,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  SizedBox(width: 14.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                      roomType.roomTypeName,
                                                      style: TextStyle(
                                                        fontSize: isTablet
                                                            ? 8.sp
                                                            : 12.sp,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: isDisabled
                                                            ? const Color(
                                                                0xFFB0B0B0,
                                                              )
                                                            : const Color(
                                                                0xFF3B3B3B,
                                                              ),
                                                      ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  SizedBox(width: 6.w),
                                                  Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          horizontal: 7.w,
                                                          vertical: 2.h,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: isDisabled
                                                          ? const Color(
                                                              0xFFBDBDBD,
                                                            )
                                                          : const Color(
                                                              0xFF75985E,
                                                            ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            10.r,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      roomType
                                                          .totalAvailableRooms
                                                          .toString(),
                                                      style: TextStyle(
                                                        fontSize: isTablet
                                                            ? 7.sp
                                                            : 10.sp,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                if (hasDiscount && !isVip)
                                                  Text(
                                                    "₹${roomType.basePrice.toStringAsFixed(0)}",
                                                    style: TextStyle(
                                                      fontSize: isTablet
                                                          ? 7.sp
                                                          : 10.sp,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      color: const Color(
                                                        0xFF9B9B9B,
                                                      ),
                                                      decoration: TextDecoration
                                                          .lineThrough,
                                                    ),
                                                  ),
                                                Text(
                                                  "₹${displayPrice.toStringAsFixed(0)}",
                                                  style: TextStyle(
                                                    fontSize: isTablet
                                                        ? 8.sp
                                                        : 14.sp,
                                                    fontWeight: FontWeight.w600,
                                                    color: isDisabled
                                                        ? const Color(
                                                            0xFFB0B0B0,
                                                          )
                                                        : const Color(
                                                            0xFF14BA6D,
                                                          ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 6.h),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                roomType.description ?? 'NA',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 10.sp,
                                                  color: const Color(
                                                    0xFF9B9B9B,
                                                  ),
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              hasDiscount
                                                  ? "Discounted Price"
                                                  : "Base Price",
                                              style: TextStyle(
                                                fontSize: isTablet
                                                    ? 8.sp
                                                    : 10.sp,
                                                fontWeight: FontWeight.w600,
                                                color: const Color(0xFF667085),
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
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: -50.h,
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Container(
                  width: isTablet ? 30.w : 45.w,
                  height: isTablet ? 30.h : 45.w,
                  decoration: const BoxDecoration(
                    color: Color(0xFF484640),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: isTablet ? 10.sp : 20.sp,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<String?> showRoomNumberBottomSheetUI(
    BuildContext context,
    String selectedRoomType,
  ) async {
    final provider = Provider.of<CheckAvailablityBybranchProvider>(
      context,
      listen: false,
    );
    final selectedType = provider.availabilityData?.availableCount.firstWhere(
      (e) => e.roomTypeName == selectedRoomType,
      orElse: () => AvailableByBranchRoomType(
        roomTypeId: 0,
        roomTypeName: '',
        description: '',
        adultCount: 0,
        childCount: 0,
        basePrice: 0.0,
        discountDetails: [],
        taxAmount: 0.0,
        branchId: 0,
        branchName: '',
        squareFeet: '',
        status: false,
        totalAmount: 0.0,
        totalAvailableRooms: 0,
        roomDetails: [],
        images: [],
        taxDetails: [],
        roomTypeAmenity: [],
        addon: [],
      ),
    );
    if (selectedType == null) {
      ToastService.showError(context, "Please select a room type first.");
      return null;
    }
    final usedRoomNumbers = roomDetails
        .map((r) => r["roomNumber"])
        .where((r) => r != null)
        .cast<String>()
        .toList();

    final availableRooms = selectedType.roomDetails.where((r) {
      final status = r.roomStatus.trim();
      return (status == "Clean") && !usedRoomNumbers.contains(r.roomNo);
    }).toList();

    if (availableRooms.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No rooms available for this type.")),
      );
      return null;
    }

    String? selectedRoom;
    return await showModalBottomSheet<String>(
      context: context,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final isTablet = ScreenUtil().screenWidth > 600;
        final screenHeight = MediaQuery.of(context).size.height;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                Container(
                  padding: EdgeInsets.fromLTRB(20.w, 7.h, 20.w, 35.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(isTablet ? 20.r : 24.r),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/room.png',
                              height: isTablet ? 12.w : 22.w,
                              width: isTablet ? 12.w : 22.w,
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Text(
                                'Select Room Number',
                                style: TextStyle(
                                  fontSize: isTablet ? 7.sp : 14.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF000000),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: Icon(
                                Icons.close,
                                color: Colors.black,
                                size: isTablet ? 8.sp : 22.sp,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: screenHeight * 0.6,
                          ),
                          child: SingleChildScrollView(
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: availableRooms.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 5,
                                    crossAxisSpacing: 8.w,
                                    mainAxisSpacing: 8.h,
                                    childAspectRatio: isTablet ? 3.5 : 2.2,
                                  ),
                              itemBuilder: (context, index) {
                                final room = availableRooms[index];
                                final isSelected = room.roomNo == selectedRoom;

                                return GestureDetector(
                                  onTap: () {
                                    setModalState(
                                      () => selectedRoom = room.roomNo,
                                    );
                                    Future.delayed(
                                      const Duration(milliseconds: 200),
                                      () {
                                        Navigator.pop(context, room.roomNo);
                                      },
                                    );
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFF34AA65)
                                          : const Color(0xFFFFFFFF),
                                      borderRadius: BorderRadius.circular(6.r),
                                      border: Border.all(
                                        color: isSelected
                                            ? const Color(0xFF34AA65)
                                            : const Color(0xFFEFEFEF),
                                        width: 1,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      room.roomNo,
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        fontWeight: FontWeight.w500,
                                        color: isSelected
                                            ? Colors.white
                                            : const Color(0xFF000000),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: -50.h,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      width: isTablet ? 30.w : 45.w,
                      height: isTablet ? 30.h : 45.w,
                      decoration: const BoxDecoration(
                        color: Color(0xFF484640),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.close,
                        color: Colors.white,
                        size: isTablet ? 10.sp : 20.sp,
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

  Widget _buildCounterRow({
    required String img,
    required Color iconColor,
    required String label,
    required int count,
    required VoidCallback onIncrease,
    required VoidCallback onDecrease,
    bool roomTypeSelected = false,
    int maxCount = 0,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final isDisabled = !roomTypeSelected;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      child: Row(
        children: [
          Image.asset(img, width: 16.w, height: 16.h),
          SizedBox(width: 6.w),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 13.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF3E3E3E),
              ),
            ),
          ),
          _buildCounterButton("-", onDecrease, isDisabled),
          SizedBox(width: 4.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 2.h),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF75985E)),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Text(
              count.toString().padLeft(0, '0'),
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 13.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(width: 4.w),
          _buildCounterButton(
            "+",
            onIncrease,
            isDisabled,
            atMax: count >= maxCount,
          ),
        ],
      ),
    );
  }

  Widget _buildCounterButton(
    String symbol,
    VoidCallback onTap,
    bool isDisabled, {
    bool atMax = false,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final effectiveDisabled = isDisabled || atMax;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: GestureDetector(
        onTap: effectiveDisabled ? null : onTap,
        child: Container(
          width: isTablet ? 30.w : 35.w,
          height: isTablet ? 20.h : 24.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(isTablet ? 3.r : 6.r),
            border: Border.all(
              color: effectiveDisabled
                  ? Colors.grey.shade300
                  : const Color(0xFFE2E8F0),
            ),
            color: effectiveDisabled
                ? Colors.grey.shade100
                : const Color(0xFFFAFBFE),
          ),
          alignment: Alignment.center,
          child: Text(
            symbol,
            style: TextStyle(
              fontSize: isTablet ? 10.sp : 16.sp,
              fontWeight: FontWeight.w500,
              color: effectiveDisabled ? Colors.grey : Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openCalendarDialog() async {
    final isTablet = ScreenUtil().screenWidth > 600;

    List<DateTime?> initialDates = [checkInDate, checkOutDate];

    bool locallyChangedTime = _userManuallyPickedTime;

    TimeOfDay localUiTime = checkInDate != null
        ? TimeOfDay(hour: checkInDate!.hour, minute: checkInDate!.minute)
        : (selectedTab == "Reservation"
              ? const TimeOfDay(hour: 14, minute: 0)
              : TimeOfDay.fromDateTime(DateTime.now()));

    TimeOfDay localToTime = checkOutDate != null
        ? TimeOfDay(hour: checkOutDate!.hour, minute: checkOutDate!.minute)
        : const TimeOfDay(hour: 12, minute: 0);

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) {
        List<DateTime?> selectedDates = List.from(initialDates);

        return Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: Material(
              color: Colors.white,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isTablet ? 300.w : 340.w),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 8.w,
                    vertical: 12.h,
                  ),
                  child: StatefulBuilder(
                    builder: (contextSB, setStateSB) {
                      final isTablet = ScreenUtil().screenWidth > 600;
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CalendarDatePicker2(
                            config: CalendarDatePicker2Config(
                              calendarType: CalendarDatePicker2Type.range,
                              selectedDayHighlightColor: const Color(
                                0xFF75985E,
                              ),
                              firstDate:
                                  // selectedTab == "Reservation"
                                  //     ? DateTime(
                                  //   DateTime.now().year,
                                  //   DateTime.now().month,
                                  //   DateTime.now().day,
                                  // ).add(const Duration(days: 1))
                                  //     :
                                  DateTime(
                                    DateTime.now().year,
                                    DateTime.now().month,
                                    DateTime.now().day,
                                  ),
                              lastDate: DateTime.now().add(
                                const Duration(days: 365),
                              ),
                            ),
                            value: selectedDates,
                            onValueChanged: (dates) => setStateSB(
                              () => selectedDates = List.from(dates),
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Container(
                            padding: EdgeInsets.symmetric(vertical: 10.h),
                            margin: EdgeInsets.symmetric(horizontal: 10.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEBFAF2),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                GestureDetector(
                                  onTap: () async {
                                    final picked = await showTimePicker(
                                      context: context,
                                      initialTime: localUiTime,
                                    );
                                    if (picked != null) {
                                      setStateSB(() {
                                        localUiTime = picked;
                                        locallyChangedTime = true;
                                      });
                                    }
                                  },
                                  child: Column(
                                    children: [
                                      Text(
                                        'From',
                                        style: TextStyle(
                                          fontSize: isTablet ? 7.sp : 11.sp,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      Text(
                                        localUiTime.format(context),
                                        style: TextStyle(
                                          fontSize: isTablet ? 9.sp : 14.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () async {
                                    final picked = await showTimePicker(
                                      context: context,
                                      initialTime: localToTime,
                                    );
                                    if (picked != null) {
                                      setStateSB(() {
                                        localToTime = picked;
                                        locallyChangedTime = true;
                                      });
                                    }
                                  },
                                  child: Column(
                                    children: [
                                      Text(
                                        'To',
                                        style: TextStyle(
                                          fontSize: isTablet ? 7.sp : 11.sp,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      Text(
                                        localToTime.format(context),
                                        style: TextStyle(
                                          fontSize: isTablet ? 9.sp : 14.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 15.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('CANCEL'),
                              ),
                              TextButton(
                                onPressed: () {
                                  if (selectedDates.isEmpty) return;
                                  DateTime? checkIn = selectedDates[0];
                                  DateTime? checkOut = selectedDates.length > 1
                                      ? selectedDates[1]
                                      : null;

                                  if (checkIn != null && checkOut != null) {
                                    final checkInDateOnly = DateTime(
                                      checkIn.year,
                                      checkIn.month,
                                      checkIn.day,
                                    );
                                    final checkOutDateOnly = DateTime(
                                      checkOut.year,
                                      checkOut.month,
                                      checkOut.day,
                                    );

                                    if (checkInDateOnly.isAtSameMomentAs(
                                      checkOutDateOnly,
                                    )) {
                                      ToastService.showError(
                                        context,
                                        "You cannot select check-in and check-out as same date",
                                      );
                                      return;
                                    }
                                  }

                                  if (selectedTab == "Reservation" &&
                                      checkIn != null &&
                                      checkOut != null &&
                                      checkOut.isBefore(checkIn)) {
                                    checkOut = checkIn.add(
                                      const Duration(days: 1),
                                    );
                                  }

                                  if (checkIn != null && checkOut == null) {
                                    checkOut = checkIn.add(
                                      const Duration(days: 1),
                                    );
                                  }

                                  if (checkIn != null) {
                                    final now = DateTime.now();

                                    final todayOnly = DateTime(
                                      now.year,
                                      now.month,
                                      now.day,
                                    );
                                    final selectedOnly = DateTime(
                                      checkIn.year,
                                      checkIn.month,
                                      checkIn.day,
                                    );

                                    final bool isToday = todayOnly
                                        .isAtSameMomentAs(selectedOnly);

                                    if (selectedTab == "Reservation" &&
                                        isToday) {
                                      checkIn = DateTime(
                                        checkIn.year,
                                        checkIn.month,
                                        checkIn.day,
                                        now.hour,
                                        now.minute,
                                      );
                                    } else {
                                      checkIn = DateTime(
                                        checkIn.year,
                                        checkIn.month,
                                        checkIn.day,
                                        localUiTime.hour,
                                        localUiTime.minute,
                                      );
                                    }
                                  }

                                  if (checkOut != null) {
                                    checkOut = DateTime(
                                      checkOut.year,
                                      checkOut.month,
                                      checkOut.day,
                                      localToTime.hour,
                                      localToTime.minute,
                                    );
                                  }

                                  Navigator.of(ctx).pop({
                                    'checkIn': checkIn,
                                    'checkOut': checkOut,
                                    'isManual': locallyChangedTime,
                                    'uiTime': localUiTime,
                                  });
                                },
                                child: const Text(
                                  'OK',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF75985E),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    if (result != null) {
      setState(() {
        _backendCheckInDate = result['checkIn'];
        _backendCheckOutDate = result['checkOut'];
        _userManuallyPickedTime = result['isManual'];
        _uiDisplayTime = result['uiTime'];

        final now = DateTime.now();

        final todayOnly = DateTime(now.year, now.month, now.day);
        final selectedOnly = DateTime(
          result['checkIn'].year,
          result['checkIn'].month,
          result['checkIn'].day,
        );

        final bool isToday = todayOnly.isAtSameMomentAs(selectedOnly);

        if (selectedTab == "Reservation" && isToday) {
          _backendCheckInDate = DateTime(
            result['checkIn'].year,
            result['checkIn'].month,
            result['checkIn'].day,
            now.hour,
            now.minute,
          );

          checkInDate = DateTime(
            result['checkIn'].year,
            result['checkIn'].month,
            result['checkIn'].day,
            checkInTod.hour,
            checkInTod.minute,
          );
        } else {
          _backendCheckInDate = result['checkIn'];
          checkInDate = result['checkIn'];
        }

        checkOutDate = _backendCheckOutDate;

        _prefilled = false;
        _clearRoomDetails();
      });

      if (_backendCheckInDate != null && _backendCheckOutDate != null) {
        _availabilityProvider.checkAvailabilityByBranch(
          _backendCheckInDate!,
          _backendCheckOutDate!,
          context: context,
        );
      }
    }
  }

  void _showFullScreenPhotoViewer(XFile file) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.white),
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    _selectedFiles.remove(file);
                  });
                },
              ),
            ],
          ),
          body: Center(
            child: InteractiveViewer(
              panEnabled: true,
              minScale: 0.5,
              maxScale: 3.0,
              child: Image.file(
                File(file.path),
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 50.sp,
                        color: Colors.white,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'Failed to load image',
                        style: TextStyle(fontSize: 16.sp, color: Colors.white),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class KeyboardAvoidingWrapper extends StatelessWidget {
  final Widget child;
  final bool enable;

  const KeyboardAvoidingWrapper({
    super.key,
    required this.child,
    this.enable = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!enable) return child;

    return SingleChildScrollView(
      reverse: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: child,
      ),
    );
  }
}
