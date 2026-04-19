// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
//
// import 'package:calendar_date_picker2/calendar_date_picker2.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
// import 'package:hms_backoffice/core/utils/constant.dart';
// import 'package:hms_backoffice/models/tax_calculation/tax_calculation_request_model.dart';
// import 'package:hms_backoffice/providers/account/account_list_provider.dart';
// import 'package:hms_backoffice/providers/payment_method/payment_method_provider.dart';
// import 'package:hms_backoffice/providers/tax_calculation_provider.dart';
// import 'package:hms_backoffice/providers/web_config/get_web_config_provider.dart';
// import 'package:hms_backoffice/views/expenses/addexpense_screen.dart';
// import 'package:hms_backoffice/views/new_reservation/signature.dart';
// import 'package:hms_backoffice/views/new_reservation/update_select_more_screen.dart';
// import 'package:hms_backoffice/views/razorpay/qr_payment_dialog.dart';
// import 'package:hms_backoffice/views/reservation_management/latest_reservation/new_checkin_list_screen.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:intl/intl.dart';
// import 'package:provider/provider.dart';
// import 'package:razorpay_flutter/razorpay_flutter.dart';
// import 'package:responsive_builder/responsive_builder.dart';
//
// import '../../../core/utils/helpers.dart';
// import '../../../models/booking/booking_model.dart';
// import '../../../models/booking/new_getall_booking_response_model.dart';
// import '../../../models/booking/new_update_booking_model.dart';
// import '../../../models/packages/package_model.dart';
// import '../../../models/razorpay/razorpay_response_model.dart';
// import '../../../models/service/service_model.dart';
// import '../../../models/stay_view/check_availablity_bybranch_model.dart';
// import '../../../providers/booking/new_getall_booking_provider.dart';
// import '../../../providers/booking/new_update_booking_provider.dart';
// import '../../../providers/branch/selected_branch_provider.dart';
// import '../../../providers/packages/package_provider.dart';
// import '../../../providers/razorpay/create_razorpay_orderid.dart';
// import '../../../providers/razorpay/create_razorpay_qr.dart';
// import '../../../providers/razorpay/razorpay_qr_details.dart';
// import '../../../providers/razorpay/razorpay_response.dart';
// import '../../../providers/service/service_provider.dart';
// import '../../../providers/stay_view/check_availablity_bybranch_provider.dart';
// import '../../../providers/travel_agent/travel_agent_provider.dart';
// import '../../../widgets/directwalk_in/directwalk_in_cards.dart';
// import '../../../widgets/directwalk_in/reusable_textfield.dart';
// import '../../../widgets/new_label_fields.dart';
// import '../../../widgets/scanner/id_proof_scanner_page.dart';
// import 'models/account/account_list_model.dart';
//
// class ReservationUpdatescreen extends StatefulWidget {
//   final NewBookingRoomMapItem booking;
//
//   const ReservationUpdatescreen({super.key, required this.booking});
//
//   @override
//   State<ReservationUpdatescreen> createState() =>
//       _ReservationUpdatescreenState();
// }
//
// class _ReservationUpdatescreenState extends State<ReservationUpdatescreen> {
//   DateTime? checkInDate;
//   DateTime? checkOutDate;
//   bool isChecked = false;
//   bool isVip = false;
//   bool _isModalOpen = false;
//   bool _didAutofill = false;
//   final FocusNode noOfRoomsFocusNode = FocusNode();
//   final TextEditingController noOfRoomsController = TextEditingController(
//     text: '01',
//   );
//   final FocusNode amountFocusNode = FocusNode();
//   final TextEditingController guestNameController = TextEditingController();
//   final TextEditingController guestMobileController = TextEditingController();
//   final TextEditingController guestEmailController = TextEditingController();
//   final TextEditingController idNumberController = TextEditingController();
//   final TextEditingController notesController = TextEditingController();
//   final TextEditingController discountAmountController =
//       TextEditingController();
//   final TextEditingController companyController = TextEditingController();
//   final TextEditingController refNoController = TextEditingController();
//   final TextEditingController gstController = TextEditingController();
//   final TextEditingController dateController = TextEditingController();
//   bool _prefilled = false;
//   bool _prefillPayments = false;
//   String? selectedAgent;
//   VoidCallback? _availabilityListener;
//   bool _razorpayOpen = false;
//   late CheckAvailablityBybranchProvider _availabilityProvider;
//   late Razorpay _razorpay;
//   int? _currentPayIndex;
//   String userName = "";
//   String? selectedDiscountType = 'Amount';
//   DateTime? selectedDate;
//   String selectedTab = "Direct Walk -In";
//   List<Map<String, dynamic>> roomDetails = [];
//   int adultCount = 0;
//   int childrenCount = 0;
//   String? selectedRoomType;
//   String? selectedIdProof;
//   String? selectedRoom;
//   bool isExpanded = false;
//   Map<String, bool> expandedRoomTypes = {};
//   double _currentGrandTotal = 0.0;
//   bool _isProcessing = false;
//   List<PlatformFile> _selectedFiles = [];
//   Timer? _qrPollingTimer;
//   int _qrPollingAttempts = 0;
//   final int _qrMaxPollingAttempts = 40;
//   final Duration _qrPollingInterval = const Duration(seconds: 3);
//   String? _currentQrId;
//   bool _isQrDialogOpen = false;
//   bool _isPollingInProgress = false;
//   final Map<int, String> _activeQrIds = {};
//   final String _secureStoreKey = 'pending_qr_ids_secure';
//   final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
//   final List<String> _idProof = [
//     'Aadhar Card',
//     'Passport',
//     'Driving Licence',
//     'Voter ID',
//     'Other',
//   ];
//   bool _showBankAccountIdField = false;
//   final TextEditingController _bankSearchController = TextEditingController();
//   final FocusNode _bankSearchFocusNode = FocusNode();
//   bool get _isAddressEmpty => notesController.text.trim().isEmpty;
//
//   bool get _isNameOrIdEmpty =>
//       guestNameController.text.trim().isEmpty ||
//       idNumberController.text.trim().isEmpty;
//   NewBookingRoomMapItem? prefilledBookingData;
//   Uint8List? _customerSignatureBytes;
//   List<Map<String, dynamic>> paymentEntries = [
//     {
//       "amountController": TextEditingController(),
//       "paymentMethod": null,
//       "refController": TextEditingController(),
//       "payableAtPropertyController": TextEditingController(),
//       "isLocked": false,
//       "isExisting": false,
//       "selectedBankAccount": null,
//       "selectedAccountId": null,
//     },
//   ];
//   DateTime? _backendCheckInDate;
//   DateTime? _backendCheckOutDate;
//
//   TimeOfDay checkInTod = const TimeOfDay(hour: 14, minute: 0);
//   TimeOfDay checkOutTod = const TimeOfDay(hour: 12, minute: 0);
//
//   bool _isAutofilling = false;
//   final TextEditingController _payableAtPropertyController =
//       TextEditingController();
//   double _payableAtProperty = 0.0;
//   bool get _hasGuestDetails =>
//       guestNameController.text.trim().isNotEmpty &&
//       guestMobileController.text.trim().isNotEmpty;
//   List<int> _documentIdsToDelete = [];
//   double _billTotal = 0.0;
//   double _grandTotal = 0.0;
//   final TextEditingController _grandTotalController = TextEditingController();
//   final FocusNode _grandTotalFocusNode = FocusNode();
//   final GlobalKey _grandTotalKey = GlobalKey();
//   bool? isotabooking;
//
//   @override
//   void initState() {
//     super.initState();
//     final webConfig = context
//         .read<GetWebConfigProvider>()
//         .webConfiguration
//         ?.config;
//
//     checkInTod = _parseTime(
//       webConfig?.checkInTime,
//       const TimeOfDay(hour: 14, minute: 0),
//     );
//
//     checkOutTod = _parseTime(
//       webConfig?.checkOutTime,
//       const TimeOfDay(hour: 12, minute: 0),
//     );
//
//     isotabooking = widget.booking.overAllBookingDetails?.isOtaBooking;
//     _razorpay = Razorpay();
//     _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleRazorpaySuccess);
//     _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleRazorpayError);
//     _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
//     isotabooking = widget.booking.overAllBookingDetails?.isOtaBooking;
//     _grandTotalFocusNode.addListener(() {
//       if (_grandTotalFocusNode.hasFocus) {
//         Future.delayed(const Duration(milliseconds: 300), () {
//           Scrollable.ensureVisible(
//             _grandTotalKey.currentContext!,
//             duration: const Duration(milliseconds: 300),
//             curve: Curves.easeInOut,
//           );
//         });
//       }
//     });
//     _loadUserData();
//     _loadPendingQrIdsFromSecureStorage();
//
//     guestNameController.addListener(_onGuestFieldsChanged);
//     guestMobileController.addListener(_onGuestFieldsChanged);
//
//     _isAutofilling = true;
//
//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       final accountsProvider = Provider.of<AccountsListProvider>(
//         context,
//         listen: false,
//       );
//
//       if (!accountsProvider.hasData && !accountsProvider.isLoading) {
//         await accountsProvider.fetchAccounts();
//       }
//       if (mounted) {
//         final paymentMethodProvider = context.read<PaymentMethodProvider>();
//         await paymentMethodProvider.fetchPaymentMethods(statusType: "active");
//       }
//       try {
//         final provider = Provider.of<CheckAvailablityBybranchProvider>(
//           context,
//           listen: false,
//         );
//         _availabilityProvider = provider;
//         _availabilityListener = () {
//           if (!mounted) return;
//           _recalculateTotals(_availabilityProvider);
//           _ensureRoomTypeMaxCountsFromAvailability();
//         };
//
//         provider.addListener(_availabilityListener!);
//       } catch (_) {}
//
//       if (!_didAutofill) {
//         _didAutofill = true;
//         await _autofillFromBooking(widget.booking);
//       }
//     });
//   }
//
//   TimeOfDay _parseTime(String? time, TimeOfDay fallback) {
//     if (time == null || time.isEmpty) return fallback;
//
//     try {
//       final parts = time.split(':');
//       if (parts.length < 2) return fallback;
//
//       final hour = int.parse(parts[0]);
//       final minute = int.parse(parts[1]);
//
//       return TimeOfDay(hour: hour, minute: minute);
//     } catch (_) {
//       return fallback;
//     }
//   }
//
//   @override
//   void dispose() {
//     _stopQrPolling();
//     try {
//       _razorpay.clear();
//     } catch (e) {}
//
//     try {
//       guestNameController.removeListener(_onGuestFieldsChanged);
//       guestMobileController.removeListener(_onGuestFieldsChanged);
//     } catch (_) {}
//
//     for (var room in roomDetails) {
//       final taxAmountControllers =
//           room["taxAmountControllers"] as List<TextEditingController>?;
//       if (taxAmountControllers != null) {
//         for (var controller in taxAmountControllers) {
//           controller.dispose();
//         }
//       }
//     }
//
//     try {
//       try {
//         for (var r in roomDetails) {
//           final ctrl = r["discountController"];
//           if (ctrl is TextEditingController) {
//             try {
//               ctrl.removeListener(() => _recalculateTotals());
//             } catch (_) {}
//             ctrl.dispose();
//           }
//         }
//       } catch (_) {}
//
//       try {
//         for (var entry in paymentEntries) {
//           final amt = entry["amountController"] as TextEditingController?;
//           final ref = entry["refController"] as TextEditingController?;
//           if (amt != null) {
//             try {
//               amt.removeListener(() => _recalculateTotals());
//             } catch (_) {}
//             amt.dispose();
//           }
//           ref?.dispose();
//         }
//       } catch (_) {}
//       _grandTotalFocusNode.dispose();
//       _payableAtPropertyController.dispose();
//       _grandTotalController.dispose();
//       noOfRoomsFocusNode.dispose();
//       amountFocusNode.dispose();
//       noOfRoomsController.dispose();
//       guestNameController.dispose();
//       guestMobileController.dispose();
//       guestEmailController.dispose();
//       idNumberController.dispose();
//       notesController.dispose();
//       discountAmountController.dispose();
//       companyController.dispose();
//       refNoController.dispose();
//       gstController.dispose();
//       dateController.dispose();
//
//       for (var room in roomDetails) {
//         final baseCtrl = room["basePriceController"] as TextEditingController?;
//         baseCtrl?.dispose();
//       }
//       for (var entry in paymentEntries) {
//         try {
//           final amt = entry["amountController"] as TextEditingController?;
//           final ref = entry["refController"] as TextEditingController?;
//           amt?.dispose();
//           ref?.dispose();
//         } catch (_) {}
//       }
//       _selectedFiles.clear();
//
//       debugPrint('[Screen] controllers & focus nodes disposed');
//     } catch (e) {
//       debugPrint('[Screen] dispose controllers error: $e');
//     }
//
//     for (var room in roomDetails) {
//       final controllers =
//           room["taxPercentageControllers"] as List<TextEditingController>?;
//       if (controllers != null) {
//         for (var controller in controllers) {
//           controller.dispose();
//         }
//       }
//     }
//     try {
//       if (_availabilityListener != null) {
//         _availabilityProvider.removeListener(_availabilityListener!);
//       }
//     } catch (_) {}
//
//     super.dispose();
//   }
//
//   bool _requiresBankAccount(String? method) {
//     return method == "POS - Indian Bank" || method == "Paytm";
//   }
//
//   T? _pickAllowed<T>(T? raw, List<T> allowed) =>
//       raw != null && allowed.contains(raw) ? raw : null;
//
//   void _ensureRoomTypeMaxCountsFromAvailability() {
//     try {
//       final prov = _availabilityProvider;
//       final list = prov.availabilityData?.availableCount ?? [];
//       if (list.isEmpty) return;
//
//       bool changed = false;
//       for (var r in roomDetails) {
//         final rtName = r["roomType"];
//         if (rtName == null) continue;
//         final matched = list.firstWhere(
//           (x) => x.roomTypeName == rtName,
//           orElse: () => AvailableByBranchRoomType(
//             roomTypeId: 0,
//             roomTypeName: '',
//             description: '',
//             adultCount: 0,
//             childCount: 0,
//             basePrice: 0.0,
//             discountDetails: [],
//             taxAmount: 0.0,
//             branchId: 0,
//             branchName: '',
//             squareFeet: '',
//             status: false,
//             totalAmount: 0.0,
//             totalAvailableRooms: 0,
//             roomDetails: [],
//             images: [],
//             taxDetails: [],
//             roomTypeAmenity: [],
//             addon: [],
//           ),
//         );
//         if (matched.roomTypeName.isNotEmpty) {
//           final int newMaxAdult = matched.adultCount;
//           final int newMaxChild = matched.childCount;
//           if ((r["maxAdultCount"] ?? 0) != newMaxAdult ||
//               (r["maxChildCount"] ?? 0) != newMaxChild) {
//             r["maxAdultCount"] = newMaxAdult;
//             r["maxChildCount"] = newMaxChild;
//             changed = true;
//           }
//         }
//       }
//       if (changed && mounted) setState(() {});
//     } catch (_) {}
//   }
//
//   Map<String, double> _computeRoomAmounts({
//     required Map<String, dynamic> room,
//     required int nights,
//   }) {
//     final basePriceCtrl = room["basePriceController"] as TextEditingController?;
//     double unit;
//     final int effectiveMultiplier = isotabooking == true ? 1 : nights;
//
//     if (basePriceCtrl != null && basePriceCtrl.text.isNotEmpty) {
//       unit =
//           double.tryParse(basePriceCtrl.text.replaceAll(',', '').trim()) ??
//           (room["bookingBasePrice"] ?? 0.0).toDouble();
//     } else {
//       unit = (room["bookingBasePrice"] ?? 0.0).toDouble();
//     }
//
//     debugPrint(
//       '[ComputeRoomAmounts] Room: ${room["roomType"]} - Unit Price: $unit',
//     );
//
//     final ctrl = room["discountController"];
//     double enteredDiscount = 0.0;
//     if (ctrl is TextEditingController) {
//       enteredDiscount =
//           double.tryParse(ctrl.text.replaceAll(',', '').trim()) ?? 0.0;
//     }
//     final double baseDiscount = (room["originalAdditionalDiscount"] ?? 0.0)
//         .toDouble();
//     final double totalDiscount =
//         baseDiscount +
//         (enteredDiscount > baseDiscount
//             ? (enteredDiscount - baseDiscount)
//             : 0.0);
//     final double appliedDiscount = (room["appliedDiscount"] ?? 0.0).toDouble();
//     final double extraDiscount = (enteredDiscount - appliedDiscount) > 0
//         ? (enteredDiscount - appliedDiscount)
//         : 0.0;
//     debugPrint(
//       '[ROOM CALC START] '
//       'room=${room["roomType"]} | '
//       'unit=$unit | '
//       'enteredDiscount=$enteredDiscount | '
//       'effectiveMultiplier=$effectiveMultiplier',
//     );
//
//     final double discountPerNight = effectiveMultiplier > 0
//         ? enteredDiscount / effectiveMultiplier
//         : enteredDiscount;
//     double unitAfterAdditional = isotabooking == true
//         ? unit
//         : (unit - discountPerNight);
//
//     if (unitAfterAdditional < 0) unitAfterAdditional = 0.0;
//
//     final double baseForNights = unitAfterAdditional * effectiveMultiplier;
//
//     final taxes = room["bookingTaxes"] as List<NewBookingTaxItem>? ?? [];
//     final List<String>? editablePercents =
//         room["editableTaxPercentages"] as List<String>?;
//     final List<String>? editableTaxAmounts =
//         room["editableTaxAmounts"] as List<String>?;
//
//     double taxAmount = 0.0;
//
//     final bool isExistingBooking = room["isRoomTypeLocked"] == true;
//
//     for (int i = 0; i < taxes.length; i++) {
//       if (editableTaxAmounts != null &&
//           i < editableTaxAmounts.length &&
//           editableTaxAmounts[i].isNotEmpty) {
//         final editedTaxAmount = double.tryParse(editableTaxAmounts[i]) ?? 0.0;
//         taxAmount += editedTaxAmount;
//
//         if (baseForNights > 0) {
//           final calculatedPercentage = (editedTaxAmount / baseForNights) * 100;
//           if (editablePercents != null && i < editablePercents.length) {
//             editablePercents[i] = calculatedPercentage.toStringAsFixed(2);
//           }
//         }
//       } else {
//         double pct;
//         if (isExistingBooking) {
//           pct = (editablePercents != null && i < editablePercents.length)
//               ? double.tryParse(editablePercents[i]) ?? taxes[i].taxPercentage
//               : taxes[i].taxPercentage;
//           taxAmount += (baseForNights * pct) / 100;
//         } else {
//           pct = (editablePercents != null && i < editablePercents.length)
//               ? double.tryParse(editablePercents[i]) ?? taxes[i].taxPercentage
//               : taxes[i].taxPercentage;
//           taxAmount += (baseForNights * pct) / 100;
//         }
//       }
//     }
//
//     return {
//       "unit": unit,
//       "additional": enteredDiscount,
//       "unitAfterAdditional": unitAfterAdditional,
//       "baseForNights": baseForNights,
//       "taxAmount": taxAmount,
//       "total": baseForNights + taxAmount,
//     };
//   }
//
//   bool _shouldShowPayableAtProperty() {
//     return isotabooking == true;
//   }
//
//   void _recalculateTotals([CheckAvailablityBybranchProvider? provider]) {
//     final prov =
//         provider ??
//         Provider.of<CheckAvailablityBybranchProvider>(context, listen: false);
//
//     if (checkInDate == null || checkOutDate == null) {
//       setState(() {
//         _currentGrandTotal = 0.0;
//         _grandTotalController.text = "0.00";
//         _grandTotal = 0.0;
//         _billTotal = 0.0;
//       });
//       return;
//     }
//
//     final nights = calculateCorrectNights(checkInDate!, checkOutDate!);
//     double roomsBaseTotal = 0.0;
//     double roomTaxTotal = 0.0;
//     double addonsTotal = 0.0;
//     double servicesTotal = 0.0;
//     double packagesTotal = 0.0;
//     double addonsBaseTotal = 0.0;
//     double servicesBaseTotal = 0.0;
//     double packagesBaseTotal = 0.0;
//
//     for (var room in roomDetails) {
//       if (room["roomType"] == null) continue;
//
//       // Get current room amounts
//       final amounts = _computeRoomAmounts(room: room, nights: nights);
//
//       roomsBaseTotal += amounts["baseForNights"] ?? 0.0;
//       roomTaxTotal += amounts["taxAmount"] ?? 0.0;
//
//       // Debug log
//       debugPrint(
//         '[Recalculate] Room: ${room["roomType"]} - '
//         'Nights: $nights - '
//         'Base/Night: ${amounts["unitAfterAdditional"]} - '
//         'Total Base: ${amounts["baseForNights"]} - '
//         'Tax Amount: ${amounts["taxAmount"]} - '
//         'Tax Percentage: ${(amounts["taxAmount"] ?? 0) / (amounts["baseForNights"] ?? 1) * 100}%',
//       );
//
//       final items = room["selectedItems"];
//       if (items != null) {
//         final addOns = (items["addOns"] ?? []) as List;
//         final services = (items["services"] ?? []) as List;
//         final pkg = items["package"];
//
//         for (var a in addOns) {
//           final basePrice = (a["price"] ?? 0.0).toDouble();
//           double taxAmount = 0.0;
//           if ((a["taxDetails"] as List?)?.isNotEmpty ?? false) {
//             for (var t in a["taxDetails"]) {
//               final pct = (t["taxPercentage"] ?? 0.0).toDouble();
//               taxAmount += (basePrice * pct) / 100;
//             }
//           } else {
//             taxAmount = (a["taxAmount"] ?? 0.0).toDouble();
//           }
//           addonsTotal += basePrice + taxAmount;
//           addonsBaseTotal += basePrice;
//         }
//
//         for (var s in services) {
//           final basePrice = (s["price"] ?? 0.0).toDouble();
//           final int count = (s["count"] ?? 1) as int;
//           double taxAmount = 0.0;
//           if ((s["taxDetails"] as List?)?.isNotEmpty ?? false) {
//             for (var t in s["taxDetails"]) {
//               final pct = (t["taxPercentage"] ?? 0.0).toDouble();
//               taxAmount += ((basePrice * pct) / 100) * count;
//             }
//           } else {
//             taxAmount = (s["taxAmount"] ?? 0.0).toDouble();
//           }
//           servicesTotal += (basePrice * count) + taxAmount;
//           servicesBaseTotal += (basePrice * count);
//         }
//
//         if (pkg != null) {
//           final basePrice = (pkg["price"] ?? 0.0).toDouble();
//           final int personCount = (pkg["personCount"] ?? 1) as int;
//           double taxAmount = 0.0;
//           if ((pkg["taxDetails"] as List?)?.isNotEmpty ?? false) {
//             for (var t in pkg["taxDetails"]) {
//               final pct = (t["taxPercentage"] ?? 0.0).toDouble();
//               taxAmount += ((basePrice * pct) / 100) * personCount;
//             }
//           } else {
//             taxAmount = (pkg["taxAmount"] ?? 0.0).toDouble();
//           }
//           packagesTotal += (basePrice * personCount) + taxAmount;
//           packagesBaseTotal += (basePrice * personCount);
//         }
//       }
//     }
//
//     final baseGrandTotal =
//         roomsBaseTotal +
//         addonsBaseTotal +
//         servicesBaseTotal +
//         packagesBaseTotal;
//     final taxTotal =
//         roomTaxTotal +
//         (addonsTotal - addonsBaseTotal) +
//         (servicesTotal - servicesBaseTotal) +
//         (packagesTotal - packagesBaseTotal);
//     final grandTotal = isVip ? 0.0 : (baseGrandTotal + taxTotal);
//
//     setState(() {
//       if (isotabooking == true) {
//         // VIP check FIRST for OTA
//         if (isVip) {
//           _billTotal = 0.0;
//           _currentGrandTotal = 0.0;
//           _grandTotalController.text = "0.00";
//         } else {
//           double totalAdditionalDiscount = 0.0;
//           for (var room in roomDetails) {
//             final ctrl = room["discountController"];
//             if (ctrl is TextEditingController) {
//               totalAdditionalDiscount +=
//                   double.tryParse(ctrl.text.replaceAll(',', '').trim()) ?? 0.0;
//             }
//           }
//           final double baseTotal = _hasEditedGrandTotal
//               ? _grandTotal
//               : _otaGrandTotal;
//           final double newTotal = (baseTotal - totalAdditionalDiscount);
//           final double safeTotal = newTotal < 0 ? 0.0 : newTotal;
//
//           _billTotal = safeTotal;
//           _currentGrandTotal = safeTotal;
//           if (!_grandTotalFocusNode.hasFocus) {
//             _grandTotalController.text = safeTotal.toStringAsFixed(2);
//           }
//         }
//       } else {
//         // VIP check for non-OTA
//         _billTotal = isVip
//             ? 0.0
//             : grandTotal.isNegative
//             ? 0.0
//             : grandTotal;
//         _grandTotal = _billTotal;
//         _currentGrandTotal = _billTotal;
//         if (!_grandTotalFocusNode.hasFocus) {
//           _grandTotalController.text = _grandTotal.toStringAsFixed(2);
//         }
//       }
//     });
//   }
//
//   DateTime? get _uiCheckInDate {
//     if (checkInDate == null) return null;
//     return checkInDate;
//   }
//
//   Future<void> _autofillFromBooking(
//     NewBookingRoomMapItem matchedBooking,
//   ) async {
//     if (_prefilled || _isAutofilling == false) return;
//
//     await Future.delayed(const Duration(milliseconds: 50));
//
//     try {
//       prefilledBookingData = matchedBooking;
//       debugPrint(
//         '[BOOKING MODEL] '
//         'roomType=${matchedBooking.roomTypeName} | '
//         'basePrice=${matchedBooking.basePrice} | '
//         'discountPct=${matchedBooking.discountPercentage} | '
//         'discountPrice=${matchedBooking.discountPrice} | '
//         'additionalDiscount=${matchedBooking.additionalDiscountValue} | '
//         'taxes=${matchedBooking.taxes.map((t) => "${t.taxName}:${t.taxPercentage}%").toList()}',
//       );
//
//       _prefillPayments = matchedBooking.priority == 1;
//       final accountsProvider = Provider.of<AccountsListProvider>(
//         context,
//         listen: false,
//       );
//
//       final customer = matchedBooking.customerDetailDto;
//       final guestName = customer.customerName.isNotEmpty
//           ? customer.customerName
//           : (customer.name ?? '');
//       final guestMobile = customer.mobile != null
//           ? customer.mobile.toString()
//           : '';
//       final guestEmail = customer.email;
//       final idDoc = customer.documents.isNotEmpty
//           ? customer.documents.first
//           : null;
//       final idNumber = idDoc?.idNumber ?? '';
//       final idType = idDoc?.documentType;
//       final note = customer.address;
//       final dobStr = customer.dateOfBirth ?? '';
//       String resolvedTab = "Direct Walk -In";
//
//       DateTime? ci;
//       DateTime? co;
//       try {
//         ci = matchedBooking.checkInDate.toLocal();
//       } catch (_) {}
//       try {
//         co = matchedBooking.checkOutDate;
//       } catch (_) {}
//
//       final roomEntry = <String, dynamic>{};
//       roomEntry["editableTaxPercentages"] = matchedBooking.taxes.map((t) {
//         return t.taxPercentage.toString();
//       }).toList();
//       roomEntry["roomType"] = matchedBooking.roomTypeName.isNotEmpty
//           ? matchedBooking.roomTypeName
//           : null;
//       roomEntry["originalBasePrice"] = matchedBooking.basePrice;
//       roomEntry["originalRoomType"] = matchedBooking.roomTypeName.isNotEmpty
//           ? matchedBooking.roomTypeName
//           : null;
//       final int nightsCount = calculateCorrectNights(
//         matchedBooking.checkInDate,
//         matchedBooking.checkOutDate,
//       );
//
//       roomEntry["editableTaxAmounts"] = matchedBooking.taxes.map((t) {
//         final taxAmount =
//             (matchedBooking.basePrice * (t.taxPercentage ?? 0.0) / 100) *
//             (nightsCount > 0 ? nightsCount : 1);
//         return taxAmount.toStringAsFixed(2);
//       }).toList();
//       roomEntry["roomNumber"] = matchedBooking.roomNo;
//       roomEntry["adultCount"] = matchedBooking.noOfAdult;
//       roomEntry["childrenCount"] = matchedBooking.noOfChild;
//       roomEntry["discount"] = matchedBooking.additionalDiscountValue;
//
//       final TextEditingController roomDiscountCtrl = TextEditingController(
//         text: matchedBooking.additionalDiscountValue.toString(),
//       );
//
//       final FocusNode discountFocusNode = FocusNode();
//
//       roomEntry["discountFocusNode"] = discountFocusNode;
//
//       roomEntry["appliedDiscount"] =
//           matchedBooking.additionalDiscountValue ?? 0.0;
//
//       final double minDiscount = (roomEntry["appliedDiscount"] ?? 0.0)
//           .toDouble();
//       roomEntry["discountController"] = TextEditingController(
//         text: minDiscount.toStringAsFixed(2),
//       );
//
//       roomEntry["appliedDiscount"] = minDiscount;
//
//       roomEntry["originalAdditionalDiscount"] = minDiscount;
//       discountFocusNode.addListener(() {
//         if (!discountFocusNode.hasFocus) {
//           final text = roomDiscountCtrl.text.trim();
//           final entered = double.tryParse(text) ?? minDiscount;
//
//           if (entered < minDiscount) {
//             roomDiscountCtrl.text = minDiscount.toStringAsFixed(2);
//           }
//         }
//       });
//
//       roomEntry["isRoomTypeLocked"] = true;
//       roomEntry["bookingBasePrice"] = matchedBooking.basePrice;
//       roomEntry["bookingTaxes"] = matchedBooking.taxes;
//
//       final selectedItems = <String, dynamic>{};
//
//       if (matchedBooking.addOnDetails.isNotEmpty) {
//         final addOns = matchedBooking.addOnDetails.map((a) {
//           return {
//             "title": a.addOnName,
//             "price": a.basedPrice,
//             "totalPrice": a.totalPrice,
//             "bookingAddOnMapId": a.bookingAddOnMapId,
//             "taxDetails": a.taxes
//                 .map(
//                   (t) => {
//                     "taxName": t.taxName,
//                     "taxPercentage": t.taxPercentage,
//                     "taxAmount": t.taxAmount,
//                   },
//                 )
//                 .toList(),
//           };
//         }).toList();
//         selectedItems["addOns"] = addOns;
//       }
//
//       if (matchedBooking.packageDetails.isNotEmpty) {
//         final p = matchedBooking.packageDetails.first;
//         selectedItems["package"] = {
//           "packageId": p.packageId,
//           "title": p.packageName,
//           "personCount": p.totalNoOfPerson,
//           "price": p.basePrice,
//           "totalPrice": p.totalPrice,
//           "bookingPackageMapId": p.bookingPackageMapId,
//           "taxDetails": p.taxes
//               .map(
//                 (t) => {
//                   "taxId": t.taxId,
//                   "taxName": t.taxName,
//                   "taxPercentage": t.taxPercentage,
//                   "taxAmount": t.taxAmount,
//                 },
//               )
//               .toList(),
//           "type": "Package",
//           "subtitle": "Package charge per Person",
//           "perPersonWithTax": (() {
//             final double perPersonTax = p.taxes.fold<double>(
//               0.0,
//               (sum, t) =>
//                   sum + ((p.basePrice * (t.taxPercentage ?? 0.0)) / 100),
//             );
//             return (p.basePrice + perPersonTax);
//           })(),
//           "totalAmountWithTax": (() {
//             final per =
//                 p.basePrice +
//                 p.taxes.fold<double>(
//                   0.0,
//                   (sum, t) =>
//                       sum + ((p.basePrice * (t.taxPercentage ?? 0.0)) / 100),
//                 );
//             return per * (p.totalNoOfPerson > 0 ? p.totalNoOfPerson : 1);
//           })(),
//         };
//       }
//
//       if (matchedBooking.serviceDetails.isNotEmpty) {
//         final services = matchedBooking.serviceDetails.map((s) {
//           return {
//             "title": s.serviceName,
//             "count": s.quantity,
//             "price": s.basePrice,
//             "totalPrice": s.totalPrice,
//             "taxDetails": s.serviceTaxDetails
//                 .map(
//                   (t) => {
//                     "taxName": t.taxName,
//                     "taxPercentage": t.taxPercentage,
//                     "taxAmount": t.taxAmount,
//                     "taxId": t.taxId,
//                   },
//                 )
//                 .toList(),
//             "serviceId": s.serviceId,
//             "bookingServiceMapId": s.bookingServiceMapId,
//             "type": "Service",
//           };
//         }).toList();
//         selectedItems["services"] = services;
//       }
//
//       try {
//         if (matchedBooking.orderDetails.isNotEmpty) {
//           final orderSourceRaw = matchedBooking.orderDetails.first.orderSource
//               .toLowerCase();
//           if (orderSourceRaw.contains('reservation')) {
//             resolvedTab = "Reservation";
//           } else {
//             resolvedTab = "Direct Walk -In";
//           }
//         }
//       } catch (_) {}
//
//       roomEntry["selectedItems"] = selectedItems.isNotEmpty
//           ? selectedItems
//           : null;
//
//       final List<Map<String, dynamic>> newRoomDetails = [roomEntry];
//
//       final List<Map<String, dynamic>> newPaymentEntries = [];
//       const allowedMethods = [
//         'Cash',
//         'Paytm',
//         'POS - Indian Bank',
//         'PrepaidWithOTA',
//       ];
//       final overall = matchedBooking.overAllBookingDetails;
//
//       if (overall != null && overall.paymentDetails.isNotEmpty) {
//         for (var p in overall.paymentDetails) {
//           final amtCtrl = TextEditingController(
//             text: p.paidAmount.toStringAsFixed(2),
//           );
//           amtCtrl.addListener(() => _recalculateTotals());
//           final refCtrl = TextEditingController(text: p.referenceType);
//           final resolvedMethod = _pickAllowed<String?>(
//             p.paymentType,
//             allowedMethods,
//           );
//
//           String? otaPaymentType;
//           if (resolvedMethod == "OTA") {
//             if (p.referenceType?.toLowerCase().contains('Prepaid with ota') ==
//                 true) {
//               otaPaymentType = 'Prepaid with OTA';
//             } else if (p.referenceType?.toLowerCase().contains(
//                   'paid at hotel',
//                 ) ==
//                 true) {
//               otaPaymentType = 'Paid at Hotel';
//             } else {
//               otaPaymentType = 'Prepaid with OTA';
//             }
//           }
//
//           AccountModel? matchedAccount;
//
//           if (p.bankAccountId != null && p.bankAccountId! > 0) {
//             try {
//               matchedAccount = accountsProvider.allAccounts.firstWhere(
//                 (a) => a.accountId == p.bankAccountId,
//               );
//             } catch (_) {}
//           }
//
//           newPaymentEntries.add({
//             "amountController": amtCtrl,
//             "paymentMethod": resolvedMethod,
//             "otaPaymentType": otaPaymentType,
//             "refController": refCtrl,
//             "payableAtPropertyController": TextEditingController(),
//             "isLocked": true,
//             "isExisting": true,
//             "selectedBankAccount": matchedAccount,
//             "selectedAccountId": matchedAccount?.accountId,
//           });
//         }
//       } else {
//         if (matchedBooking.totalPaid > 0) {
//           final amtCtrl = TextEditingController(
//             text: matchedBooking.totalPaid.toStringAsFixed(2),
//           );
//           amtCtrl.addListener(() => _recalculateTotals());
//           final refCtrl = TextEditingController(
//             text: matchedBooking.bookingCode,
//           );
//           final String? resolvedMethod = _pickAllowed<String?>(
//             "Unknown",
//             allowedMethods,
//           );
//
//           String? otaPaymentType;
//           if (isotabooking == true) {
//             otaPaymentType = 'Prepaid with OTA';
//           }
//           newPaymentEntries.add({
//             "amountController": amtCtrl,
//             "paymentMethod": resolvedMethod,
//             "otaPaymentType": otaPaymentType,
//             "refController": refCtrl,
//             "payableAtPropertyController": TextEditingController(),
//             "isLocked": true,
//             "isExisting": true,
//             "selectedBankAccount": null,
//             "selectedAccountId": null,
//           });
//         }
//       }
//
//       final List<PlatformFile> filePlaceholders = [];
//       for (var doc in customer.documents) {
//         try {
//           final docUrl = doc.documentUrl;
//           if (docUrl.isEmpty) continue;
//
//           final namePart = docUrl.split('/').last;
//           final name = namePart.isNotEmpty ? namePart : 'doc_${doc.documentId}';
//           final filesize = doc.size != null ? int.tryParse(doc.size!) ?? 0 : 0;
//           final finalUrl = BaseUrl.imageUrl + docUrl;
//           filePlaceholders.add(
//             PlatformFile(
//               name: name,
//               path: finalUrl,
//               size: filesize,
//               identifier: doc.documentId.toString(),
//             ),
//           );
//         } catch (_) {}
//       }
//
//       DateTime? parsedDob;
//       if (dobStr.isNotEmpty) {
//         parsedDob = DateTime.tryParse(dobStr);
//       }
//
//       String? resolvedAgentName;
//       final overallDetails = matchedBooking.overAllBookingDetails;
//       if (overallDetails != null) {
//         final travelAgentProvider = Provider.of<TravelAgentProvider>(
//           context,
//           listen: false,
//         );
//         if (overallDetails.agentId != null && overallDetails.agentId != 0) {
//           try {
//             resolvedAgentName = travelAgentProvider.activeAgents
//                 .firstWhere((a) => a.id == overallDetails.agentId)
//                 .agentName;
//           } catch (_) {}
//         }
//         if ((resolvedAgentName == null || resolvedAgentName.isEmpty) &&
//             overallDetails.agentName != null &&
//             overallDetails.agentName!.isNotEmpty) {
//           try {
//             resolvedAgentName = travelAgentProvider.activeAgents
//                 .firstWhere((a) => a.agentName == overallDetails.agentName)
//                 .agentName;
//           } catch (_) {
//             resolvedAgentName = overallDetails.agentName;
//           }
//         }
//       }
//
//       setState(() {
//         guestNameController.text = guestName;
//         guestMobileController.text = guestMobile;
//         guestEmailController.text = guestEmail ?? '';
//         idNumberController.text = idNumber;
//         notesController.text = note ?? '';
//         companyController.text = overall?.billTo ?? "";
//         selectedAgent = resolvedAgentName;
//         gstController.text = overall?.gstNo ?? "";
//         refNoController.text = matchedBooking.bookingCode;
//         selectedTab = resolvedTab;
//         noOfRoomsController.text = (overall?.totalNoOfRoom ?? 1)
//             .toString()
//             .padLeft(2, '0');
//         if (ci != null) {
//           final now = DateTime.now();
//
//           final todayOnly = DateTime(now.year, now.month, now.day);
//           final checkInOnly = DateTime(ci.year, ci.month, ci.day);
//
//           final isToday = todayOnly.isAtSameMomentAs(checkInOnly);
//
//           if (isToday) {
//             _backendCheckInDate = DateTime(
//               ci.year,
//               ci.month,
//               ci.day,
//               now.hour,
//               now.minute,
//             );
//           } else {
//             _backendCheckInDate = DateTime(
//               ci.year,
//               ci.month,
//               ci.day,
//               checkInTod.hour,
//               checkInTod.minute,
//             );
//           }
//
//           checkInDate = DateTime(
//             ci.year,
//             ci.month,
//             ci.day,
//             checkInTod.hour,
//             checkInTod.minute,
//           );
//         }
//
//         if (co != null) {
//           _backendCheckOutDate = DateTime(
//             co.year,
//             co.month,
//             co.day,
//             checkOutTod.hour,
//             checkOutTod.minute,
//           );
//
//           checkOutDate = DateTime(
//             co.year,
//             co.month,
//             co.day,
//             checkOutTod.hour,
//             checkOutTod.minute,
//           );
//         }
//
//         if (parsedDob != null) {
//           selectedDate = parsedDob;
//           dateController.text =
//               "${parsedDob.year}-${parsedDob.month.toString().padLeft(2, '0')}-${parsedDob.day.toString().padLeft(2, '0')}";
//         }
//
//         roomDetails.clear();
//         roomDetails.addAll(newRoomDetails);
//         for (final r in roomDetails) {
//           debugPrint(
//             '[ROOM STATE AFTER AUTOFILL] '
//             'roomType=${r["roomType"]} | '
//             'bookingBasePrice=${r["bookingBasePrice"]} | '
//             'discount=${r["discount"]} | '
//             'hasDiscountCtrl=${r["discountController"] != null} | '
//             'taxes=${(r["bookingTaxes"] as List?)?.map((t) => "${t.taxName}:${t.taxPercentage}%").toList()}',
//           );
//         }
//
//         for (var r in roomDetails) {
//           if (r["discountController"] == null) {
//             final ctrl = TextEditingController(
//               text: (r["discount"]?.toString() ?? '0'),
//             );
//             ctrl.addListener(() => _recalculateTotals());
//             r["discountController"] = ctrl;
//           } else {
//             final existing = r["discountController"];
//             if (existing is TextEditingController) {
//               existing.addListener(() => _recalculateTotals());
//             }
//           }
//         }
//         WidgetsBinding.instance.addPostFrameCallback((_) {
//           if (mounted) {
//             _recalculateTotals();
//           }
//         });
//
//         for (var entry in paymentEntries) {
//           try {
//             final TextEditingController? a =
//                 entry["amountController"] as TextEditingController?;
//             final TextEditingController? r =
//                 entry["refController"] as TextEditingController?;
//             a?.dispose();
//             r?.dispose();
//           } catch (_) {}
//         }
//
//         paymentEntries = (_prefillPayments && newPaymentEntries.isNotEmpty)
//             ? newPaymentEntries
//             : [
//                 {
//                   "amountController": TextEditingController(),
//                   "paymentMethod": null,
//                   "refController": TextEditingController(),
//                   "isLocked": false,
//                   "isExisting": false,
//                   "selectedBankAccount": null,
//                   "selectedAccountId": null,
//                 },
//               ];
//
//         _selectedFiles = filePlaceholders;
//         selectedIdProof = _pickAllowed<String?>(idType, _idProof);
//         isVip = overall?.isVipGuest ?? false;
//         selectedAgent = resolvedAgentName;
//         _prefilled = true;
//       });
//
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (mounted && checkInDate != null && checkOutDate != null) {
//           try {
//             _availabilityProvider.resetAvailability();
//             _availabilityProvider.checkAvailabilityByBranch(
//               _backendCheckInDate!,
//               _backendCheckOutDate!,
//               context: context,
//             );
//           } catch (_) {}
//         }
//       });
//     } catch (e) {
//       if (mounted) {
//         ToastService.showError(context, 'Error while autofilling booking');
//       }
//     } finally {
//       if (mounted) {
//         setState(() => _isAutofilling = false);
//       }
//     }
//   }
//
//   int calculateCorrectNights(DateTime checkIn, DateTime checkOut) {
//     final startDate = DateTime(checkIn.year, checkIn.month, checkIn.day);
//     final endDate = DateTime(checkOut.year, checkOut.month, checkOut.day);
//
//     int calendarDays = endDate.difference(startDate).inDays;
//
//     if (checkOut.hour < 18) {
//       return calendarDays;
//     } else {
//       return calendarDays + 1;
//     }
//   }
//
//   double get _effectivePaymentLimit {
//     if (_hasEditedGrandTotal) return _grandTotal;
//     if (isotabooking == true) return _otaGrandTotal;
//     return _currentGrandTotal;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Consumer<CheckAvailablityBybranchProvider>(
//       builder: (context, availabilityProvider, _) {
//         return WillPopScope(
//           onWillPop: _handleBackNavigation,
//           child: ResponsiveBuilder(
//             builder: (context, sizingInfo) {
//               final isTablet =
//                   sizingInfo.deviceScreenType == DeviceScreenType.tablet;
//
//               return Stack(
//                 children: [
//                   GestureDetector(
//                     behavior: HitTestBehavior.translucent,
//                     onTap: () => FocusScope.of(context).unfocus(),
//                     child: Scaffold(
//                       backgroundColor: const Color(0xFFE3E8E3),
//                       bottomNavigationBar: _buildBottomNav(
//                         availabilityProvider,
//                       ),
//                       appBar: AppBar(
//                         leading: IconButton(
//                           onPressed: () async {
//                             final canPop = await _handleBackNavigation();
//                             if (canPop && mounted) {
//                               Navigator.pop(context);
//                             }
//                           },
//                           icon: Image.asset(
//                             'assets/images/white_back_button.png',
//                             width: 28.w,
//                             height: 28.h,
//                           ),
//                         ),
//                         flexibleSpace: Container(
//                           decoration: const BoxDecoration(
//                             gradient: LinearGradient(
//                               colors: [Color(0xFF75985E), Color(0xFF75985E)],
//                             ),
//                           ),
//                         ),
//                         backgroundColor: Colors.transparent,
//                         title: Text(
//                           selectedTab == "Reservation"
//                               ? "Reservation"
//                               : "Direct Walk-In",
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontWeight: FontWeight.w600,
//                             fontSize: isTablet ? 10.sp : 14.sp,
//                           ),
//                         ),
//                         centerTitle: true,
//                       ),
//                       body: SingleChildScrollView(
//                         padding: EdgeInsets.all(14.w),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Container(
//                               width: 240.w,
//                               height: 32.h,
//                               decoration: BoxDecoration(
//                                 color: const Color(0xFFFFFFFF),
//                                 borderRadius: BorderRadius.circular(6.r),
//                               ),
//                               padding: EdgeInsets.symmetric(
//                                 horizontal: 4.w,
//                                 vertical: 4.h,
//                               ),
//                               child: Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   buildTab("Reservation"),
//                                   buildTab("Direct Walk -In"),
//                                 ],
//                               ),
//                             ),
//                             SizedBox(height: 14.h),
//                             GestureDetector(
//                               onTap: _prefilled
//                                   ? null
//                                   : () => _openCalendarDialog(),
//                               child: Container(
//                                 width: double.infinity,
//                                 height: 70.h,
//                                 padding: EdgeInsets.all(10.w),
//                                 decoration: BoxDecoration(
//                                   color: Color(0xffFFFFFF),
//                                   borderRadius: BorderRadius.circular(6.r),
//                                 ),
//                                 child: Row(
//                                   children: [
//                                     Expanded(
//                                       child: GestureDetector(
//                                         onTap: _prefilled
//                                             ? null
//                                             : () => _openCalendarDialog(),
//                                         child: buildDateColumn(
//                                           label: "Check In",
//                                           date: _uiCheckInDate,
//                                         ),
//                                       ),
//                                     ),
//                                     SizedBox(width: 16.w),
//                                     Expanded(
//                                       child: GestureDetector(
//                                         onTap: _prefilled
//                                             ? null
//                                             : () => _openCalendarDialog(),
//                                         child: buildDateColumn(
//                                           label: "Check Out",
//                                           date: checkOutDate,
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                             SizedBox(height: 12.h),
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               crossAxisAlignment: CrossAxisAlignment.center,
//                               children: [
//                                 Text(
//                                   "Room Details",
//                                   style: TextStyle(
//                                     fontWeight: FontWeight.bold,
//                                     fontSize: isTablet ? 8.sp : 13.sp,
//                                     color: const Color(0xff000000),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             SizedBox(height: 3.h),
//                             Column(
//                               children: List.generate(roomDetails.length, (
//                                 index,
//                               ) {
//                                 final room = roomDetails[index];
//
//                                 final TextEditingController roomDiscountCtrl =
//                                     room["discountController"]
//                                         as TextEditingController;
//
//                                 final FocusNode discountFocusNode =
//                                     room["discountFocusNode"] as FocusNode;
//                                 return Container(
//                                   width: double.infinity,
//                                   margin: EdgeInsets.only(bottom: 12.h),
//                                   decoration: BoxDecoration(
//                                     color: Colors.white,
//                                     borderRadius: BorderRadius.circular(8.r),
//                                   ),
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Container(
//                                         width: double.infinity,
//                                         decoration: const BoxDecoration(
//                                           color: Color(0xFF75985E),
//                                           borderRadius: BorderRadius.only(
//                                             topLeft: Radius.circular(10),
//                                             topRight: Radius.circular(10),
//                                           ),
//                                         ),
//                                         padding: EdgeInsets.symmetric(
//                                           horizontal: 12.w,
//                                           vertical: 6.h,
//                                         ),
//                                         child: Row(
//                                           mainAxisAlignment:
//                                               MainAxisAlignment.spaceBetween,
//                                           children: [
//                                             Text(
//                                               "Room ${(index + 1).toString().padLeft(2, '0')}",
//                                               style: TextStyle(
//                                                 color: Colors.white,
//                                                 fontWeight: FontWeight.w600,
//                                                 fontSize: isTablet
//                                                     ? 8.sp
//                                                     : 12.sp,
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                       SizedBox(height: 8.h),
//                                       Padding(
//                                         padding: EdgeInsets.symmetric(
//                                           horizontal: 12.w,
//                                           vertical: 5.h,
//                                         ),
//                                         child: Row(
//                                           children: [
//                                             Expanded(
//                                               child: GestureDetector(
//                                                 onTap: () async {
//                                                   if (room["isRoomTypeLocked"] ==
//                                                       true) {
//                                                     final currentRoomType =
//                                                         room["roomType"];
//                                                     final currentBasePrice =
//                                                         room["bookingBasePrice"];
//
//                                                     // Store the original values before unlocking
//                                                     room["previousRoomType"] =
//                                                         currentRoomType;
//                                                     room["previousBasePrice"] =
//                                                         currentBasePrice;
//
//                                                     room["isRoomTypeLocked"] =
//                                                         false;
//                                                   }
//
//                                                   if (availabilityProvider
//                                                           .isLoading ||
//                                                       !availabilityProvider
//                                                           .isAvailable) {
//                                                     ToastService.showError(
//                                                       context,
//                                                       "Please check availability first.",
//                                                     );
//                                                     return;
//                                                   }
//
//                                                   setState(
//                                                     () => _isModalOpen = true,
//                                                   );
//                                                   FocusScope.of(
//                                                     context,
//                                                   ).unfocus();
//                                                   final value =
//                                                       await showRoomTypeBottomSheetUI(
//                                                         context,
//                                                         room["roomType"],
//                                                       );
//                                                   setState(
//                                                     () => _isModalOpen = false,
//                                                   );
//
//                                                   WidgetsBinding.instance
//                                                       .addPostFrameCallback((
//                                                         _,
//                                                       ) {
//                                                         if (mounted) {
//                                                           FocusScope.of(
//                                                             context,
//                                                           ).unfocus();
//                                                         }
//                                                       });
//
//                                                   if (value != null) {
//                                                     final selectedType = availabilityProvider
//                                                         .availabilityData
//                                                         ?.availableCount
//                                                         .firstWhere(
//                                                           (e) =>
//                                                               e.roomTypeName ==
//                                                               value,
//                                                           orElse: () =>
//                                                               AvailableByBranchRoomType(
//                                                                 roomTypeId: 0,
//                                                                 roomTypeName:
//                                                                     '',
//                                                                 description: '',
//                                                                 adultCount: 0,
//                                                                 childCount: 0,
//                                                                 basePrice: 0.0,
//                                                                 discountDetails:
//                                                                     [],
//                                                                 taxAmount: 0.0,
//                                                                 branchId: 0,
//                                                                 branchName: '',
//                                                                 squareFeet: '',
//                                                                 status: false,
//                                                                 totalAmount:
//                                                                     0.0,
//                                                                 totalAvailableRooms:
//                                                                     0,
//                                                                 roomDetails: [],
//                                                                 images: [],
//                                                                 taxDetails: [],
//                                                                 roomTypeAmenity:
//                                                                     [],
//                                                                 addon: [],
//                                                               ),
//                                                         );
//
//                                                     if (selectedType!
//                                                         .roomTypeName
//                                                         .isNotEmpty) {
//                                                       setState(() {
//                                                         // Check if this is reverting to original room type
//                                                         final isRevertingToOriginal =
//                                                             room["originalRoomType"] !=
//                                                                 null &&
//                                                             value ==
//                                                                 room["originalRoomType"] &&
//                                                             room["isRoomTypeLocked"] ==
//                                                                 false; // Was unlocked
//
//                                                         if (isRevertingToOriginal) {
//                                                           // Use the original booked price
//                                                           room["bookingBasePrice"] =
//                                                               room["originalBasePrice"];
//                                                           room["isRoomTypeLocked"] =
//                                                               true; // Lock it again
//                                                         } else {
//                                                           // Use the current price from availability
//                                                           room["bookingBasePrice"] =
//                                                               selectedType
//                                                                   .basePrice;
//                                                           room["isRoomTypeLocked"] =
//                                                               false;
//                                                         }
//
//                                                         room["roomType"] =
//                                                             value;
//                                                         room["roomNumber"] =
//                                                             null;
//                                                         room["selectedItems"] =
//                                                             null;
//                                                         room["adultCount"] = 0;
//                                                         room["childrenCount"] =
//                                                             0;
//                                                         room["maxAdultCount"] =
//                                                             selectedType
//                                                                 .adultCount ??
//                                                             0;
//                                                         room["maxChildCount"] =
//                                                             selectedType
//                                                                 .childCount ??
//                                                             0;
//
//                                                         final basePriceCtrl =
//                                                             room["basePriceController"]
//                                                                 as TextEditingController?;
//                                                         if (basePriceCtrl !=
//                                                             null) {
//                                                           basePriceCtrl.text =
//                                                               room["bookingBasePrice"]
//                                                                   .toStringAsFixed(
//                                                                     2,
//                                                                   );
//                                                         }
//                                                       });
//                                                       _recalculateTotals();
//                                                     }
//                                                   }
//                                                 },
//                                                 child: Column(
//                                                   crossAxisAlignment:
//                                                       CrossAxisAlignment.start,
//                                                   children: [
//                                                     Text(
//                                                       "Room Type",
//                                                       style: TextStyle(
//                                                         fontSize: isTablet
//                                                             ? 8.sp
//                                                             : 11.sp,
//                                                         color: const Color(
//                                                           0xFF9B9B9B,
//                                                         ),
//                                                         fontWeight:
//                                                             FontWeight.w500,
//                                                       ),
//                                                     ),
//                                                     SizedBox(height: 4.h),
//                                                     Row(
//                                                       children: [
//                                                         Expanded(
//                                                           child: Text(
//                                                             room["roomType"] ??
//                                                                 "Select Room Type",
//                                                             style: TextStyle(
//                                                               fontSize: isTablet
//                                                                   ? 8.sp
//                                                                   : 12.sp,
//                                                               fontWeight:
//                                                                   FontWeight
//                                                                       .w700,
//                                                               color:
//                                                                   const Color(
//                                                                     0xFF000000,
//                                                                   ),
//                                                             ),
//                                                             overflow:
//                                                                 TextOverflow
//                                                                     .ellipsis,
//                                                           ),
//                                                         ),
//                                                         Icon(
//                                                           Icons
//                                                               .keyboard_arrow_down_rounded,
//                                                           color: Colors.black,
//                                                           size: isTablet
//                                                               ? 10.sp
//                                                               : 18.sp,
//                                                         ),
//                                                       ],
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                             ),
//                                             SizedBox(width: 22.w),
//                                             Expanded(
//                                               child: GestureDetector(
//                                                 onTap: () async {
//                                                   if (availabilityProvider
//                                                           .isLoading ||
//                                                       !availabilityProvider
//                                                           .isAvailable) {
//                                                     ToastService.showError(
//                                                       context,
//                                                       "Please check availability first.",
//                                                     );
//                                                     return;
//                                                   }
//                                                   if (room["roomType"] ==
//                                                       null) {
//                                                     ToastService.showError(
//                                                       context,
//                                                       "Please select room type first.",
//                                                     );
//
//                                                     return;
//                                                   }
//                                                   setState(
//                                                     () => _isModalOpen = true,
//                                                   );
//                                                   FocusScope.of(
//                                                     context,
//                                                   ).unfocus();
//                                                   final value =
//                                                       await showRoomNumberBottomSheetUI(
//                                                         context,
//                                                         room["roomType"],
//                                                       );
//                                                   setState(
//                                                     () => _isModalOpen = false,
//                                                   );
//                                                   WidgetsBinding.instance
//                                                       .addPostFrameCallback((
//                                                         _,
//                                                       ) {
//                                                         if (mounted) {
//                                                           FocusScope.of(
//                                                             context,
//                                                           ).unfocus();
//                                                         }
//                                                       });
//                                                   if (value != null) {
//                                                     setState(
//                                                       () => room["roomNumber"] =
//                                                           value,
//                                                     );
//                                                   }
//                                                 },
//                                                 child: Column(
//                                                   crossAxisAlignment:
//                                                       CrossAxisAlignment.start,
//                                                   children: [
//                                                     Text(
//                                                       "Room",
//                                                       style: TextStyle(
//                                                         fontSize: isTablet
//                                                             ? 8.sp
//                                                             : 11.sp,
//                                                         color: const Color(
//                                                           0xFF9B9B9B,
//                                                         ),
//                                                         fontWeight:
//                                                             FontWeight.w500,
//                                                       ),
//                                                     ),
//                                                     SizedBox(height: 4.h),
//                                                     Row(
//                                                       children: [
//                                                         Expanded(
//                                                           child: Text(
//                                                             room["roomNumber"] ??
//                                                                 "Select Room",
//                                                             style: TextStyle(
//                                                               fontSize: isTablet
//                                                                   ? 8.sp
//                                                                   : 12.sp,
//                                                               fontWeight:
//                                                                   FontWeight
//                                                                       .w700,
//                                                               color:
//                                                                   const Color(
//                                                                     0xFF000000,
//                                                                   ),
//                                                             ),
//                                                             overflow:
//                                                                 TextOverflow
//                                                                     .ellipsis,
//                                                           ),
//                                                         ),
//                                                         Icon(
//                                                           Icons
//                                                               .keyboard_arrow_down_rounded,
//                                                           color: Colors.black,
//                                                           size: isTablet
//                                                               ? 10.sp
//                                                               : 18.sp,
//                                                         ),
//                                                       ],
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                       SizedBox(height: 6.h),
//                                       const Divider(
//                                         color: Color(0xffEEEEEE),
//                                         thickness: 1,
//                                         height: 1,
//                                       ),
//                                       SizedBox(height: 6.h),
//                                       _buildCounterRow(
//                                         img: 'assets/images/dirper.png',
//                                         iconColor: const Color(0xFFFFB74D),
//                                         label: "Adult",
//                                         count: room["adultCount"],
//                                         maxCount: room["maxAdultCount"] ?? 0,
//                                         roomTypeSelected:
//                                             room["roomType"] != null &&
//                                             room["roomNumber"] != null,
//                                         onIncrease: () {
//                                           final current = _resolveInt(
//                                             room["adultCount"],
//                                           );
//                                           final max = _resolveInt(
//                                             room["maxAdultCount"],
//                                           );
//
//                                           if (current < max) {
//                                             room["adultCount"] = current + 1;
//                                             _updatePackageForRoom(room);
//                                             setState(() {});
//                                           }
//                                         },
//
//                                         onDecrease: () {
//                                           final current = _resolveInt(
//                                             room["adultCount"],
//                                           );
//
//                                           if (current > 0) {
//                                             room["adultCount"] = current - 1;
//                                             _updatePackageForRoom(room);
//                                             setState(() {});
//                                           }
//                                         },
//                                       ),
//                                       _buildCounterRow(
//                                         img: 'assets/images/dirchild.png',
//                                         iconColor: const Color(0xFF8E24AA),
//                                         label: "Children",
//                                         count: room["childrenCount"],
//                                         maxCount: room["maxChildCount"] ?? 0,
//                                         roomTypeSelected:
//                                             room["roomType"] != null &&
//                                             room["roomNumber"] != null,
//                                         onIncrease: () {
//                                           final current = _resolveInt(
//                                             room["childrenCount"],
//                                           );
//                                           final max = _resolveInt(
//                                             room["maxChildCount"],
//                                           );
//
//                                           if (current < max) {
//                                             room["childrenCount"] = current + 1;
//                                             _updatePackageForRoom(room);
//                                             setState(() {});
//                                           }
//                                         },
//
//                                         onDecrease: () {
//                                           final current = _resolveInt(
//                                             room["childrenCount"],
//                                           );
//
//                                           if (current > 0) {
//                                             room["childrenCount"] = current - 1;
//                                             _updatePackageForRoom(room);
//                                             setState(() {});
//                                           }
//                                         },
//                                       ),
//                                       SizedBox(height: 6.h),
//
//                                       buildHypenLabeledField(
//                                         "Discount",
//                                         "--Enter Discount--",
//                                         hintImagePath:
//                                             'assets/images/discount_green.png',
//                                         controller: roomDiscountCtrl,
//                                         focusNode: discountFocusNode,
//                                         inputFormatters: [
//                                           FilteringTextInputFormatter.allow(
//                                             RegExp(r'^\d*\.?\d*$'),
//                                           ),
//                                         ],
//                                         imagePadding: EdgeInsets.only(
//                                           right: 8.w,
//                                           left: 12.w,
//                                         ),
//                                         labelColor: Color(0xff3A3C43),
//                                         hintColor: Color(0xff6F7176),
//                                         labelFontWeight: FontWeight.w600,
//                                         horizontalPadding: 14.w,
//                                       ),
//                                       // SizedBox(height: 6.h),
//                                       // Padding(
//                                       //   padding: EdgeInsets.symmetric(
//                                       //     horizontal: 12.w,
//                                       //     vertical: 8.h,
//                                       //   ),
//                                       //   child: Column(
//                                       //     children: [
//                                       //       if (room["selectedItems"] == null)
//                                       //         GestureDetector(
//                                       //           onTap: () async {
//                                       //             final provider = Provider.of<CheckAvailablityBybranchProvider>(context, listen: false);
//                                       //             if (checkOutDate == null ||
//                                       //                 provider.isLoading ||
//                                       //                 !provider.isAvailable ||
//                                       //                 room["roomType"] ==
//                                       //                     null ||
//                                       //                 room["roomNumber"] ==
//                                       //                     null) {
//                                       //               ToastService.showError(
//                                       //                 context,
//                                       //                 "Please select room type and room first.",
//                                       //               );
//                                       //
//                                       //               return;
//                                       //             }
//                                       //             final selectedType = availabilityProvider
//                                       //                 .availabilityData
//                                       //                 ?.availableCount
//                                       //                 .firstWhere(
//                                       //                   (e) =>
//                                       //                       e.roomTypeName ==
//                                       //                       room["roomType"],
//                                       //                   orElse: () =>
//                                       //                       AvailableByBranchRoomType(
//                                       //                         roomTypeId: 0,
//                                       //                         roomTypeName: '',
//                                       //                         description: '',
//                                       //                         adultCount: 0,
//                                       //                         childCount: 0,
//                                       //                         basePrice: 0.0,
//                                       //                         discountDetails:
//                                       //                             [],
//                                       //                         taxAmount: 0.0,
//                                       //                         branchId: 0,
//                                       //                         branchName: '',
//                                       //                         squareFeet: '',
//                                       //                         status: false,
//                                       //                         totalAmount: 0.0,
//                                       //                         totalAvailableRooms:
//                                       //                             0,
//                                       //                         roomDetails: [],
//                                       //                         images: [],
//                                       //                         taxDetails: [],
//                                       //                         roomTypeAmenity:
//                                       //                             [],
//                                       //                         addon: [],
//                                       //                       ),
//                                       //                 );
//                                       //             final personCount =
//                                       //                 (room["adultCount"] ??
//                                       //                     0) +
//                                       //                 (room["childrenCount"] ??
//                                       //                     0);
//                                       //             final result = await pushFast(
//                                       //               context,
//                                       //               UpdateSelectMoreScreen(
//                                       //                 previousSelection:
//                                       //                     room["selectedItems"],
//                                       //                 addOnData:
//                                       //                     selectedType?.addon,
//                                       //                 personCount:
//                                       //                     personCount > 0
//                                       //                     ? personCount
//                                       //                     : 1,
//                                       //               ),
//                                       //               ms: 100,
//                                       //             );
//                                       //             if (result != null) {
//                                       //               setState(() {
//                                       //                 room["selectedItems"] =
//                                       //                     result;
//                                       //               });
//                                       //               _recalculateTotals();
//                                       //             }
//                                       //           },
//                                       //
//                                       //           child: Container(
//                                       //             width: double.infinity,
//                                       //             decoration: BoxDecoration(
//                                       //               color: const Color(
//                                       //                 0xFFFFF5F5,
//                                       //               ),
//                                       //               borderRadius:
//                                       //                   BorderRadius.circular(
//                                       //                     6.r,
//                                       //                   ),
//                                       //             ),
//                                       //             padding: EdgeInsets.symmetric(
//                                       //               vertical: 8.h,
//                                       //             ),
//                                       //             alignment: Alignment.center,
//                                       //             child: Row(
//                                       //               mainAxisAlignment:
//                                       //                   MainAxisAlignment
//                                       //                       .center,
//                                       //               children: [
//                                       //                 Text(
//                                       //                   "Select More",
//                                       //                   style: TextStyle(
//                                       //                     color: const Color(
//                                       //                       0xFFEB5569,
//                                       //                     ),
//                                       //                     fontWeight:
//                                       //                         FontWeight.w600,
//                                       //                     fontSize: isTablet
//                                       //                         ? 8.sp
//                                       //                         : 13.sp,
//                                       //                   ),
//                                       //                 ),
//                                       //                 SizedBox(width: 4.w),
//                                       //                 Image.asset(
//                                       //                   'assets/images/addred.png',
//                                       //                   width: isTablet
//                                       //                       ? 12.w
//                                       //                       : 16.w,
//                                       //                   height: isTablet
//                                       //                       ? 12.h
//                                       //                       : 16.h,
//                                       //                   fit: BoxFit.contain,
//                                       //                 ),
//                                       //               ],
//                                       //             ),
//                                       //           ),
//                                       //         ),
//                                       //       // if (room["selectedItems"] != null)
//                                       //       //   _buildSelectedItemsCard(
//                                       //       //     room["selectedItems"],
//                                       //       //   ),
//                                       //     ],
//                                       //   ),
//                                       // ),
//                                     ],
//                                   ),
//                                 );
//                               }),
//                             ),
//                             SizedBox(height: 3.h),
//                             Text(
//                               "Guest Details",
//                               style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: isTablet ? 8.sp : 13.sp,
//                                 color: const Color(0xff000000),
//                               ),
//                             ),
//                             SizedBox(height: 6.h),
//                             Container(
//                               width: double.infinity,
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(8.r),
//                               ),
//                               padding: EdgeInsets.symmetric(
//                                 horizontal: 12.w,
//                                 vertical: 10.h,
//                               ),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Row(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Expanded(
//                                         child: AlwaysOnTopDropdownField<String>(
//                                           label: "ID Proof",
//                                           value: selectedIdProof,
//                                           items: _idProof,
//                                           onChanged: (v) {
//                                             setState(() {
//                                               selectedIdProof = v;
//                                               guestNameController.clear();
//                                               idNumberController.clear();
//                                               notesController.clear();
//                                               _selectedFiles.clear();
//                                               dateController.clear();
//                                             });
//                                             if (v != null) {
//                                               _handleScanButtonTap();
//                                             }
//                                           },
//                                           suffixImagePath:
//                                               "assets/images/dropdown_arrow.png",
//                                           validator: (value) {
//                                             if (value == null) {
//                                               return "Please select guest type";
//                                             }
//                                             return null;
//                                           },
//                                         ),
//                                       ),
//                                       SizedBox(width: 12.w),
//                                       Expanded(
//                                         child: AlwaysOnTopTextField(
//                                           label: "Id Number",
//                                           suffixImagePath:
//                                               "assets/images/id_icon.png",
//                                           controller: idNumberController,
//                                           validator: (value) {
//                                             if (value == null ||
//                                                 value.isEmpty) {
//                                               return "Please enter guest name";
//                                             }
//                                             return null;
//                                           },
//                                           onSuffixTap: () {
//                                             print("Suffix icon clicked!");
//                                           },
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   SizedBox(height: 10.h),
//                                   AlwaysOnTopTextField(
//                                     isRequired: true,
//                                     label: "Guest Name",
//                                     suffixImagePath:
//                                         "assets/images/first_name.png",
//                                     controller: guestNameController,
//                                     validator: (value) {
//                                       if (value == null || value.isEmpty) {
//                                         return "Please enter guest name";
//                                       }
//                                       return null;
//                                     },
//                                     onSuffixTap: () {
//                                       print("Suffix icon clicked!");
//                                     },
//                                   ),
//                                   SizedBox(height: 10.h),
//                                   AlwaysOnTopTextField(
//                                     keyboardType: TextInputType.number,
//                                     maxLength: 10,
//                                     label: "Mobile Number",
//                                     suffixImagePath:
//                                         "assets/images/mobile_icon.png",
//                                     controller: guestMobileController,
//                                     validator: (value) {
//                                       if (value == null || value.isEmpty) {
//                                         return "Please enter Mobile Number";
//                                       }
//                                       return null;
//                                     },
//                                     onSuffixTap: () {
//                                       print("Suffix icon clicked!");
//                                     },
//                                   ),
//                                   SizedBox(height: 10.h),
//                                   AlwaysOnTopDatePickerField(
//                                     label: "DOB",
//                                     value: selectedDate,
//                                     controller: dateController,
//                                     suffixImagePath:
//                                         "assets/images/date_picker_direc.png",
//                                     allowFutureDates: true,
//                                     dateOnly: true,
//                                     onChanged: (picked) {
//                                       setState(() {
//                                         selectedDate = picked;
//                                         dateController.text =
//                                             "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
//                                       });
//                                     },
//                                   ),
//                                   SizedBox(height: 10.h),
//                                   AlwaysOnTopTextField(
//                                     label: "Email Address",
//                                     suffixImagePath:
//                                         "assets/images/email_icons.png",
//                                     controller: guestEmailController,
//                                     validator: (value) {
//                                       if (value == null || value.isEmpty) {
//                                         return "Please enter guest name";
//                                       }
//                                       return null;
//                                     },
//                                     onSuffixTap: () {
//                                       print("Suffix icon clicked!");
//                                     },
//                                   ),
//                                   SizedBox(height: 10.h),
//                                   AlwaysOnTopTextField(
//                                     label: "Address",
//                                     maxLines: 4,
//                                     controller: notesController,
//                                     validator: (value) {
//                                       if (value == null || value.isEmpty) {
//                                         return "Please enter guest name";
//                                       }
//                                       return null;
//                                     },
//                                     onSuffixTap: () {
//                                       print("Suffix icon clicked!");
//                                     },
//                                   ),
//                                   SizedBox(height: 10.h),
//                                   Text(
//                                     "Attachments",
//                                     style: TextStyle(
//                                       color: Color(0xFF121319),
//                                       fontSize: isTablet ? 8.sp : 12.sp,
//                                     ),
//                                   ),
//                                   SizedBox(height: 5.h),
//                                   Column(
//                                     children: [
//                                       for (
//                                         int i = 0;
//                                         i < _selectedFiles.length;
//                                         i++
//                                       )
//                                         Padding(
//                                           padding: EdgeInsets.only(bottom: 8.h),
//                                           child: GestureDetector(
//                                             onTap: () {
//                                               final file = _selectedFiles[i];
//                                               final hasBytes =
//                                                   file.bytes != null;
//                                               final hasPath =
//                                                   file.path != null &&
//                                                   file.path!.isNotEmpty;
//
//                                               if (hasBytes || hasPath) {
//                                                 _showFilePreview(file);
//                                               } else {
//                                                 ToastService.showError(
//                                                   context,
//                                                   'Cannot preview ${file.name} - file data is missing',
//                                                 );
//                                               }
//                                             },
//                                             child: Container(
//                                               width: double.infinity,
//                                               height: 35.h,
//                                               decoration: BoxDecoration(
//                                                 color: const Color(0xFFE5EAE6),
//                                                 borderRadius:
//                                                     BorderRadius.circular(6.r),
//                                               ),
//                                               child: Padding(
//                                                 padding: EdgeInsets.symmetric(
//                                                   horizontal: 8.w,
//                                                 ),
//                                                 child: Row(
//                                                   children: [
//                                                     _getFileIcon(
//                                                       _selectedFiles[i],
//                                                     ),
//                                                     SizedBox(width: 6.w),
//                                                     Expanded(
//                                                       child: Column(
//                                                         mainAxisAlignment:
//                                                             MainAxisAlignment
//                                                                 .center,
//                                                         crossAxisAlignment:
//                                                             CrossAxisAlignment
//                                                                 .start,
//                                                         children: [
//                                                           Text(
//                                                             _selectedFiles[i]
//                                                                 .name,
//                                                             overflow:
//                                                                 TextOverflow
//                                                                     .ellipsis,
//                                                             style: TextStyle(
//                                                               fontSize: isTablet
//                                                                   ? 8.sp
//                                                                   : 12.sp,
//                                                               fontWeight:
//                                                                   FontWeight
//                                                                       .w600,
//                                                               color:
//                                                                   const Color(
//                                                                     0xFF263238,
//                                                                   ),
//                                                             ),
//                                                           ),
//                                                           Builder(
//                                                             builder: (_) {
//                                                               final file =
//                                                                   _selectedFiles[i];
//                                                               final hasBytes =
//                                                                   file.bytes !=
//                                                                   null;
//                                                               final hasPath =
//                                                                   file.path !=
//                                                                       null &&
//                                                                   file
//                                                                       .path!
//                                                                       .isNotEmpty;
//                                                               if (!hasBytes &&
//                                                                   !hasPath) {
//                                                                 return Text(
//                                                                   'No file data',
//                                                                   style: TextStyle(
//                                                                     fontSize:
//                                                                         isTablet
//                                                                         ? 8.sp
//                                                                         : 10.sp,
//                                                                     color: Colors
//                                                                         .red,
//                                                                   ),
//                                                                 );
//                                                               }
//                                                               return const SizedBox.shrink();
//                                                             },
//                                                           ),
//                                                         ],
//                                                       ),
//                                                     ),
//                                                     GestureDetector(
//                                                       onTap: () {
//                                                         setState(() {
//                                                           final removed =
//                                                               _selectedFiles
//                                                                   .removeAt(i);
//                                                           try {
//                                                             final idStr =
//                                                                 removed
//                                                                     .identifier;
//                                                             if (idStr != null &&
//                                                                 idStr
//                                                                     .isNotEmpty) {
//                                                               final id =
//                                                                   int.tryParse(
//                                                                     idStr,
//                                                                   );
//                                                               if (id != null)
//                                                                 _documentIdsToDelete
//                                                                     .add(id);
//                                                             }
//                                                           } catch (_) {}
//                                                         });
//                                                       },
//                                                       child: Icon(
//                                                         Icons.close,
//                                                         size: isTablet
//                                                             ? 10.sp
//                                                             : 14.sp,
//                                                         color: const Color(
//                                                           0xFF263238,
//                                                         ),
//                                                       ),
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                       if (_selectedFiles.isEmpty)
//                                         GestureDetector(
//                                           onTap: () =>
//                                               _showAttachmentOptions(context),
//                                           child: CustomPaint(
//                                             painter: DashedBorderPainter(),
//                                             child: Container(
//                                               width: double.infinity,
//                                               decoration: BoxDecoration(
//                                                 color: Colors.white,
//                                                 borderRadius:
//                                                     BorderRadius.circular(8.r),
//                                               ),
//                                               child: Center(
//                                                 child: Column(
//                                                   mainAxisSize:
//                                                       MainAxisSize.min,
//                                                   children: [
//                                                     SizedBox(height: 10.h),
//                                                     Text(
//                                                       "Click to Upload",
//                                                       style: TextStyle(
//                                                         fontSize: isTablet
//                                                             ? 8.sp
//                                                             : 12.sp,
//                                                         fontWeight:
//                                                             FontWeight.w900,
//                                                         color: const Color(
//                                                           0xFF0B0B0B,
//                                                         ),
//                                                       ),
//                                                     ),
//                                                     SizedBox(height: 2.h),
//                                                     Text(
//                                                       "Supports: JPG, PNG, PDF Up to 500KB",
//                                                       style: TextStyle(
//                                                         fontSize: isTablet
//                                                             ? 8.sp
//                                                             : 12.sp,
//                                                         fontWeight:
//                                                             FontWeight.w400,
//                                                         color: const Color(
//                                                           0xFF767676,
//                                                         ),
//                                                       ),
//                                                     ),
//                                                     SizedBox(height: 10.h),
//                                                     Container(
//                                                       width: 88.w,
//                                                       height: 30.h,
//                                                       decoration: BoxDecoration(
//                                                         color: Colors.white,
//                                                         borderRadius:
//                                                             BorderRadius.circular(
//                                                               6.r,
//                                                             ),
//                                                         border: Border.all(
//                                                           color: const Color(
//                                                             0xFF1FA155,
//                                                           ),
//                                                           width: 1,
//                                                         ),
//                                                       ),
//                                                       child: Center(
//                                                         child: Text(
//                                                           "Browse files",
//                                                           style: TextStyle(
//                                                             fontSize: isTablet
//                                                                 ? 8.sp
//                                                                 : 12.sp,
//                                                             fontWeight:
//                                                                 FontWeight.w600,
//                                                             color: const Color(
//                                                               0xFF1FA155,
//                                                             ),
//                                                           ),
//                                                         ),
//                                                       ),
//                                                     ),
//                                                     SizedBox(height: 10.h),
//                                                   ],
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                         )
//                                       else
//                                         GestureDetector(
//                                           onTap: () =>
//                                               _showAttachmentOptions(context),
//                                           child: Container(
//                                             margin: EdgeInsets.only(top: 8.h),
//                                             width: double.infinity,
//                                             decoration: BoxDecoration(
//                                               color: const Color(0xFFFFF5F5),
//                                               borderRadius:
//                                                   BorderRadius.circular(6.r),
//                                             ),
//                                             padding: EdgeInsets.symmetric(
//                                               vertical: 8.h,
//                                             ),
//                                             alignment: Alignment.center,
//                                             child: Row(
//                                               mainAxisAlignment:
//                                                   MainAxisAlignment.center,
//                                               children: [
//                                                 Text(
//                                                   "Select More Files",
//                                                   style: TextStyle(
//                                                     color: const Color(
//                                                       0xFFEB5569,
//                                                     ),
//                                                     fontWeight: FontWeight.w600,
//                                                     fontSize: isTablet
//                                                         ? 8.sp
//                                                         : 13.sp,
//                                                   ),
//                                                 ),
//                                                 SizedBox(width: 4.w),
//                                                 Image.asset(
//                                                   'assets/images/addred.png',
//                                                   width: isTablet ? 12.w : 16.w,
//                                                   height: isTablet
//                                                       ? 12.h
//                                                       : 16.h,
//                                                   fit: BoxFit.contain,
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ),
//                                     ],
//                                   ),
//                                   SizedBox(height: 8.h),
//                                   selectedTab == "Reservation"
//                                       ? const SizedBox()
//                                       : Column(
//                                           crossAxisAlignment:
//                                               CrossAxisAlignment.start,
//                                           children: [
//                                             Text(
//                                               "Digital Signature",
//                                               style: TextStyle(
//                                                 color: const Color(0xFF121319),
//                                                 fontSize: isTablet
//                                                     ? 8.sp
//                                                     : 12.sp,
//                                                 fontWeight: FontWeight.w600,
//                                               ),
//                                             ),
//                                             SizedBox(height: 4.h),
//
//                                             _customerSignatureBytes == null
//                                                 ? InkWell(
//                                                     onTap: () {
//                                                       pushFast(
//                                                         context,
//                                                         SignatureCaptureScreen(
//                                                           onSignatureDone:
//                                                               (
//                                                                 Uint8List bytes,
//                                                               ) {
//                                                                 setState(() {
//                                                                   _customerSignatureBytes =
//                                                                       bytes;
//                                                                 });
//                                                               },
//                                                         ),
//                                                         ms: 100,
//                                                       );
//                                                     },
//                                                     child: Container(
//                                                       padding:
//                                                           EdgeInsets.symmetric(
//                                                             horizontal: 8.w,
//                                                             vertical: 6.h,
//                                                           ),
//                                                       decoration: BoxDecoration(
//                                                         border: Border.all(
//                                                           color: const Color(
//                                                             0xFFEBEBEB,
//                                                           ),
//                                                         ),
//                                                         borderRadius:
//                                                             BorderRadius.circular(
//                                                               5.r,
//                                                             ),
//                                                         color: Colors.white,
//                                                       ),
//                                                       child: Row(
//                                                         children: [
//                                                           Image.asset(
//                                                             "assets/images/signature.png",
//                                                             height: isTablet
//                                                                 ? 15.h
//                                                                 : 22.h,
//                                                             width: isTablet
//                                                                 ? 15.w
//                                                                 : 26.w,
//                                                           ),
//                                                           SizedBox(width: 10.w),
//                                                           Text(
//                                                             "Add Digital Signature",
//                                                             style: TextStyle(
//                                                               fontSize: isTablet
//                                                                   ? 8.sp
//                                                                   : 12.5.sp,
//                                                               fontWeight:
//                                                                   FontWeight
//                                                                       .w500,
//                                                               color:
//                                                                   const Color(
//                                                                     0xff374151,
//                                                                   ),
//                                                             ),
//                                                           ),
//                                                           const Spacer(),
//                                                           Image.asset(
//                                                             "assets/images/add.png",
//                                                             height: isTablet
//                                                                 ? 18.h
//                                                                 : 22.h,
//                                                             width: isTablet
//                                                                 ? 18.w
//                                                                 : 22.w,
//                                                             color: const Color(
//                                                               0xff475CB2,
//                                                             ),
//                                                           ),
//                                                         ],
//                                                       ),
//                                                     ),
//                                                   )
//                                                 : Container(
//                                                     padding:
//                                                         EdgeInsets.symmetric(
//                                                           horizontal: 8.w,
//                                                           vertical: 6.h,
//                                                         ),
//                                                     decoration: BoxDecoration(
//                                                       borderRadius:
//                                                           BorderRadius.circular(
//                                                             5.r,
//                                                           ),
//                                                       border: Border.all(
//                                                         color: const Color(
//                                                           0xFFE5E7EB,
//                                                         ),
//                                                       ),
//                                                       color: Colors.white,
//                                                     ),
//                                                     child: Row(
//                                                       children: [
//                                                         GestureDetector(
//                                                           onTap: () =>
//                                                               _showSignaturePreview(
//                                                                 context,
//                                                               ),
//                                                           child: Container(
//                                                             decoration: BoxDecoration(
//                                                               borderRadius:
//                                                                   BorderRadius.circular(
//                                                                     7.r,
//                                                                   ),
//                                                               border: Border.all(
//                                                                 color: Color(
//                                                                   0xffEBEBEB,
//                                                                 ),
//                                                                 width: 0.8.w,
//                                                               ),
//                                                             ),
//                                                             child: ClipRRect(
//                                                               borderRadius:
//                                                                   BorderRadius.circular(
//                                                                     7.r,
//                                                                   ),
//                                                               child: Image.memory(
//                                                                 _customerSignatureBytes!,
//                                                                 height: 32.h,
//                                                                 width: 38.w,
//                                                                 fit: BoxFit
//                                                                     .contain,
//                                                               ),
//                                                             ),
//                                                           ),
//                                                         ),
//
//                                                         SizedBox(width: 5.w),
//                                                         Expanded(
//                                                           child: GestureDetector(
//                                                             onTap: () =>
//                                                                 _showSignaturePreview(
//                                                                   context,
//                                                                 ),
//                                                             child: Text(
//                                                               "signature.png",
//                                                               style: TextStyle(
//                                                                 fontSize:
//                                                                     isTablet
//                                                                     ? 8.sp
//                                                                     : 14.sp,
//                                                                 fontWeight:
//                                                                     FontWeight
//                                                                         .w600,
//                                                                 color:
//                                                                     const Color(
//                                                                       0xff111827,
//                                                                     ),
//                                                               ),
//                                                             ),
//                                                           ),
//                                                         ),
//
//                                                         GestureDetector(
//                                                           onTap: () {
//                                                             setState(() {
//                                                               _customerSignatureBytes =
//                                                                   null;
//                                                             });
//                                                           },
//                                                           child: Image.asset(
//                                                             "assets/images/resclose.png",
//                                                             height: isTablet
//                                                                 ? 18.h
//                                                                 : 22.h,
//                                                             width: isTablet
//                                                                 ? 18.w
//                                                                 : 22.w,
//                                                             color: const Color(
//                                                               0xffEB5569,
//                                                             ),
//                                                           ),
//                                                         ),
//                                                       ],
//                                                     ),
//                                                   ),
//                                           ],
//                                         ),
//                                 ],
//                               ),
//                             ),
//                             SizedBox(height: 14.h),
//                             Text(
//                               "Company Details",
//                               style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: isTablet ? 8.sp : 13.sp,
//                                 color: const Color(0xff000000),
//                               ),
//                             ),
//                             SizedBox(height: 6.h),
//                             Container(
//                               width: double.infinity,
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(8.r),
//                               ),
//                               padding: EdgeInsets.symmetric(
//                                 horizontal: 12.w,
//                                 vertical: 10.h,
//                               ),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Transform.translate(
//                                     offset: Offset(-12.w, 0),
//                                     child: Row(
//                                       children: [
//                                         Transform.scale(
//                                           scale: 1,
//                                           child: Checkbox(
//                                             value: isVip,
//                                             onChanged: (value) {
//                                               setState(() {
//                                                 isVip = value ?? false;
//                                                 _recalculateTotals();
//                                               });
//                                             },
//                                             side:
//                                                 MaterialStateBorderSide.resolveWith(
//                                                   (states) {
//                                                     if (states.contains(
//                                                       MaterialState.selected,
//                                                     )) {
//                                                       return BorderSide(
//                                                         color: Color(
//                                                           0xFF75985E,
//                                                         ),
//                                                         width: 1.w,
//                                                       );
//                                                     }
//                                                     return BorderSide(
//                                                       color: Color(0xFFD9D9D9),
//                                                       width: 1.w,
//                                                     );
//                                                   },
//                                                 ),
//                                             shape: RoundedRectangleBorder(
//                                               borderRadius:
//                                                   BorderRadius.circular(4.r),
//                                             ),
//                                             activeColor: const Color(
//                                               0xFF75985E,
//                                             ),
//                                             checkColor: Colors.white,
//                                             materialTapTargetSize:
//                                                 MaterialTapTargetSize
//                                                     .shrinkWrap,
//                                           ),
//                                         ),
//                                         SizedBox(width: 4.w),
//                                         Text(
//                                           "VIP Guest – Apply Free Stay",
//                                           style: AppTextStyles.baseTextStyle()
//                                               .copyWith(
//                                                 fontSize: isTablet
//                                                     ? 8.sp
//                                                     : 13.sp,
//                                                 color: const Color(0xFF3A3C43),
//                                               ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                   buildHypenLabeledField(
//                                     "Company Name",
//                                     "--Enter Company--",
//                                     hintImagePath: 'assets/images/company.png',
//                                     controller: companyController,
//                                     labelColor: Color(0xff3A3C43),
//                                     hintColor: Color(0xff6F7176),
//                                     labelFontWeight: FontWeight.w600,
//                                   ),
//                                   Consumer<TravelAgentProvider>(
//                                     builder: (context, travelAgentProvider, _) {
//                                       final agentItems = travelAgentProvider
//                                           .activeAgents
//                                           .map(
//                                             (agent) =>
//                                                 agent.agentName ??
//                                                 'Unknown Agent',
//                                           )
//                                           .toList();
//
//                                       final String? safeSelectedAgent =
//                                           agentItems.contains(selectedAgent)
//                                           ? selectedAgent
//                                           : null;
//
//                                       return buildDirectWalkInDropdown(
//                                         label: "Agent",
//                                         value: safeSelectedAgent,
//                                         items: agentItems,
//                                         onChanged: (v) {
//                                           setState(() {
//                                             selectedAgent = v;
//                                           });
//                                         },
//                                         iconPath:
//                                             'assets/images/email_icons.png',
//                                         labelFontSize: isTablet
//                                             ? 8.sp
//                                             : 12.5.sp,
//                                         arrowIconSize: isTablet ? 8.sp : 20.sp,
//                                         labelFontWeight: FontWeight.w600,
//                                       );
//                                     },
//                                   ),
//                                   buildHypenLabeledField(
//                                     "GST Number",
//                                     "--Enter GST No--",
//                                     hintImagePath: 'assets/images/gst.png',
//                                     controller: gstController,
//                                     labelColor: Color(0xff3A3C43),
//                                     hintColor: Color(0xff6F7176),
//                                     labelFontWeight: FontWeight.w600,
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             SizedBox(height: 7.h),
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(
//                                   "Collect Payment",
//                                   style: TextStyle(
//                                     fontWeight: FontWeight.bold,
//                                     fontSize: isTablet ? 8.sp : 13.sp,
//                                     color: const Color(0xff000000),
//                                   ),
//                                 ),
//                                 ElevatedButton.icon(
//                                   onPressed: () {
//                                     setState(() {
//                                       final controller =
//                                           TextEditingController();
//                                       controller.addListener(
//                                         () => _recalculateTotals(),
//                                       );
//                                       paymentEntries.add({
//                                         "amountController": controller,
//                                         "paymentMethod": null,
//                                         "refController":
//                                             TextEditingController(),
//                                         "isLocked": false,
//                                         "isExisting": false,
//                                       });
//                                     });
//                                     _recalculateTotals();
//                                   },
//
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: const Color(0xFFFFFFFF),
//                                     shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(6.r),
//                                     ),
//                                     padding: EdgeInsets.symmetric(
//                                       horizontal: 6.w,
//                                     ),
//                                     minimumSize: Size(0.w, 26.h),
//                                     elevation: 0,
//                                   ),
//                                   icon: Padding(
//                                     padding: EdgeInsets.zero,
//                                     child: Icon(
//                                       Icons.add,
//                                       color: const Color(0xff2A2A2A),
//                                       size: isTablet ? 12.sp : 18.sp,
//                                       weight: 900,
//                                     ),
//                                   ),
//                                   label: Text(
//                                     "Add Payment",
//                                     style: TextStyle(
//                                       fontSize: isTablet ? 7.sp : 11.sp,
//                                       fontWeight: FontWeight.bold,
//                                       color: const Color(0xff2A2A2A),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             SizedBox(height: 3.h),
//                             Column(
//                               children: List.generate(paymentEntries.length, (
//                                 index,
//                               ) {
//                                 void _ensurePaymentEntryHasControllers(
//                                   Map<String, dynamic> payment,
//                                 ) {
//                                   if (payment["payableAtPropertyController"] ==
//                                       null) {
//                                     payment["payableAtPropertyController"] =
//                                         TextEditingController();
//                                   }
//                                   if (payment["otaPaymentType"] == null) {
//                                     payment["otaPaymentType"] = null;
//                                   }
//                                 }
//
//                                 final payment = paymentEntries[index];
//                                 _ensurePaymentEntryHasControllers(payment);
//
//                                 final bool entryHasAmount =
//                                     (payment["amountController"]
//                                             as TextEditingController)
//                                         .text
//                                         .trim()
//                                         .isNotEmpty;
//                                 final double entryAmount =
//                                     double.tryParse(
//                                       (payment["amountController"]
//                                               as TextEditingController)
//                                           .text
//                                           .replaceAll(',', ''),
//                                     ) ??
//                                     0.0;
//                                 final bool canPayThisEntry =
//                                     !_isProcessing &&
//                                     _hasGuestDetails &&
//                                     entryAmount > 0;
//
//                                 final bool showBankAccountForCardUpiPos =
//                                     payment["paymentMethod"] == "Card" ||
//                                     payment["paymentMethod"] == "UPI" ||
//                                     payment["paymentMethod"] == "POS";
//
//                                 final bool showBankAccountForOta =
//                                     payment["paymentMethod"] == "OTA" &&
//                                     (payment["otaPaymentType"] == "Card" ||
//                                         payment["otaPaymentType"] == "UPI" ||
//                                         payment["otaPaymentType"] == "POS");
//                                 return Container(
//                                   margin: EdgeInsets.only(bottom: 10.h),
//                                   width: double.infinity,
//                                   decoration: BoxDecoration(
//                                     color: Colors.white,
//                                     borderRadius: BorderRadius.circular(8.r),
//                                   ),
//                                   padding: EdgeInsets.symmetric(
//                                     horizontal: 12.w,
//                                     vertical: 10.h,
//                                   ),
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Row(
//                                         mainAxisAlignment:
//                                             MainAxisAlignment.spaceBetween,
//                                         children: [
//                                           Text(
//                                             "Payment ${index + 1}",
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.w600,
//                                               fontSize: isTablet ? 8.sp : 12.sp,
//                                               color: const Color(0xFF000000),
//                                             ),
//                                           ),
//
//                                           Row(
//                                             children: [
//                                               if (payment["paymentMethod"] !=
//                                                       null &&
//                                                   payment["isLocked"] != true)
//                                                 GestureDetector(
//                                                   onTap: () {
//                                                     setState(() {
//                                                       payment["paymentMethod"] =
//                                                           null;
//                                                       payment["otaPaymentType"] =
//                                                           null;
//                                                       payment["selectedBankAccount"] =
//                                                           null;
//                                                       payment["selectedAccountId"] =
//                                                           null;
//                                                     });
//                                                   },
//                                                   child: Icon(
//                                                     Icons.clear,
//                                                     size: isTablet
//                                                         ? 10.sp
//                                                         : 18.sp,
//                                                     color: Colors.red,
//                                                     weight: 900,
//                                                   ),
//                                                 ),
//
//                                               SizedBox(width: 8.w),
//                                               if (paymentEntries.length > 1 &&
//                                                   payment["isLocked"] != true)
//                                                 GestureDetector(
//                                                   onTap: () {
//                                                     setState(() {
//                                                       paymentEntries.removeAt(
//                                                         index,
//                                                       );
//                                                     });
//                                                   },
//                                                   child: Image.asset(
//                                                     'assets/images/resclose.png',
//                                                     width: isTablet
//                                                         ? 12.w
//                                                         : 18.w,
//                                                     height: isTablet
//                                                         ? 12.h
//                                                         : 18.h,
//                                                     fit: BoxFit.contain,
//                                                     color: Colors.black,
//                                                   ),
//                                                 ),
//                                             ],
//                                           ),
//                                         ],
//                                       ),
//                                       SizedBox(height: 8.h),
//                                       buildHypenLabeledField(
//                                         "Amount",
//                                         "--Enter Amount--",
//                                         hintImagePath:
//                                             'assets/images/first_name.png',
//                                         controller: payment["amountController"],
//                                         labelColor: const Color(0xff3A3C43),
//                                         keyboardType: TextInputType.number,
//                                         readOnly: payment["isLocked"] == true,
//                                         hintColor: const Color(0xff6F7176),
//                                         labelFontWeight: FontWeight.w600,
//                                         onChanged: (value) {
//                                           final amount = double.tryParse(value);
//                                           final totalDue =
//                                               _effectivePaymentLimit -
//                                               paymentEntries
//                                                   .where((p) => p != payment)
//                                                   .fold<double>(
//                                                     0.0,
//                                                     (sum, p) =>
//                                                         sum +
//                                                         (double.tryParse(
//                                                               (p["amountController"]
//                                                                       as TextEditingController)
//                                                                   .text
//                                                                   .replaceAll(
//                                                                     ',',
//                                                                     '',
//                                                                   ),
//                                                             ) ??
//                                                             0.0),
//                                                   );
//                                           if (amount != null &&
//                                               amount > totalDue) {
//                                             final controller =
//                                                 payment["amountController"]
//                                                     as TextEditingController;
//                                             controller.text = totalDue
//                                                 .toStringAsFixed(2);
//                                             controller.selection =
//                                                 TextSelection.fromPosition(
//                                                   TextPosition(
//                                                     offset:
//                                                         controller.text.length,
//                                                   ),
//                                                 );
//                                             ToastService.showError(
//                                               context,
//                                               "Amount cannot be more than total due.",
//                                             );
//                                           }
//                                           setState(() {});
//                                         },
//                                       ),
//                                       SizedBox(height: 6.h),
//                                       Consumer<PaymentMethodProvider>(
//                                         builder: (context, paymentMethodProvider, _) {
//                                           if (paymentMethodProvider
//                                               .isAllStatusLoading) {
//                                             return Center(
//                                               child: SizedBox(
//                                                 width: 20.w,
//                                                 height: 20.h,
//                                                 child:
//                                                     const CircularProgressIndicator(
//                                                       strokeWidth: 2,
//                                                     ),
//                                               ),
//                                             );
//                                           }
//
//                                           final paymentMethods =
//                                               paymentMethodProvider
//                                                   .activePaymentMethods;
//
//                                           if (paymentMethods.isEmpty) {
//                                             return Center(
//                                               child: Text(
//                                                 'Loading payment methods...',
//                                                 style: TextStyle(
//                                                   fontSize: isTablet
//                                                       ? 8.sp
//                                                       : 12.sp,
//                                                 ),
//                                               ),
//                                             );
//                                           }
//
//                                           final paymentMethodItems =
//                                               paymentMethods
//                                                   .map((method) => method.name)
//                                                   .toList();
//
//                                           return buildDirectWalkInDropdown(
//                                             label: "Payment Method",
//                                             value: payment["paymentMethod"],
//                                             items: paymentMethodItems,
//                                             onChanged: (v) => setState(() {
//                                               payment["paymentMethod"] = v;
//                                               if (v != "OTA") {
//                                                 payment["otaPaymentType"] =
//                                                     null;
//                                               }
//                                             }),
//                                             enabled:
//                                                 payment["isLocked"] != true,
//                                             iconPath:
//                                                 'assets/images/email_icons.png',
//                                             labelFontSize: isTablet
//                                                 ? 8.sp
//                                                 : 12.5.sp,
//                                             arrowIconSize: isTablet
//                                                 ? 10.sp
//                                                 : 20.sp,
//                                             labelFontWeight: FontWeight.w600,
//                                           );
//                                         },
//                                       ),
//                                       // if (payment["paymentMethod"] ==
//                                       //     "OTA") ...[
//                                       //   SizedBox(height: 8.h),
//                                       //
//                                       //   buildDirectWalkInDropdown(
//                                       //     label: "OTA Payment",
//                                       //     value: payment["otaPaymentType"],
//                                       //     items: const [
//                                       //       'Prepaid with OTA',
//                                       //       'Cash',
//                                       //       'Card',
//                                       //       'POS',
//                                       //       'UPI',
//                                       //     ],
//                                       //     onChanged: (v) {
//                                       //       setState(() {
//                                       //         payment["otaPaymentType"] = v;
//                                       //         if (v == "Prepaid with OTA") {
//                                       //           _payableAtPropertyController
//                                       //               .clear();
//                                       //           _payableAtProperty = 0.0;
//                                       //         }
//                                       //       });
//                                       //       WidgetsBinding.instance
//                                       //           .addPostFrameCallback((_) {
//                                       //             setState(() {});
//                                       //           });
//                                       //     },
//                                       //     enabled: payment["isLocked"] != true,
//                                       //     iconPath:
//                                       //         'assets/images/reservation_payment.png',
//                                       //     labelFontSize: isTablet
//                                       //         ? 8.sp
//                                       //         : 12.5.sp,
//                                       //     arrowIconSize: isTablet
//                                       //         ? 8.sp
//                                       //         : 20.sp,
//                                       //     labelFontWeight: FontWeight.w600,
//                                       //   ),
//                                       //   // if (payment["otaPaymentType"] != null &&
//                                       //   //     payment["otaPaymentType"] !=
//                                       //   //         "Prepaid with OTA")
//                                       //   //   Column(
//                                       //   //     children: [
//                                       //   //       SizedBox(height: 6.h),
//                                       //   //       buildHypenLabeledField(
//                                       //   //         "Payable to Property",
//                                       //   //         "--Enter Amount--",
//                                       //   //         hintImagePath:
//                                       //   //             'assets/images/first_name.png',
//                                       //   //         controller:
//                                       //   //             payment["payableAtPropertyController"],
//                                       //   //         labelColor: const Color(
//                                       //   //           0xff3A3C43,
//                                       //   //         ),
//                                       //   //         keyboardType:
//                                       //   //             TextInputType.number,
//                                       //   //         readOnly:
//                                       //   //             payment["isLocked"] == true,
//                                       //   //         hintColor: const Color(
//                                       //   //           0xff6F7176,
//                                       //   //         ),
//                                       //   //         labelFontWeight:
//                                       //   //             FontWeight.w600,
//                                       //   //         inputFormatters: [
//                                       //   //           FilteringTextInputFormatter.allow(
//                                       //   //             RegExp(r'^\d*\.?\d{0,2}'),
//                                       //   //           ),
//                                       //   //         ],
//                                       //   //         onChanged: (value) {
//                                       //   //           setState(() {});
//                                       //   //         },
//                                       //   //       ),
//                                       //   //     ],
//                                       //   //   ),
//                                       // ],
//                                       if (payment["amountController"]
//                                               .text
//                                               .isNotEmpty &&
//                                           (payment["paymentMethod"] == "Card" ||
//                                               payment["paymentMethod"] ==
//                                                   "UPI") &&
//                                           payment["isLocked"] != true) ...[
//                                         Padding(
//                                           padding: EdgeInsets.only(top: 5.h),
//                                           child: GestureDetector(
//                                             onTap: () async {
//                                               final amtText =
//                                                   (payment["amountController"]
//                                                           as TextEditingController)
//                                                       .text
//                                                       .trim();
//                                               final parsed = double.tryParse(
//                                                 amtText.replaceAll(',', ''),
//                                               );
//                                               if (parsed == null ||
//                                                   parsed <= 0) {
//                                                 ToastService.showError(
//                                                   context,
//                                                   "Please enter a valid amount",
//                                                 );
//
//                                                 return;
//                                               }
//                                               final amountInPaise =
//                                                   (parsed * 100).round();
//                                               // final amountInPaise = 100;
//                                               final razorpayOrderProvider =
//                                                   Provider.of<
//                                                     CreateRazorpayOrderId
//                                                   >(context, listen: false);
//                                               final created =
//                                                   await razorpayOrderProvider
//                                                       .createRazorpayOrderId(
//                                                         amountInPaise,
//                                                       );
//
//                                               if (!created) {
//                                                 final err =
//                                                     razorpayOrderProvider
//                                                         .error ??
//                                                     'Failed to create order';
//                                                 debugPrint(
//                                                   "CreateOrder failed: $err",
//                                                 );
//                                                 ToastService.showError(
//                                                   context,
//                                                   err,
//                                                 );
//
//                                                 return;
//                                               }
//                                               final orderId =
//                                                   razorpayOrderProvider.orderId;
//                                               debugPrint(
//                                                 "CreateOrder succeeded: orderId=$orderId",
//                                               );
//                                               _showPaymentChoiceSheet(
//                                                 amountInPaise: amountInPaise,
//                                                 payEntryIndex: index,
//                                                 orderId: orderId,
//                                               );
//                                             },
//                                             child: Container(
//                                               height: 28.h,
//                                               width: 85.w,
//                                               padding: EdgeInsets.symmetric(
//                                                 horizontal: 6.w,
//                                               ),
//                                               decoration: BoxDecoration(
//                                                 color: const Color(0xFFFF7766),
//                                                 borderRadius:
//                                                     BorderRadius.circular(8.r),
//                                               ),
//                                               child: Row(
//                                                 mainAxisSize: MainAxisSize.min,
//                                                 children: [
//                                                   Image.asset(
//                                                     'assets/images/pointer.png',
//                                                     width: 14.w,
//                                                   ),
//                                                   SizedBox(width: 4.w),
//                                                   Text(
//                                                     "Pay Now",
//                                                     style: TextStyle(
//                                                       color: Colors.white,
//                                                       fontWeight:
//                                                           FontWeight.w600,
//                                                       fontSize: 11.sp,
//                                                     ),
//                                                   ),
//                                                 ],
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                       SizedBox(height: 6.h),
//
//                                       Consumer<AccountsListProvider>(
//                                         builder: (context, provider, _) {
//                                           final activeAccounts = provider
//                                               .accounts
//                                               .where(
//                                                 (account) =>
//                                                     account.status == true,
//                                               )
//                                               .toList();
//                                           final accounts = provider.accounts;
//                                           final currentEntry =
//                                               paymentEntries[index];
//                                           final selectedBankAccount =
//                                               currentEntry["selectedBankAccount"];
//                                           final selectedAccountId =
//                                               currentEntry["selectedAccountId"];
//                                           final shouldShowBankAccount =
//                                               currentEntry["paymentMethod"] ==
//                                                   "Paytm" ||
//                                               currentEntry["paymentMethod"] ==
//                                                   "POS - Indian Bank";
//
//                                           if (!shouldShowBankAccount) {
//                                             return SizedBox.shrink();
//                                           }
//                                           return buildDropdownWithIconSearch<
//                                             AccountModel
//                                           >(
//                                             label: "Bank Account",
//                                             hint: "Select Bank Account",
//                                             isSearchable: true,
//                                             searchHint:
//                                                 "Search by name or account...",
//                                             value: selectedBankAccount,
//                                             iconPath:
//                                                 'assets/images/department.png',
//                                             items: activeAccounts,
//                                             isRequired: true,
//                                             getItemLabel: (acc) {
//                                               final nick = acc.bankNickName
//                                                   ?.trim();
//                                               return nick == null ||
//                                                       nick.isEmpty
//                                                   ? acc.bankAccountNo
//                                                   : "${acc.bankAccountNo} ($nick)";
//                                             },
//                                             onChanged: (acc) {
//                                               setState(() {
//                                                 currentEntry["selectedBankAccount"] =
//                                                     acc;
//                                                 currentEntry["selectedAccountId"] =
//                                                     acc?.accountId;
//                                               });
//                                             },
//                                             showField: _showBankAccountIdField,
//                                             onTapToggle: () {
//                                               setState(() {
//                                                 _showBankAccountIdField =
//                                                     !_showBankAccountIdField;
//                                               });
//                                             },
//                                             searchController:
//                                                 _bankSearchController,
//                                             externalFocusNode:
//                                                 _bankSearchFocusNode,
//                                           );
//                                         },
//                                       ),
//
//                                       buildHypenLabeledField(
//                                         "Reference No",
//                                         "--Enter Reference No--",
//                                         hintImagePath:
//                                             'assets/images/company.png',
//                                         controller: payment["refController"],
//                                         readOnly: payment["isLocked"] == true,
//                                         labelColor: const Color(0xff3A3C43),
//                                         hintColor: const Color(0xff6F7176),
//                                         labelFontWeight: FontWeight.w600,
//                                       ),
//                                     ],
//                                   ),
//                                 );
//                               }),
//                             ),
//                             SizedBox(height: 4.h),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                   if (_isAutofilling)
//                     Positioned.fill(
//                       child: AbsorbPointer(
//                         absorbing: true,
//                         child: Container(
//                           color: Colors.black.withOpacity(0.25),
//                           child: const Center(
//                             child: CircularProgressIndicator(),
//                           ),
//                         ),
//                       ),
//                     ),
//                   if (availabilityProvider.isLoading)
//                     Positioned.fill(
//                       child: Container(
//                         color: Colors.black.withOpacity(0.2),
//                         child: const Center(child: CircularProgressIndicator()),
//                       ),
//                     ),
//                 ],
//               );
//             },
//           ),
//         );
//       },
//     );
//   }
//
//   void _showSignaturePreview(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (_) {
//         return Dialog(
//           insetPadding: EdgeInsets.all(20.w),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12.r),
//           ),
//           child: Container(
//             padding: EdgeInsets.all(16.w),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(12.r),
//               color: Colors.white,
//             ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   "Signature Preview",
//                   style: TextStyle(
//                     fontSize: 15.sp,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 SizedBox(height: 15.h),
//                 Image.memory(
//                   _customerSignatureBytes!,
//                   width: double.infinity,
//                   height: 200.h,
//                   fit: BoxFit.contain,
//                 ),
//                 SizedBox(height: 15.h),
//                 Align(
//                   alignment: Alignment.centerRight,
//                   child: TextButton(
//                     onPressed: () => Navigator.pop(context),
//                     child: Text(
//                       "Close",
//                       style: TextStyle(
//                         color: Color(0xff475CB2),
//                         fontSize: 14.sp,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   void _restoreOriginalRoom(Map<String, dynamic> room) {
//     final originalRoomType = room["originalRoomType"];
//     final originalBasePrice = room["originalBasePrice"];
//
//     if (originalRoomType != null) {
//       setState(() {
//         room["roomType"] = originalRoomType;
//         room["roomNumber"] = null;
//         room["selectedItems"] = null;
//
//         final basePriceCtrl =
//             room["basePriceController"] as TextEditingController?;
//         if (basePriceCtrl != null) {
//           basePriceCtrl.text = originalBasePrice?.toStringAsFixed(2) ?? '0.00';
//         }
//         room["bookingBasePrice"] = originalBasePrice;
//
//         room["isRoomTypeLocked"] = true;
//       });
//
//       _recalculateTotals();
//     }
//   }
//
//   bool _hasEditedGrandTotal = false;
//
//   double get _otaGrandTotal {
//     return (widget.booking.grandTotal ?? 0).toDouble();
//   }
//
//   Widget _buildBottomNav(CheckAvailablityBybranchProvider provider) {
//     final bool isTablet = ScreenUtil().screenWidth > 600;
//     if (checkInDate == null || checkOutDate == null) {
//       return const SizedBox.shrink();
//     }
//     final nights = calculateCorrectNights(checkInDate!, checkOutDate!);
//     final int effectiveNights = isotabooking == true ? 1 : nights;
//     double roomsBaseTotal = 0.0;
//     // double totalDiscount = 0.0;
//     double addonsTotal = 0.0;
//     double servicesTotal = 0.0;
//     double packagesTotal = 0.0;
//     double roomTaxTotal = 0.0;
//     double addonsBaseTotal = 0.0;
//     double servicesBaseTotal = 0.0;
//     double packagesBaseTotal = 0.0;
//     final Map<String, Map<String, dynamic>> grouped = {};
//     final List<Map<String, dynamic>> displayedAddOns = [];
//     final List<Map<String, dynamic>> displayedServices = [];
//     final List<Map<String, dynamic>> displayedPackages = [];
//
//     for (var room in roomDetails) {
//       if (room["roomType"] == null) continue;
//
//       final roomType = (provider.availabilityData?.availableCount ?? [])
//           .firstWhere(
//             (e) => e.roomTypeName == room["roomType"],
//             orElse: () => AvailableByBranchRoomType(
//               roomTypeId: 0,
//               roomTypeName: '',
//               description: '',
//               adultCount: 0,
//               childCount: 0,
//               basePrice: 0.0,
//               discountDetails: [],
//               taxAmount: 0.0,
//               branchId: 0,
//               branchName: '',
//               squareFeet: '',
//               status: false,
//               totalAmount: 0.0,
//               totalAvailableRooms: 0,
//               roomDetails: [],
//               images: [],
//               taxDetails: [],
//               roomTypeAmenity: [],
//               addon: [],
//             ),
//           );
//
//       if (roomType.roomTypeName.isEmpty) continue;
//       if (grouped.containsKey(roomType.roomTypeName)) {
//         grouped[roomType.roomTypeName]!["count"]++;
//       } else {
//         grouped[roomType.roomTypeName] = {"roomType": roomType, "count": 1};
//       }
//
//       final amounts = _computeRoomAmounts(room: room, nights: effectiveNights);
//       final double roomBaseUi = (amounts["baseForNights"] ?? 0.0);
//       final double roomTaxForThisRoom = (amounts["taxAmount"] ?? 0.0);
//
//       roomsBaseTotal += roomBaseUi;
//       roomTaxTotal += roomTaxForThisRoom;
//
//       if (room["selectedItems"] != null) {
//         final items = room["selectedItems"];
//         final addOns = (items["addOns"] ?? []) as List;
//         final services = (items["services"] ?? []) as List;
//         final pkg = items["package"];
//         for (var a in addOns) {
//           final basePrice = (a["price"] ?? 0.0).toDouble();
//           double taxAmount = 0.0;
//
//           if ((a["taxDetails"] as List?)?.isNotEmpty ?? false) {
//             for (var t in a["taxDetails"]) {
//               final pct = (t["taxPercentage"] ?? 0.0).toDouble();
//               taxAmount += (basePrice * pct) / 100;
//             }
//           } else {
//             taxAmount = (a["taxAmount"] ?? 0.0).toDouble();
//           }
//           addonsTotal += basePrice + taxAmount;
//           addonsBaseTotal += basePrice;
//         }
//
//         for (var s in services) {
//           final basePrice = (s["price"] ?? 0.0).toDouble();
//           final int count = (s["count"] ?? 1) as int;
//           double taxAmount = 0.0;
//           if ((s["taxDetails"] as List?)?.isNotEmpty ?? false) {
//             for (var t in s["taxDetails"]) {
//               final pct = (t["taxPercentage"] ?? 0.0).toDouble();
//               taxAmount += ((basePrice * pct) / 100) * count;
//             }
//           } else {
//             taxAmount = (s["taxAmount"] ?? 0.0).toDouble();
//           }
//           servicesTotal += (basePrice * count) + taxAmount;
//           servicesBaseTotal += (basePrice * count);
//         }
//
//         if (pkg != null) {
//           final basePrice = (pkg["price"] ?? 0.0).toDouble();
//           final int personCount = (pkg["personCount"] ?? 1) as int;
//           double taxAmount = 0.0;
//           if ((pkg["taxDetails"] as List?)?.isNotEmpty ?? false) {
//             for (var t in pkg["taxDetails"]) {
//               final pct = (t["taxPercentage"] ?? 0.0).toDouble();
//               taxAmount += ((basePrice * pct) / 100) * personCount;
//             }
//           } else {
//             taxAmount = (pkg["taxAmount"] ?? 0.0).toDouble();
//           }
//           packagesTotal += (basePrice * personCount) + taxAmount;
//           packagesBaseTotal += (basePrice * personCount);
//         }
//       }
//     }
//
//     double baseGrandTotal =
//         roomsBaseTotal +
//         addonsBaseTotal +
//         servicesBaseTotal +
//         packagesBaseTotal;
//     if (baseGrandTotal < 0) baseGrandTotal = 0;
//     double taxTotal =
//         roomTaxTotal +
//         displayedAddOns.fold<double>(
//           0.0,
//           (s, a) => s + (a["taxAmount"] ?? 0.0),
//         ) +
//         displayedServices.fold<double>(
//           0.0,
//           (s, a) => s + (a["taxAmount"] ?? 0.0),
//         ) +
//         displayedPackages.fold<double>(
//           0.0,
//           (s, a) => s + (a["taxAmount"] ?? 0.0),
//         );
//     double calculatedGrand = baseGrandTotal + taxTotal;
//     if (calculatedGrand < 0) calculatedGrand = 0;
//     double effectiveGrandTotal;
//
//     if (isVip) {
//       effectiveGrandTotal = 0.0;
//     } else if (isotabooking == true) {
//       effectiveGrandTotal = _currentGrandTotal;
//     } else {
//       effectiveGrandTotal = calculatedGrand;
//     }
//
//     if (_hasEditedGrandTotal) {
//       effectiveGrandTotal = _grandTotal;
//     }
//
//     if (isotabooking == true) {
//       if (!_hasEditedGrandTotal) {
//         _billTotal = effectiveGrandTotal;
//         _currentGrandTotal = effectiveGrandTotal;
//       }
//     } else {
//       _billTotal = calculatedGrand;
//       _currentGrandTotal = calculatedGrand;
//     }
//
//     if (!_grandTotalFocusNode.hasFocus) {
//       _grandTotalController.text = effectiveGrandTotal.toStringAsFixed(2);
//     }
//
//     final double totalPayments = paymentEntries.fold<double>(0.0, (sum, entry) {
//       try {
//         final TextEditingController? amtCtrl =
//             entry["amountController"] as TextEditingController?;
//         if (amtCtrl == null) return sum;
//         final text = amtCtrl.text.replaceAll(',', '').trim();
//         final val = double.tryParse(text) ?? 0.0;
//         if (val <= 0) return sum;
//         return sum + val;
//       } catch (_) {
//         return sum;
//       }
//     });
//
//     final double payableAtPropertyTotal = paymentEntries.fold<double>(0.0, (
//       sum,
//       entry,
//     ) {
//       try {
//         final TextEditingController? payableCtrl =
//             entry["payableAtPropertyController"] as TextEditingController?;
//         if (payableCtrl == null || payableCtrl.text.trim().isEmpty) return sum;
//         final text = payableCtrl.text.replaceAll(',', '').trim();
//         final val = double.tryParse(text) ?? 0.0;
//         return sum + val;
//       } catch (_) {
//         return sum;
//       }
//     });
//
//     double totalDue = effectiveGrandTotal - totalPayments;
//     if (totalDue < 0) totalDue = 0;
//
//     return SafeArea(
//       child: KeyboardAvoidingWrapper(
//         child: Container(
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(12.r),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.05),
//                 blurRadius: 4,
//                 offset: const Offset(0, -2),
//               ),
//             ],
//           ),
//           padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   ...grouped.entries.map((entry) {
//                     final roomType =
//                         entry.value["roomType"] as AvailableByBranchRoomType;
//                     final count = entry.value["count"] as int;
//                     final nightsText = nights > 1
//                         ? "($nights nights)"
//                         : "($nights night)";
//                     final label = count > 1
//                         ? "$count × ${roomType.roomTypeName} $nightsText"
//                         : "${roomType.roomTypeName} $nightsText";
//                     final roomsOfThisType = roomDetails.where(
//                       (r) => r["roomType"] == roomType.roomTypeName,
//                     );
//                     if (roomsOfThisType.isEmpty) return const SizedBox();
//                     final roomEntry = roomsOfThisType.first;
//                     if (roomEntry["basePriceController"] == null) {
//                       roomEntry["basePriceController"] = TextEditingController(
//                         text:
//                             (roomEntry["bookingBasePrice"] ??
//                                     roomType.basePrice)
//                                 .toStringAsFixed(2),
//                       );
//                     }
//                     final TextEditingController basePriceCtrl =
//                         roomEntry["basePriceController"]
//                             as TextEditingController;
//                     final double currentBasePrice =
//                         double.tryParse(
//                           basePriceCtrl.text.replaceAll(',', '').trim(),
//                         ) ??
//                         roomType.basePrice;
//                     final double totalStayPricePerRoom =
//                         currentBasePrice * effectiveNights;
//                     final double totalBase =
//                         currentBasePrice * effectiveNights * count;
//                     final List bookingTaxes =
//                         (roomEntry["bookingTaxes"] ?? []) as List;
//                     final List<String>? editablePercents =
//                         roomEntry["editableTaxPercentages"] as List<String>?;
//                     double taxTotal = 0.0;
//                     for (int i = 0; i < bookingTaxes.length; i++) {
//                       final tax = bookingTaxes[i];
//                       final double pct =
//                           (editablePercents != null &&
//                               i < editablePercents.length)
//                           ? double.tryParse(editablePercents[i]) ??
//                                 (tax.taxPercentage ?? 0.0)
//                           : (tax.taxPercentage ?? 0.0);
//                       taxTotal +=
//                           (currentBasePrice * effectiveNights * count * pct) /
//                           100;
//                     }
//                     final hasTaxes = bookingTaxes.isNotEmpty;
//                     final expanded =
//                         expandedRoomTypes[roomType.roomTypeName] ?? false;
//
//                     return Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         GestureDetector(
//                           onTap: hasTaxes
//                               ? () => setState(
//                                   () =>
//                                       expandedRoomTypes[roomType.roomTypeName] =
//                                           !expanded,
//                                 )
//                               : null,
//                           behavior: HitTestBehavior.translucent,
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [],
//                           ),
//                         ),
//                       ],
//                     );
//                   }).toList(),
//                   Container(
//                     key: _grandTotalKey,
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           "Grand Total",
//                           style: TextStyle(
//                             fontSize: isTablet ? 8.sp : 14.sp,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                         SizedBox(
//                           width: 100.w,
//                           child: TextFormField(
//                             controller: _grandTotalController,
//                             focusNode: _grandTotalFocusNode,
//                             keyboardType: TextInputType.number,
//                             style: TextStyle(
//                               fontSize: isTablet ? 8.sp : 14.sp,
//                               fontWeight: FontWeight.w700,
//                               color: const Color(0xFF00A651),
//                             ),
//                             textAlign: TextAlign.right,
//                             decoration: const InputDecoration(
//                               border: InputBorder.none,
//                               contentPadding: EdgeInsets.zero,
//                             ),
//                             onChanged: (value) {
//                               final newGrand =
//                                   double.tryParse(value) ?? _billTotal;
//                               setState(() {
//                                 _hasEditedGrandTotal = true;
//                                 _grandTotal = newGrand;
//                                 _currentGrandTotal = newGrand;
//                                 _billTotal = newGrand;
//                               });
//                             },
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   if (totalPayments > 0)
//                     Padding(
//                       padding: EdgeInsets.only(top: 3.h),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             "Total Paid at Check-In",
//                             style: TextStyle(
//                               fontSize: isTablet ? 8.sp : 12.sp,
//                               fontWeight: FontWeight.w600,
//                               color: Colors.black87,
//                             ),
//                           ),
//                           Text(
//                             "₹${totalPayments.toStringAsFixed(2)}",
//                             style: TextStyle(
//                               fontSize: isTablet ? 8.sp : 12.sp,
//                               fontWeight: FontWeight.w600,
//                               color: const Color(0xFF00A651),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   if (_shouldShowPayableAtProperty())
//                     Padding(
//                       padding: EdgeInsets.only(top: 3.h),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             "Payable to Property",
//                             style: TextStyle(
//                               fontSize: isTablet ? 8.sp : 12.sp,
//                               fontWeight: FontWeight.w600,
//                               color: const Color(0xff3A3C43),
//                             ),
//                           ),
//                           SizedBox(
//                             width: 100.w,
//                             child: TextFormField(
//                               controller: _payableAtPropertyController,
//                               keyboardType: TextInputType.number,
//                               style: TextStyle(
//                                 fontSize: isTablet ? 8.sp : 12.sp,
//                                 fontWeight: FontWeight.w600,
//                                 color: const Color(0xff3A3C43),
//                               ),
//                               textAlign: TextAlign.right,
//                               decoration: InputDecoration(
//                                 border: InputBorder.none,
//                                 contentPadding: EdgeInsets.zero,
//                                 hintText: "0.00",
//                                 hintStyle: TextStyle(color: Colors.grey[400]),
//                               ),
//                               onChanged: (value) {
//                                 // Store the value for API
//                                 _payableAtProperty =
//                                     double.tryParse(value) ?? 0.0;
//                               },
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                 ],
//               ),
//               SizedBox(height: 6.h),
//               SizedBox(
//                 width: double.infinity,
//                 height: isTablet ? 30.h : 40.h,
//                 child: ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF75985E),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(8.r),
//                     ),
//                   ),
//                   onPressed: _isProcessing
//                       ? null
//                       : () async {
//                           if (_isAutofilling || !_prefilled) {
//                             ToastService.showError(
//                               context,
//                               "Please wait, loading booking details",
//                             );
//                             return;
//                           }
//                           bool hasValidRoomSelection = roomDetails.any((room) {
//                             final roomType = room["roomType"];
//                             final roomNumber = room["roomNumber"];
//                             return roomType != null &&
//                                 roomType.isNotEmpty &&
//                                 roomNumber != null &&
//                                 roomNumber.isNotEmpty;
//                           });
//
//                           if (!hasValidRoomSelection) {
//                             ToastService.showError(
//                               context,
//                               "Please select room type and room",
//                             );
//                             return;
//                           }
//                           print("STEP 1 - Button pressed");
//
//                           final shouldProceed =
//                               await _showUpdateConfirmationDialog(context);
//                           print("STEP 2 - Dialog result: $shouldProceed");
//
//                           if (!shouldProceed) {
//                             return;
//                           }
//                           setState(() => _isProcessing = true);
//                           print("STEP 3 - Processing started");
//                           print("STEP 4 - Building payload");
//
//                           try {
//                             if (amountFocusNode.hasFocus) {
//                               amountFocusNode.unfocus();
//                               await Future.delayed(
//                                 const Duration(milliseconds: 100),
//                               );
//                             }
//                             if (checkInDate == null || checkOutDate == null) {
//                               ToastService.showError(
//                                 context,
//                                 "Please select Check-In and Check-Out dates",
//                               );
//                               setState(() => _isProcessing = false);
//                               return;
//                             }
//                             if (guestNameController.text.isEmpty) {
//                               ToastService.showError(
//                                 context,
//                                 "Guest name  is  Mandatory",
//                               );
//                               setState(() => _isProcessing = false);
//                               return;
//                             }
//                             final totalGuests = roomDetails.fold<int>(
//                               0,
//                               (sum, room) =>
//                                   sum +
//                                   ((room["adultCount"] ?? 0) as int) +
//                                   ((room["childrenCount"] ?? 0) as int),
//                             );
//
//                             if (totalGuests == 0) {
//                               ToastService.showError(
//                                 context,
//                                 'Please select at least one adult or child.',
//                               );
//                               setState(() => _isProcessing = false);
//                               return;
//                             }
//                             if (guestMobileController.text.isEmpty) {
//                               ToastService.showError(
//                                 context,
//                                 "Mobile number is  Mandatory",
//                               );
//                               setState(() => _isProcessing = false);
//                               return;
//                             }
//
//                             final totalRooms =
//                                 int.tryParse(noOfRoomsController.text) ?? 0;
//                             final totalAdults = roomDetails.fold<int>(
//                               0,
//                               (sum, room) =>
//                                   sum + ((room["adultCount"] ?? 0) as int),
//                             );
//                             final totalChildren = roomDetails.fold<int>(
//                               0,
//                               (sum, room) =>
//                                   sum + ((room["childrenCount"] ?? 0) as int),
//                             );
//
//                             final subTotal =
//                                 roomsBaseTotal +
//                                 addonsBaseTotal +
//                                 servicesBaseTotal +
//                                 packagesBaseTotal;
//                             final taxTotal =
//                                 roomTaxTotal +
//                                 displayedAddOns.fold<double>(
//                                   0.0,
//                                   (sum, a) => sum + (a["taxAmount"] ?? 0.0),
//                                 ) +
//                                 displayedServices.fold<double>(
//                                   0.0,
//                                   (sum, s) => sum + (s["taxAmount"] ?? 0.0),
//                                 ) +
//                                 displayedPackages.fold<double>(
//                                   0.0,
//                                   (sum, p) => sum + (p["taxAmount"] ?? 0.0),
//                                 );
//                             final grandTotalApi = subTotal + taxTotal;
//                             final double effectiveGrandTotalApi = isVip
//                                 ? 0.0
//                                 : (_hasEditedGrandTotal
//                                       ? _grandTotal
//                                       : (isotabooking == true
//                                             ? _otaGrandTotal
//                                             : grandTotalApi));
//                             List<GuestDocument> guestDocuments = [];
//                             for (PlatformFile file in _selectedFiles) {
//                               try {
//                                 final fileBytes = file.bytes;
//                                 if (fileBytes != null) {
//                                   final documentBase64 =
//                                       "${getMimePrefix(file)}${base64Encode(fileBytes)}";
//                                   final fileSize = file.size;
//                                   guestDocuments.add(
//                                     GuestDocument(
//                                       guestDocumentId: null,
//                                       size: fileSize.toDouble(),
//                                       documentType: selectedIdProof ?? "",
//                                       idNumber: idNumberController.text
//                                           .toString(),
//                                       document: documentBase64,
//                                     ),
//                                   );
//                                 }
//                               } catch (e) {}
//                             }
//                             if (guestDocuments.isEmpty) {
//                               guestDocuments.add(
//                                 GuestDocument(
//                                   guestDocumentId: null,
//                                   size: null,
//                                   documentType: selectedIdProof ?? "",
//                                   idNumber: idNumberController.text.trim(),
//                                   document: "",
//                                 ),
//                               );
//                             }
//                             if (selectedDate != null &&
//                                 dateController.text.trim().isEmpty) {
//                               dateController.text =
//                                   "${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}";
//                             }
//                             for (int i = 0; i < paymentEntries.length; i++) {
//                               final entry = paymentEntries[i];
//                               final amountText = entry["amountController"].text
//                                   .trim();
//                               final amount = double.tryParse(amountText) ?? 0.0;
//                               final method = entry["paymentMethod"];
//                               final refNo = entry["refController"].text.trim();
//
//                               if (isotabooking == true) {
//                                 if (method != null && method.isNotEmpty) {
//                                   if (amount <= 0) {
//                                     ToastService.showError(
//                                       context,
//                                       "Please enter a valid amount for Payment ${i + 1}.",
//                                     );
//                                     setState(() => _isProcessing = false);
//                                     return;
//                                   }
//                                 }
//                               }
//
//                               if (amount > 0 && _requiresBankAccount(method)) {
//                                 final selectedAccountId =
//                                     entry["selectedAccountId"];
//                                 if (selectedAccountId == null) {
//                                   ToastService.showError(
//                                     context,
//                                     "Please select bank account for Payment ${i + 1}.",
//                                   );
//                                   setState(() => _isProcessing = false);
//                                   return;
//                                 }
//                               }
//                               if (_shouldShowPayableAtProperty()) {
//                                 final val =
//                                     double.tryParse(
//                                       _payableAtPropertyController.text
//                                           .replaceAll(',', '')
//                                           .trim(),
//                                     ) ??
//                                     0.0;
//                                 if (val <= 0) {
//                                   ToastService.showError(
//                                     context,
//                                     "Please enter Payable to Property amount",
//                                   );
//                                   setState(() => _isProcessing = false);
//                                   return;
//                                 }
//                                 _payableAtProperty = val;
//                               }
//
//                               if (amount > 0 &&
//                                   (method == null || method.isEmpty)) {
//                                 ToastService.showError(
//                                   context,
//                                   "Please select a payment method for Payment ${i + 1}.",
//                                 );
//                                 setState(() => _isProcessing = false);
//                                 return;
//                               }
//
//                               final totalPaymentsCheck = paymentEntries
//                                   .fold<double>(
//                                     0.0,
//                                     (sum, entry) =>
//                                         sum +
//                                         (double.tryParse(
//                                               entry["amountController"].text,
//                                             ) ??
//                                             0.0),
//                                   );
//                               final double paymentLimit =
//                                   _effectivePaymentLimit;
//                               if (totalPaymentsCheck > paymentLimit) {
//                                 ToastService.showError(
//                                   context,
//                                   "Total payments cannot exceed ₹${paymentLimit.toStringAsFixed(2)}",
//                                 );
//                                 setState(() => _isProcessing = false);
//                                 return;
//                               }
//                             }
//
//                             final totalPaidAmount = paymentEntries.fold<double>(
//                               0.0,
//                               (sum, entry) =>
//                                   sum +
//                                   (double.tryParse(
//                                         entry["amountController"].text,
//                                       ) ??
//                                       0.0),
//                             );
//                             String paymentStatus;
//                             final double statusLimit = _effectivePaymentLimit;
//
//                             if (isVip) {
//                               paymentStatus = "Paid";
//                             } else if (totalPaidAmount <= 0) {
//                               paymentStatus = "pending";
//                             } else if (totalPaidAmount >= statusLimit) {
//                               paymentStatus = "Paid";
//                             } else {
//                               paymentStatus = "partial";
//                             }
//
//                             final selectedBranchProvider =
//                                 Provider.of<SelectedBranchProvider>(
//                                   context,
//                                   listen: false,
//                                 );
//                             final branchId = int.tryParse(
//                               selectedBranchProvider.selectedBranchId ?? '',
//                             );
//                             if (branchId == null) {
//                               ToastService.showError(
//                                 context,
//                                 "Please select a branch before creating an employee type.",
//                               );
//                               setState(() => _isProcessing = false);
//                               return;
//                             }
//
//                             final List<NewUpdateRoomDetail> newRoomDetails = [];
//                             for (var room in roomDetails) {
//                               if (room["roomType"] == null) continue;
//                               final roomType =
//                                   (provider.availabilityData?.availableCount ??
//                                           [])
//                                       .firstWhere(
//                                         (e) =>
//                                             e.roomTypeName == room["roomType"],
//                                         orElse: () => AvailableByBranchRoomType(
//                                           roomTypeId: 0,
//                                           roomTypeName: '',
//                                           description: '',
//                                           adultCount: 0,
//                                           childCount: 0,
//                                           basePrice: 0.0,
//                                           discountDetails: [],
//                                           taxAmount: 0.0,
//                                           branchId: 0,
//                                           branchName: '',
//                                           squareFeet: '',
//                                           status: false,
//                                           totalAmount: 0.0,
//                                           totalAvailableRooms: 0,
//                                           roomDetails: [],
//                                           images: [],
//                                           taxDetails: [],
//                                           roomTypeAmenity: [],
//                                           addon: [],
//                                         ),
//                                       );
//                               if (roomType.roomTypeId == 0) continue;
//                               final roomDetail = roomType.roomDetails
//                                   .firstWhere(
//                                     (d) => d.roomNo == room["roomNumber"],
//                                     orElse: () => AvailableByBranchRoomDetail(
//                                       roomId: 0,
//                                       roomNo: '',
//                                       roomStatusId: 0,
//                                       roomStatus: '',
//                                     ),
//                                   );
//                               final amounts = _computeRoomAmounts(
//                                 room: room,
//                                 nights: effectiveNights,
//                               );
//                               final basePriceForApi =
//                                   amounts["unitAfterAdditional"] ?? 0.0;
//                               final totalTaxForApi =
//                                   amounts["taxAmount"] ?? 0.0;
//                               final totalRoomPriceForApi =
//                                   amounts["total"] ?? 0.0;
//
//                               NewUpdateAddOnDetails? addOnDetails;
//                               final selectedItems = room["selectedItems"];
//                               if (selectedItems != null &&
//                                   selectedItems["addOns"] != null) {
//                                 final List addOns =
//                                     selectedItems["addOns"] ?? [];
//                                 if (addOns.isNotEmpty) {
//                                   final firstAddOn = addOns.first;
//                                   final addOnTitle = firstAddOn["title"];
//                                   final matchedAddOn = roomType.addon
//                                       .firstWhere(
//                                         (a) => a.addOnName == addOnTitle,
//                                         orElse: () =>
//                                             AvailableByBranchAddOnModel(
//                                               addOnId: 0,
//                                               addOnName: '',
//                                               description: '',
//                                               price: 0.0,
//                                               addOnTaxAmount: 0.0,
//                                               totalPrice: 0.0,
//                                               roomPricewithExcludedTax: 0.0,
//                                               totalPriceWithRoom: 0.0,
//                                               tax: [],
//                                             ),
//                                       );
//                                   if (matchedAddOn.addOnId != 0) {
//                                     final addOnTaxDetails = matchedAddOn.tax
//                                         .map(
//                                           (t) => NewUpdateAddOnTaxDetail(
//                                             taxId: t.taxId,
//                                             taxName: t.taxName,
//                                             taxPercentage: t.taxPercentage,
//                                             taxAmount: t.taxAmount,
//                                           ),
//                                         )
//                                         .toList();
//                                     final addOnTaxTotal = addOnTaxDetails
//                                         .fold<double>(
//                                           0.0,
//                                           (s, t) => s + t.taxAmount,
//                                         );
//                                     final addOnTotalWithTax =
//                                         matchedAddOn.price + addOnTaxTotal;
//                                     final int? bookingAddOnMapId = (() {
//                                       final v = firstAddOn["bookingAddOnMapId"];
//                                       if (v == null) return null;
//                                       if (v is int) return v;
//                                       return int.tryParse(v.toString());
//                                     })();
//                                     addOnDetails = NewUpdateAddOnDetails(
//                                       addOnId: matchedAddOn.addOnId,
//                                       basePrice: matchedAddOn.price,
//                                       totalPrice: addOnTotalWithTax,
//                                       addOnTaxDetails: addOnTaxDetails,
//                                       bookingAddOnMapId: bookingAddOnMapId,
//                                     );
//                                   }
//                                 }
//                               }
//
//                               List<NewUpdateServiceBookingInfo>? newServices;
//                               if (selectedItems != null &&
//                                   selectedItems["services"] != null) {
//                                 final List services =
//                                     selectedItems["services"] ?? [];
//                                 if (services.isNotEmpty) {
//                                   final serviceProvider =
//                                       Provider.of<GetAllServiceProvider>(
//                                         context,
//                                         listen: false,
//                                       );
//                                   final List<ServiceModel> allServices =
//                                       serviceProvider.serviceList;
//                                   newServices = [];
//                                   for (var s in services) {
//                                     final serviceTitle = s["title"];
//                                     final count = (s["count"] ?? 1) as int;
//                                     final matchedService = allServices
//                                         .firstWhere(
//                                           (srv) =>
//                                               srv.serviceName == serviceTitle,
//                                           orElse: () => ServiceModel(
//                                             serviceId: 0,
//                                             serviceName: '',
//                                             serviceCategoryId: 0,
//                                             serviceCategoryName: '',
//                                             isFreeService: false,
//                                             description: '',
//                                             tax: [],
//                                             serviceCost: 0.0,
//                                             totalPrice: 0.0,
//                                             status: false,
//                                           ),
//                                         );
//                                     if (matchedService.serviceId != 0) {
//                                       final double unitPrice =
//                                           matchedService.serviceCost;
//                                       final List<NewUpdateServiceTaxInfo>
//                                       serviceTaxDetails = matchedService.tax
//                                           .map((t) {
//                                             final taxAmount =
//                                                 (unitPrice *
//                                                     (t.taxPercentage / 100)) *
//                                                 count;
//                                             return NewUpdateServiceTaxInfo(
//                                               taxId: t.taxId,
//                                               taxName: t.taxName,
//                                               taxPercentage: t.taxPercentage,
//                                               taxAmount: taxAmount,
//                                             );
//                                           })
//                                           .toList();
//                                       final double totalTax = serviceTaxDetails
//                                           .fold(
//                                             0.0,
//                                             (sum, t) => sum + t.taxAmount,
//                                           );
//                                       final double totalPrice =
//                                           (unitPrice * count) + totalTax;
//                                       final int? bookingServiceMapId = (() {
//                                         final v = s["bookingServiceMapId"];
//                                         if (v == null) return null;
//                                         if (v is int) return v;
//                                         return int.tryParse(v.toString());
//                                       })();
//                                       newServices.add(
//                                         NewUpdateServiceBookingInfo(
//                                           bookingServiceMapId:
//                                               bookingServiceMapId,
//                                           serviceId: matchedService.serviceId,
//                                           quantity: count,
//                                           basePrice: unitPrice,
//                                           totalPrice: totalPrice,
//                                           serviceTaxDetails: serviceTaxDetails,
//                                         ),
//                                       );
//                                     } else {
//                                       final int serviceIdFromPayload =
//                                           (s["serviceId"] ??
//                                                   s["serviceIdFromApi"] ??
//                                                   0)
//                                               is int
//                                           ? (s["serviceId"] ??
//                                                     s["serviceIdFromApi"] ??
//                                                     0)
//                                                 as int
//                                           : int.tryParse(
//                                                   (s["serviceId"] ??
//                                                           s["serviceIdFromApi"] ??
//                                                           '0')
//                                                       .toString(),
//                                                 ) ??
//                                                 0;
//
//                                       if (serviceIdFromPayload != 0) {
//                                         final double unitPrice =
//                                             (s["price"] ??
//                                                     s["basePrice"] ??
//                                                     0.0)
//                                                 .toDouble();
//                                         final int count =
//                                             (s["count"] ?? 1) as int;
//                                         final serviceTaxDetails =
//                                             ((s["taxDetails"] ?? []) as List)
//                                                 .map((t) {
//                                                   return NewUpdateServiceTaxInfo(
//                                                     taxId:
//                                                         (t["taxId"] ?? 0) is int
//                                                         ? (t["taxId"] ?? 0)
//                                                               as int
//                                                         : int.tryParse(
//                                                                 (t["taxId"] ??
//                                                                         '0')
//                                                                     .toString(),
//                                                               ) ??
//                                                               0,
//                                                     taxName:
//                                                         (t["taxName"] ?? "")
//                                                             .toString(),
//                                                     taxPercentage:
//                                                         ((t["taxPercentage"] ??
//                                                                     0)
//                                                                 as num)
//                                                             .toDouble(),
//                                                     taxAmount:
//                                                         ((t["taxAmount"] ?? 0)
//                                                                 as num)
//                                                             .toDouble(),
//                                                   );
//                                                 })
//                                                 .toList();
//
//                                         final double totalTax =
//                                             serviceTaxDetails.fold(
//                                               0.0,
//                                               (sum, t) => sum + t.taxAmount,
//                                             );
//                                         final double totalPrice =
//                                             (unitPrice * count) + totalTax;
//                                         final int? bookingServiceMapId = (() {
//                                           final v = s["bookingServiceMapId"];
//                                           if (v == null) return null;
//                                           if (v is int) return v;
//                                           return int.tryParse(v.toString());
//                                         })();
//
//                                         newServices.add(
//                                           NewUpdateServiceBookingInfo(
//                                             bookingServiceMapId:
//                                                 bookingServiceMapId,
//                                             serviceId: serviceIdFromPayload,
//                                             quantity: count,
//                                             basePrice: unitPrice,
//                                             totalPrice: totalPrice,
//                                             serviceTaxDetails:
//                                                 serviceTaxDetails,
//                                           ),
//                                         );
//                                       }
//                                     }
//                                   }
//                                 }
//                               }
//                               NewUpdatePackageDetail? newPackage;
//                               if (selectedItems != null &&
//                                   selectedItems["package"] != null) {
//                                 final pkgData = selectedItems["package"];
//                                 final int selectedPackageId =
//                                     pkgData["packageId"] ?? 0;
//                                 if (selectedPackageId != 0) {
//                                   final packageProvider =
//                                       Provider.of<TouristPackageProvider>(
//                                         context,
//                                         listen: false,
//                                       );
//                                   final allPackages =
//                                       packageProvider.touristPackageList;
//                                   final matchedPackage = allPackages.firstWhere(
//                                     (p) => p.packageId == selectedPackageId,
//                                     orElse: () => PackageModel(
//                                       packageId: 0,
//                                       packageName: '',
//                                       branchId: 0,
//                                       branchName: '',
//                                       packageCategoryId: 0,
//                                       packageCategoryName: '',
//                                       numberOfDays: 0,
//                                       maximumNoOfPerson: 0,
//                                       quickItinerary: '',
//                                       packagePricePerPerson: 0.0,
//                                       status: false,
//                                       inclusions: [],
//                                       exclusions: [],
//                                       images: [],
//                                       taxes: [],
//                                       discounts: [],
//                                       taxAmount: 0.0,
//                                       totalAmountWithTax: 0.0,
//                                       itinerary: [],
//                                     ),
//                                   );
//
//                                   if (matchedPackage.packageId != 0) {
//                                     final int totalPersons =
//                                         pkgData["personCount"] ?? 1;
//                                     final packageTaxDetails = matchedPackage
//                                         .taxes
//                                         .map((t) {
//                                           final taxAmount =
//                                               (matchedPackage
//                                                       .packagePricePerPerson *
//                                                   (t.taxPercentage / 100)) *
//                                               totalPersons;
//                                           return NewUpdatePackageTaxDetail(
//                                             taxId: t.taxId,
//                                             taxName: t.taxName,
//                                             taxPercentage: t.taxPercentage,
//                                             taxAmount: taxAmount,
//                                           );
//                                         })
//                                         .toList();
//                                     final double basePrice =
//                                         matchedPackage.packagePricePerPerson *
//                                         totalPersons;
//                                     final double totalTax = packageTaxDetails
//                                         .fold<double>(
//                                           0.0,
//                                           (sum, tax) => sum + tax.taxAmount,
//                                         );
//                                     final double totalWithTax =
//                                         basePrice + totalTax;
//                                     final int? bookingPackageMapId = (() {
//                                       final v = pkgData["bookingPackageMapId"];
//                                       if (v == null) return null;
//                                       if (v is int) return v;
//                                       return int.tryParse(v.toString());
//                                     })();
//                                     newPackage = NewUpdatePackageDetail(
//                                       packageId: matchedPackage.packageId,
//                                       totalNoOfPerson: totalPersons,
//                                       discountPercentage:
//                                           matchedPackage.discounts.isNotEmpty
//                                           ? matchedPackage
//                                                 .discounts
//                                                 .first
//                                                 .discountPercentage
//                                           : 0.0,
//                                       discountPrice:
//                                           matchedPackage.discounts.isNotEmpty
//                                           ? matchedPackage
//                                                 .discounts
//                                                 .first
//                                                 .discountAmount
//                                           : 0.0,
//                                       basePrice:
//                                           matchedPackage.packagePricePerPerson,
//                                       totalPrice: totalWithTax,
//                                       packageTaxDetails: packageTaxDetails,
//                                       bookingPackageMapId: bookingPackageMapId!,
//                                     );
//                                   } else {
//                                     final int totalPersons =
//                                         pkgData["personCount"] ?? 1;
//                                     final double unit =
//                                         (pkgData["price"] ??
//                                                 pkgData["basePrice"] ??
//                                                 0.0)
//                                             .toDouble();
//                                     final List<NewUpdatePackageTaxDetail>
//                                     packageTaxDetails =
//                                         ((pkgData["taxDetails"] ?? []) as List)
//                                             .map<NewUpdatePackageTaxDetail>((
//                                               t,
//                                             ) {
//                                               final dynamic rawId =
//                                                   t["taxId"] ??
//                                                   t["id"] ??
//                                                   t["tax_id"] ??
//                                                   t["taxIdFromApi"];
//                                               final int parsedTaxId = (() {
//                                                 if (rawId == null) return 0;
//                                                 if (rawId is int) return rawId;
//                                                 return int.tryParse(
//                                                       rawId.toString(),
//                                                     ) ??
//                                                     0;
//                                               })();
//                                               final String taxName =
//                                                   (t["taxName"] ?? "")
//                                                       .toString();
//                                               final double taxPercentage =
//                                                   ((t["taxPercentage"] ?? 0)
//                                                           as num)
//                                                       .toDouble();
//                                               final double taxAmount =
//                                                   ((t["taxAmount"] ?? 0) as num)
//                                                       .toDouble();
//                                               return NewUpdatePackageTaxDetail(
//                                                 taxId: parsedTaxId,
//                                                 taxName: taxName,
//                                                 taxPercentage: taxPercentage,
//                                                 taxAmount: taxAmount,
//                                               );
//                                             })
//                                             .toList();
//                                     final double basePrice =
//                                         unit * totalPersons;
//                                     final double totalTax = packageTaxDetails
//                                         .fold<double>(
//                                           0.0,
//                                           (sum, tax) => sum + tax.taxAmount,
//                                         );
//                                     final double totalWithTax =
//                                         basePrice + totalTax;
//                                     final int pkgIdFromPayload =
//                                         selectedPackageId;
//                                     final int? bookingPackageMapId = (() {
//                                       final v = pkgData["bookingPackageMapId"];
//                                       if (v == null) return null;
//                                       if (v is int) return v;
//                                       return int.tryParse(v.toString());
//                                     })();
//                                     newPackage = NewUpdatePackageDetail(
//                                       packageId: pkgIdFromPayload,
//                                       totalNoOfPerson: totalPersons,
//                                       discountPercentage:
//                                           (pkgData["discountPercentage"] ?? 0.0)
//                                               .toDouble(),
//                                       discountPrice:
//                                           (pkgData["discountPrice"] ?? 0.0)
//                                               .toDouble(),
//                                       basePrice: unit,
//                                       totalPrice: totalWithTax,
//                                       packageTaxDetails: packageTaxDetails,
//                                       bookingPackageMapId: bookingPackageMapId!,
//                                     );
//                                   }
//                                 }
//                               }
//                               final bool locked = room["isPriceLocked"] == true;
//                               final entered =
//                                   double.tryParse(
//                                     (room["discountController"]
//                                                 as TextEditingController?)
//                                             ?.text ??
//                                         '0',
//                                   ) ??
//                                   0.0;
//                               final original =
//                                   (room["originalAdditionalDiscount"] ?? 0.0)
//                                       .toDouble();
//                               final additionalDiscountForApi =
//                                   room["isPriceLocked"] == true
//                                   ? (entered - original).clamp(
//                                       0.0,
//                                       double.infinity,
//                                     )
//                                   : entered;
//                               final List<String>? editablePercents =
//                                   room["editableTaxPercentages"]
//                                       as List<String>?;
//                               final List<NewUpdateRoomTaxDetail>
//                               roomTaxDetails = [];
//                               final double baseForNights =
//                                   amounts["baseForNights"] ?? 0.0;
//
//                               if (locked) {
//                                 final List<NewBookingTaxItem> lockedTaxes =
//                                     (room["lockedTaxes"] ?? [])
//                                         as List<NewBookingTaxItem>;
//                                 for (int i = 0; i < lockedTaxes.length; i++) {
//                                   final NewBookingTaxItem tax = lockedTaxes[i];
//                                   double finalTaxAmount = 0.0;
//                                   double finalPct = tax.taxPercentage;
//                                   final List<String>? editableTaxAmounts =
//                                       room["editableTaxAmounts"]
//                                           as List<String>?;
//                                   if (editableTaxAmounts != null &&
//                                       i < editableTaxAmounts.length &&
//                                       editableTaxAmounts[i].isNotEmpty) {
//                                     finalTaxAmount =
//                                         double.tryParse(
//                                           editableTaxAmounts[i],
//                                         ) ??
//                                         0.0;
//                                     if (baseForNights > 0) {
//                                       finalPct =
//                                           (finalTaxAmount / baseForNights) *
//                                           100;
//                                     }
//                                   } else {
//                                     final List<String>? editablePercents =
//                                         room["editableTaxPercentages"]
//                                             as List<String>?;
//                                     finalPct =
//                                         (editablePercents != null &&
//                                             i < editablePercents.length)
//                                         ? double.tryParse(
//                                                 editablePercents[i],
//                                               ) ??
//                                               tax.taxPercentage
//                                         : tax.taxPercentage;
//                                     finalTaxAmount =
//                                         (baseForNights * finalPct) / 100;
//                                   }
//                                   roomTaxDetails.add(
//                                     NewUpdateRoomTaxDetail(
//                                       taxId: tax.taxId,
//                                       taxName: tax.taxName,
//                                       taxPercentage: finalPct,
//                                       taxAmount: finalTaxAmount,
//                                     ),
//                                   );
//                                 }
//                               } else {
//                                 for (
//                                   int i = 0;
//                                   i < roomType.taxDetails.length;
//                                   i++
//                                 ) {
//                                   final AvailableByBranchTaxDetail tax =
//                                       roomType.taxDetails[i];
//                                   double finalTaxAmount = 0.0;
//                                   double finalPct = tax.taxPercentage;
//
//                                   final List<String>? editableTaxAmounts =
//                                       room["editableTaxAmounts"]
//                                           as List<String>?;
//                                   if (editableTaxAmounts != null &&
//                                       i < editableTaxAmounts.length &&
//                                       editableTaxAmounts[i].isNotEmpty) {
//                                     finalTaxAmount =
//                                         double.tryParse(
//                                           editableTaxAmounts[i],
//                                         ) ??
//                                         0.0;
//                                     if (baseForNights > 0) {
//                                       finalPct =
//                                           (finalTaxAmount / baseForNights) *
//                                           100;
//                                     }
//                                   } else {
//                                     final List<String>? editablePercents =
//                                         room["editableTaxPercentages"]
//                                             as List<String>?;
//                                     finalPct =
//                                         (editablePercents != null &&
//                                             i < editablePercents.length)
//                                         ? double.tryParse(
//                                                 editablePercents[i],
//                                               ) ??
//                                               tax.taxPercentage
//                                         : tax.taxPercentage;
//                                     finalTaxAmount =
//                                         (baseForNights * finalPct) / 100;
//                                   }
//                                   roomTaxDetails.add(
//                                     NewUpdateRoomTaxDetail(
//                                       taxId: tax.taxId,
//                                       taxName: tax.taxName,
//                                       taxPercentage: finalPct,
//                                       taxAmount: finalTaxAmount,
//                                     ),
//                                   );
//                                 }
//                               }
//                               final int? bookingRoomMapId = (() {
//                                 final dynamic v =
//                                     room["bookRoomMapId"] ??
//                                     room["bookingRoomMapId"] ??
//                                     room["bookRoomMapIdFromApi"] ??
//                                     prefilledBookingData?.bookRoomMapId;
//                                 if (v == null) return null;
//                                 if (v is int) return v;
//                                 return int.tryParse(v.toString());
//                               })();
//                               debugPrint(
//                                 '[FINAL ROOM API CHECK] '
//                                 'uiBase=${room["bookingBasePrice"]} | '
//                                 'discount=${(room["discountController"] as TextEditingController).text} | '
//                                 'apiBase=${amounts["unitAfterAdditional"]} | '
//                                 'tax=${amounts["taxAmount"]} | '
//                                 'total=${amounts["total"]}',
//                               );
//
//                               newRoomDetails.add(
//                                 NewUpdateRoomDetail(
//                                   roomTypeId: roomType.roomTypeId,
//                                   adultCount: room["adultCount"],
//                                   childCount: room["childrenCount"],
//                                   checkInDate: checkInDate!,
//                                   checkOutDate: checkOutDate!,
//                                   basePrice:
//                                       (amounts["unitAfterAdditional"] ?? 0.0),
//                                   // basePrice: (room["bookingBasePrice"] ?? 0.0),
//                                   roomId: roomDetail.roomId == 0
//                                       ? null
//                                       : roomDetail.roomId,
//                                   roomsNo: roomDetail.roomNo.isEmpty
//                                       ? null
//                                       : roomDetail.roomNo,
//                                   discountPercentage:
//                                       roomType.discountDetails.isNotEmpty
//                                       ? roomType
//                                             .discountDetails
//                                             .first
//                                             .discountPercentage
//                                       : 0.0,
//                                   discountAmount:
//                                       roomType.discountDetails.isNotEmpty
//                                       ? roomType
//                                             .discountDetails
//                                             .first
//                                             .discountAmount
//                                       : 0.0,
//                                   totalPrice: totalRoomPriceForApi,
//                                   roomTaxDetails: roomTaxDetails,
//                                   paidwithProperty: _payableAtProperty > 0
//                                       ? _payableAtProperty
//                                       : null,
//                                   addOnDetails: addOnDetails,
//                                   packageDetail: newPackage,
//                                   serviceDetails: newServices ?? [],
//                                   checkedIn: selectedTab != "Reservation",
//                                   isAdditionalDiscountPercentage: false,
//                                   additionalDiscountValue:
//                                       double.tryParse(
//                                         (room["discountController"]
//                                                     as TextEditingController?)
//                                                 ?.text ??
//                                             '0',
//                                       ) ??
//                                       0.0,
//                                   grandTotal: isVip
//                                       ? 0.0
//                                       : effectiveGrandTotalApi,
//                                   bookRoomMapId: bookingRoomMapId!,
//                                 ),
//                               );
//                             }
//                             final List<NewUpdateGuestDocument> guestDocs = [];
//                             for (PlatformFile file in _selectedFiles) {
//                               try {
//                                 final fileBytes = file.bytes;
//                                 if (fileBytes == null) continue;
//                                 final fileSize = file.size;
//                                 final String documentBase64 =
//                                     "${getMimePrefix(file)}${base64Encode(fileBytes)}";
//                                 guestDocs.add(
//                                   NewUpdateGuestDocument(
//                                     guestDocumentId: 0,
//                                     size: fileSize == 0
//                                         ? null
//                                         : fileSize.toDouble(),
//                                     documentType: selectedIdProof ?? "",
//                                     idNumber: idNumberController.text.trim(),
//                                     document: documentBase64,
//                                     paymentReference: null,
//                                   ),
//                                 );
//                               } catch (_) {}
//                             }
//
//                             final int existingGuestDetailId =
//                                 (prefilledBookingData != null &&
//                                     prefilledBookingData?.customerDetailDto !=
//                                         null)
//                                 ? (prefilledBookingData!
//                                           .customerDetailDto
//                                           .guestDetailId ??
//                                       0)
//                                 : 0;
//                             final int? existingCustomerIdRaw =
//                                 (prefilledBookingData != null &&
//                                     prefilledBookingData?.customerDetailDto !=
//                                         null)
//                                 ? prefilledBookingData!
//                                       .customerDetailDto
//                                       .customerId
//                                 : null;
//                             final int? existingCustomerId =
//                                 (existingCustomerIdRaw == null ||
//                                     existingCustomerIdRaw == 0)
//                                 ? null
//                                 : existingCustomerIdRaw;
//                             final int existingBookRoomMapId =
//                                 prefilledBookingData?.bookRoomMapId ??
//                                 widget.booking.bookRoomMapId;
//                             final int existingBookingId =
//                                 prefilledBookingData?.bookingId ??
//                                 widget.booking.bookingId;
//                             String? guestSignatureBase64;
//                             if (_customerSignatureBytes != null) {
//                               guestSignatureBase64 =
//                                   "data:image/png;base64,${base64Encode(_customerSignatureBytes!)}";
//                             }
//
//                             final List<NewUpdateCustomerDetail>
//                             newCustomerDetails = [
//                               NewUpdateCustomerDetail(
//                                 guestDetailId: existingGuestDetailId,
//                                 customerId: existingCustomerId,
//                                 bookRoomMapId: existingBookRoomMapId,
//                                 bookingId: existingBookingId,
//                                 name: guestNameController.text.trim(),
//                                 gender: "",
//                                 email: guestEmailController.text.trim(),
//                                 mobileNo: guestMobileController.text.trim(),
//                                 specialRequest: "",
//                                 country: "",
//                                 state: "",
//                                 city: "",
//                                 address: notesController.text.trim(),
//                                 dateOfBirth: dateController.text.trim().isEmpty
//                                     ? null
//                                     : dateController.text.trim(),
//                                 guestSignature: guestSignatureBase64,
//                                 primaryGuest: false,
//                                 guestDocuments: guestDocs,
//                                 documentIdsToDelete: _documentIdsToDelete,
//                               ),
//                             ];
//
//                             final List<NewUpdatePaymentDetail>?
//                             newPaymentDetails = paymentEntries
//                                 .where((entry) {
//                                   final amt =
//                                       double.tryParse(
//                                         (entry["amountController"]
//                                                 as TextEditingController)
//                                             .text
//                                             .replaceAll(',', '')
//                                             .trim(),
//                                       ) ??
//                                       0.0;
//                                   final bool isExisting =
//                                       entry["isExisting"] == true;
//                                   return amt > 0 && !isExisting;
//                                 })
//                                 .map((entry) {
//                                   final amt =
//                                       double.tryParse(
//                                         (entry["amountController"]
//                                                 as TextEditingController)
//                                             .text
//                                             .replaceAll(',', '')
//                                             .trim(),
//                                       ) ??
//                                       0.0;
//                                   final method = entry["paymentMethod"] ?? "";
//                                   final ref =
//                                       (entry["refController"]
//                                               as TextEditingController)
//                                           .text
//                                           .trim();
//                                   String? otaPaymentStatus =
//                                       entry["otaPaymentType"]; // Get OTA type
//                                   double? payableAtProperty = null;
//                                   if (method == "OTA") {
//                                     final payableCtrl =
//                                         entry["payableAtPropertyController"]
//                                             as TextEditingController?;
//                                     if (payableCtrl != null &&
//                                         payableCtrl.text.isNotEmpty) {
//                                       payableAtProperty = double.tryParse(
//                                         payableCtrl.text
//                                             .replaceAll(',', '')
//                                             .trim(),
//                                       );
//                                     }
//                                   }
//                                   return NewUpdatePaymentDetail(
//                                     bankAccountId: entry["selectedAccountId"],
//                                     amount: amt,
//                                     paymentType: method,
//                                     otaPaymentStatus: otaPaymentStatus,
//                                     paymentReference: ref.isEmpty ? null : ref,
//                                     paidwithProperty: payableAtProperty,
//                                   );
//                                 })
//                                 .toList();
//
//                             final travelAgentProvider =
//                                 Provider.of<TravelAgentProvider>(
//                                   context,
//                                   listen: false,
//                                 );
//                             int? agentId;
//                             if (selectedAgent != null &&
//                                 selectedAgent!.isNotEmpty) {
//                               try {
//                                 agentId = travelAgentProvider.activeAgents
//                                     .firstWhere(
//                                       (a) => a.agentName == selectedAgent,
//                                     )
//                                     .id;
//                               } catch (_) {
//                                 agentId = null;
//                               }
//                             }
//
//                             final List<File> documentFiles = _selectedFiles
//                                 .where(
//                                   (f) => f.path != null && f.path!.isNotEmpty,
//                                 )
//                                 .map((f) => File(f.path!))
//                                 .toList();
//                             for (final r in newRoomDetails) {
//                               debugPrint(
//                                 '[API PAYLOAD ROOM] '
//                                 'roomTypeId=${r.roomTypeId} | '
//                                 'basePrice=${r.basePrice} | '
//                                 'totalPrice=${r.totalPrice} | '
//                                 'additionalDiscount=${r.additionalDiscountValue} | '
//                                 'tax=${r.roomTaxDetails.map((t) => "${t.taxName}:${t.taxAmount}").toList()}',
//                               );
//                             }
//
//                             final newBookingPayload = NewUpdateBookingModel(
//                               branchId: branchId,
//                               totalAdultCount: totalAdults,
//                               totalChildCount: totalChildren,
//                               totalNoOfRooms: totalRooms,
//                               noOfDays: nights,
//                               source: isotabooking == true
//                                   ? widget
//                                             .booking
//                                             .overAllBookingDetails
//                                             ?.source ??
//                                         "Walk-In"
//                                   : "Walk-In",
//                               isCheckedIn: selectedTab != "Reservation",
//                               checkInDate: checkInDate!,
//                               checkOutDate: checkOutDate!,
//                               roomDetails: newRoomDetails,
//                               customerDetails: newCustomerDetails,
//                               subTotal: subTotal,
//                               grandTotal: effectiveGrandTotalApi,
//                               isDiscountPercentage: false,
//                               discount: 0.0,
//                               specialRequest: widget
//                                   .booking
//                                   .overAllBookingDetails!
//                                   .specialRequest,
//                               totalPaid: totalPaidAmount,
//                               bookedBy: userName,
//                               paymentStatus: paymentStatus,
//                               paymentDetails: newPaymentDetails,
//                               billTo: companyController.text.trim(),
//                               gstNo: gstController.text.trim(),
//                               isVipGuest: isVip,
//                               razorpayOrderId: null,
//                               razorpayPaymentId: null,
//                               razorpaySignature: null,
//                               bookingId: widget.booking.bookingId,
//                               status: true,
//                               agentId: agentId,
//                             );
//                             print("STEP 5 - Calling update API");
//
//                             final newUpdateProvider =
//                                 Provider.of<NewUpdateBookingProvider>(
//                                   context,
//                                   listen: false,
//                                 );
//                             final bool ok = await newUpdateProvider
//                                 .newUpdateBooking(newBookingPayload);
//                             print("STEP 6 - API returned: $ok");
//                             if (ok) {
//                               print("STEP 7 - Navigating to next screen");
//
//                               if (mounted) {
//                                 ToastService.showSuccess(
//                                   context,
//                                   newUpdateProvider.successMessage ??
//                                       'Booking updated successfully.',
//                                 );
//
//                                 final bookingProvider =
//                                     Provider.of<RoomSeparatedBookingProvider>(
//                                       context,
//                                       listen: false,
//                                     );
//                                 bookingProvider.setFilters(
//                                   bookingStatusId: [2],
//                                 );
//                                 print("STEP 7A - Fetch bookings");
//                                 await bookingProvider.fetchBookings();
//                                 print("STEP 7B - Fetch bookings completed");
//
//                                 pushAndRemoveUntilFast(
//                                   context,
//                                   CheckedInReservationListScreen(),
//                                   (route) => false,
//                                   ms: 100,
//                                 );
//                               }
//                             } else {
//                               if (mounted) {
//                                 ToastService.showError(
//                                   context,
//                                   newUpdateProvider.errorMessage ??
//                                       'Failed to update booking.',
//                                 );
//                               }
//                             }
//                             setState(() => _isProcessing = false);
//                           } catch (e) {
//                             print("STEP ERROR - $e");
//                             if (!mounted) return;
//                             ToastService.showError(
//                               context,
//                               "Something went wrong",
//                             );
//                           } finally {
//                             print("STEP FINAL - Processing stopped");
//
//                             if (mounted) {
//                               setState(() => _isProcessing = false);
//                             }
//                           }
//                         },
//                   child: _isProcessing
//                       ? SizedBox(
//                           width: isTablet ? 10.w : 20.w,
//                           height: isTablet ? 10.h : 20.h,
//                           child: const CircularProgressIndicator(
//                             color: Colors.white,
//                             strokeWidth: 2.0,
//                           ),
//                         )
//                       : Text(
//                           selectedTab == "Reservation"
//                               ? "Update Reservation"
//                               : "Update & Check-in",
//                           style: TextStyle(
//                             fontSize: isTablet ? 8.sp : 14.sp,
//                             color: Colors.white,
//                           ),
//                         ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Future<bool> _showUpdateConfirmationDialog(BuildContext context) async {
//     if (isVip) {
//       return true;
//     }
//
//     final provider = Provider.of<CheckAvailablityBybranchProvider>(
//       context,
//       listen: false,
//     );
//
//     // Call tax calculation API first
//     final taxProvider = Provider.of<TaxCalculationProvider>(
//       context,
//       listen: false,
//     );
//
//     setState(() => _isProcessing = true);
//
//     final nights = calculateCorrectNights(checkInDate!, checkOutDate!);
//
//     double totalBaseAmount = 0.0;
//     for (var room in roomDetails) {
//       if (room["roomType"] == null) continue;
//       final amounts = _computeRoomAmounts(room: room, nights: nights);
//       totalBaseAmount += amounts["baseForNights"] ?? 0.0;
//     }
//
//     final double effectiveGrand = _hasEditedGrandTotal
//         ? _grandTotal
//         : _currentGrandTotal;
//
//     final taxModel = PricingModel(
//       price: effectiveGrand,
//       noOfDays: nights,
//       isAdditionalDiscountPercentage: discountAmountController.text.isEmpty
//           ? false
//           : true,
//       additionalDiscountValue:
//           double.tryParse(discountAmountController.text) ?? 0.0,
//       hasGst: gstController.text.isEmpty ? false : true,
//     );
//
//     final taxCalculated = await taxProvider.calculateGst(taxModel);
//
//     setState(() => _isProcessing = false);
//
//     if (!taxCalculated || taxProvider.gstResponse?.data == null) {
//       ToastService.showError(context, "Failed to calculate taxes");
//       return false;
//     }
//
//     final gstData = taxProvider.gstResponse!.data!;
//
//     final bool isTablet = ScreenUtil().screenWidth > 600;
//     final double editedGrandTotal = effectiveGrand;
//     final double unitPrice = nights > 0
//         ? editedGrandTotal / nights
//         : editedGrandTotal;
//
//     final double baseAmount = gstData.baseAmount ?? 0.0;
//     final double cgst = gstData.cgst ?? 0.0;
//     final double sgst = gstData.sgst ?? 0.0;
//     final double igst = gstData.igst ?? 0.0;
//     final double cgstPercentage = gstData.cgstPercentage ?? 0.0;
//     final double sgstPercentage = gstData.sgstPercentage ?? 0.0;
//     final double igstPercentage = gstData.igstPercentage ?? 0.0;
//     final double additionalDiscount = gstData.additionalDiscountValue ?? 0.0;
//     final double grandTotal = gstData.grandTotal ?? editedGrandTotal;
//
//     final bool hasGST = gstController.text.trim().isNotEmpty;
//     final bool hasIGST = igst > 0;
//     final bool hasCGST = cgst > 0;
//     final bool hasSGST = sgst > 0;
//
//     List<Map<String, dynamic>> roomBreakdowns = [];
//
//     for (var room in roomDetails) {
//       if (room["roomType"] == null) continue;
//
//       double roomDiscount = 0.0;
//       final ctrl = room["discountController"];
//       if (ctrl is TextEditingController) {
//         roomDiscount =
//             double.tryParse(ctrl.text.replaceAll(',', '').trim()) ?? 0.0;
//       }
//
//       // Use proportional calculation for each room
//       final Map<String, double> taxComponents = {
//         'IGST': hasIGST ? igst : 0.0,
//         'CGST': hasCGST ? cgst : 0.0,
//         'SGST': hasSGST ? sgst : 0.0,
//       };
//
//       // Calculate room's share of tax based on its proportion of total
//       final double roomTax = (hasIGST ? igst : cgst + sgst);
//
//       roomBreakdowns.add({
//         "roomType": room["roomType"],
//         "roomNumber": room["roomNumber"],
//         "base": baseAmount,
//         "tax": roomTax,
//         "taxComponents": taxComponents,
//         "discount": roomDiscount,
//         "payable": grandTotal,
//         "nights": nights,
//         "hasGST": hasGST,
//         "cgstPercentage": cgstPercentage,
//         "sgstPercentage": sgstPercentage,
//         "igstPercentage": igstPercentage,
//       });
//     }
//
//     double _calculateTotalPayments() {
//       return paymentEntries.fold<double>(
//         0.0,
//         (sum, entry) =>
//             sum +
//             (double.tryParse(
//                   (entry["amountController"] as TextEditingController).text
//                       .replaceAll(',', '')
//                       .trim(),
//                 ) ??
//                 0.0),
//       );
//     }
//
//     double totalPaidAmount = _calculateTotalPayments();
//
//     final bool? proceed = await showDialog<bool>(
//       context: context,
//       barrierDismissible: false,
//       builder: (ctx) {
//         return Dialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16.r),
//           ),
//           backgroundColor: Colors.white,
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(16.r),
//             child: SizedBox(
//               width: MediaQuery.of(context).size.width * 0.98,
//               height: MediaQuery.of(context).size.height * 0.77,
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   // Header
//                   Container(
//                     width: double.infinity,
//                     height: isTablet ? 40.h : 50.h,
//                     decoration: const BoxDecoration(color: Color(0xFF75985E)),
//                     child: Stack(
//                       children: [
//                         Center(
//                           child: Text(
//                             'Update & Check-In Summary',
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: isTablet ? 8.sp : 14.sp,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ),
//                         Positioned(
//                           right: 12.w,
//                           top: 12.h,
//                           child: GestureDetector(
//                             onTap: () => Navigator.of(context).pop(false),
//                             child: Container(
//                               padding: EdgeInsets.all(4.w),
//                               decoration: const BoxDecoration(
//                                 color: Colors.white,
//                                 shape: BoxShape.circle,
//                               ),
//                               child: Icon(
//                                 Icons.close,
//                                 size: isTablet ? 12.sp : 16.sp,
//                                 color: const Color(0xFF75985E),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   Expanded(
//                     child: SingleChildScrollView(
//                       padding: EdgeInsets.all(isTablet ? 12.w : 16.w),
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           // Guest Info Section
//                           _buildSummaryRow(
//                             "Guest:",
//                             guestNameController.text.isEmpty
//                                 ? "Not specified"
//                                 : guestNameController.text,
//                             isTablet,
//                           ),
//                           SizedBox(height: 4.h),
//                           _buildSummaryRow(
//                             "Stay Duration:",
//                             "${nights} night${nights > 1 ? 's' : ''}",
//                             isTablet,
//                           ),
//                           _buildSummaryRow(
//                             "Unit Price/Night:",
//                             "₹${unitPrice.toStringAsFixed(2)}",
//                             isTablet,
//                           ),
//                           SizedBox(height: 4.h),
//                           _buildSummaryRow(
//                             "Check-in:",
//                             DateFormat('dd MMM, yyyy').format(checkInDate!),
//                             isTablet,
//                           ),
//                           SizedBox(height: 4.h),
//                           _buildSummaryRow(
//                             "Check-out:",
//                             DateFormat('dd MMM, yyyy').format(checkOutDate!),
//                             isTablet,
//                           ),
//
//                           // // Show calculated tax rates from API
//                           // if (hasIGST) ...[
//                           //   _buildSummaryRow(
//                           //     "IGST Rate:",
//                           //     "${igstPercentage.toStringAsFixed(2)}%",
//                           //     isTablet,
//                           //   ),
//                           // ] else ...[
//                           //   _buildSummaryRow(
//                           //     "CGST Rate:",
//                           //     "${cgstPercentage.toStringAsFixed(2)}%",
//                           //     isTablet,
//                           //   ),
//                           //   _buildSummaryRow(
//                           //     "SGST Rate:",
//                           //     "${sgstPercentage.toStringAsFixed(2)}%",
//                           //     isTablet,
//                           //   ),
//                           // ],
//                           SizedBox(height: 4.h),
//                           if (hasGST) ...[
//                             _buildSummaryRow(
//                               "Guest GST Number:",
//                               hasGST
//                                   ? gstController.text.trim()
//                                   : "Not provided",
//                               isTablet,
//                             ),
//                           ],
//
//                           SizedBox(height: 5.h),
//                           Text(
//                             "Tax Calculation Summary:",
//                             style: TextStyle(
//                               fontSize: isTablet ? 9.sp : 14.sp,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                           SizedBox(height: 8.h),
//
//                           // Base Amount
//                           Container(
//                             margin: EdgeInsets.only(bottom: 8.h),
//                             padding: EdgeInsets.all(8.w),
//                             decoration: BoxDecoration(
//                               color: const Color(0xFFF9FAFB),
//                               borderRadius: BorderRadius.circular(8.r),
//                               border: Border.all(
//                                 color: const Color(0xFFE5E7EB),
//                               ),
//                             ),
//                             child: Column(
//                               children: [
//                                 _buildPriceRow(
//                                   "Base Amount:",
//                                   baseAmount,
//                                   isTablet,
//                                 ),
//
//                                 if (additionalDiscount > 0)
//                                   _buildPriceRow(
//                                     "Additional Discount:",
//                                     additionalDiscount,
//                                     isTablet,
//                                     isDiscount: true,
//                                   ),
//
//                                 Divider(
//                                   color: const Color(0xFFE5E7EB),
//                                   height: 16.h,
//                                 ),
//
//                                 // Tax Breakdown
//                                 if (hasIGST)
//                                   _buildPriceRow(
//                                     "IGST (${igstPercentage.toStringAsFixed(2)}%):",
//                                     igst,
//                                     isTablet,
//                                   )
//                                 else ...[
//                                   _buildPriceRow(
//                                     "CGST (${cgstPercentage.toStringAsFixed(2)}%):",
//                                     cgst,
//                                     isTablet,
//                                   ),
//                                   _buildPriceRow(
//                                     "SGST (${sgstPercentage.toStringAsFixed(2)}%):",
//                                     sgst,
//                                     isTablet,
//                                   ),
//                                 ],
//
//                                 Divider(
//                                   color: const Color(0xFFE5E7EB),
//                                   height: 16.h,
//                                 ),
//
//                                 _buildPriceRow(
//                                   "Grand Total:",
//                                   grandTotal,
//                                   isTablet,
//                                   isBold: true,
//                                 ),
//                               ],
//                             ),
//                           ),
//
//                           SizedBox(height: 5.h),
//
//                           // Room Breakdown
//                           Text(
//                             "Room Breakdown:",
//                             style: TextStyle(
//                               fontSize: isTablet ? 9.sp : 14.sp,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                           SizedBox(height: 8.h),
//
//                           for (var breakdown in roomBreakdowns)
//                             Container(
//                               margin: EdgeInsets.only(bottom: 8.h),
//                               padding: EdgeInsets.all(8.w),
//                               decoration: BoxDecoration(
//                                 color: const Color(0xFFF9FAFB),
//                                 borderRadius: BorderRadius.circular(8.r),
//                                 border: Border.all(
//                                   color: const Color(0xFFE5E7EB),
//                                 ),
//                               ),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     "${breakdown['roomType']} (Room ${breakdown['roomNumber'] ?? 'N/A'})",
//                                     style: TextStyle(
//                                       fontSize: isTablet ? 8.sp : 12.sp,
//                                       fontWeight: FontWeight.w600,
//                                     ),
//                                   ),
//                                   SizedBox(height: 4.h),
//                                   Row(
//                                     mainAxisAlignment:
//                                         MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       Text(
//                                         "Base Amount:",
//                                         style: TextStyle(
//                                           fontSize: isTablet ? 8.sp : 11.sp,
//                                           color: const Color(0xFF6B7280),
//                                         ),
//                                       ),
//                                       Text(
//                                         "₹${(baseAmount / roomDetails.length).toStringAsFixed(2)}",
//                                         style: TextStyle(
//                                           fontSize: isTablet ? 8.sp : 11.sp,
//                                           fontWeight: FontWeight.w600,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   if (breakdown['discount'] > 0)
//                                     Row(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.spaceBetween,
//                                       children: [
//                                         Text(
//                                           "Discount:",
//                                           style: TextStyle(
//                                             fontSize: isTablet ? 8.sp : 11.sp,
//                                             color: const Color(0xFF10B981),
//                                           ),
//                                         ),
//                                         Text(
//                                           "-₹${breakdown['discount'].toStringAsFixed(2)}",
//                                           style: TextStyle(
//                                             fontSize: isTablet ? 8.sp : 11.sp,
//                                             color: const Color(0xFF10B981),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   SizedBox(height: 4.h),
//                                   Row(
//                                     mainAxisAlignment:
//                                         MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       Text(
//                                         "Tax:",
//                                         style: TextStyle(
//                                           fontSize: isTablet ? 8.sp : 11.sp,
//                                           color: const Color(0xFF6B7280),
//                                         ),
//                                       ),
//                                       Text(
//                                         "₹${(breakdown['tax'] / roomDetails.length).toStringAsFixed(2)}",
//                                         style: TextStyle(
//                                           fontSize: isTablet ? 8.sp : 11.sp,
//                                           fontWeight: FontWeight.w600,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//
//                                   if (totalPaidAmount > 0) ...[
//                                     _buildPriceRow(
//                                       "Total Paid:",
//                                       totalPaidAmount,
//                                       isTablet,
//                                       isBold: false,
//                                     ),
//                                     _buildPriceRow(
//                                       isVip ? "VIP Guest (Free)" : "Net Due:",
//                                       isVip
//                                           ? 0.0
//                                           : (grandTotal - totalPaidAmount),
//                                       isTablet,
//                                       isBold: true,
//                                     ),
//                                   ] else if (!isVip) ...[
//                                     _buildPriceRow(
//                                       "Net Due:",
//                                       grandTotal,
//                                       isTablet,
//                                       isBold: true,
//                                     ),
//                                   ] else ...[
//                                     _buildPriceRow(
//                                       "VIP Guest (Free)",
//                                       0.0,
//                                       isTablet,
//                                       isBold: true,
//                                     ),
//                                   ],
//                                 ],
//                               ),
//                             ),
//
//                           SizedBox(height: 10.h),
//
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: TextButton(
//                                   onPressed: () =>
//                                       Navigator.of(context).pop(false),
//                                   style: TextButton.styleFrom(
//                                     backgroundColor: const Color(0xFFF5F5F5),
//                                     shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(8.r),
//                                     ),
//                                     padding: EdgeInsets.symmetric(
//                                       vertical: isTablet ? 8.h : 12.h,
//                                     ),
//                                   ),
//                                   child: Text(
//                                     'Cancel',
//                                     style: TextStyle(
//                                       fontSize: isTablet ? 8.sp : 13.sp,
//                                       fontWeight: FontWeight.w600,
//                                       color: const Color(0xFF3A3C43),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                               SizedBox(width: 12.w),
//                               Expanded(
//                                 child: ElevatedButton(
//                                   onPressed: () =>
//                                       Navigator.of(context).pop(true),
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: const Color(0xFF75985E),
//                                     shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(8.r),
//                                     ),
//                                     padding: EdgeInsets.symmetric(
//                                       vertical: isTablet ? 8.h : 12.h,
//                                     ),
//                                     elevation: 0,
//                                   ),
//                                   child: Text(
//                                     'Check-In',
//                                     style: TextStyle(
//                                       fontSize: isTablet ? 8.sp : 13.sp,
//                                       fontWeight: FontWeight.w600,
//                                       color: Colors.white,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//
//     return proceed ?? false;
//   }
//
//   Widget _buildSummaryRow(String label, String value, bool isTablet) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: isTablet ? 8.sp : 13.sp,
//             color: const Color(0xFF6B7280),
//           ),
//         ),
//         Text(
//           value,
//           style: TextStyle(
//             fontSize: isTablet ? 8.sp : 13.sp,
//             fontWeight: FontWeight.w600,
//             color: const Color(0xFF111827),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildPriceRow(
//     String label,
//     double amount,
//     bool isTablet, {
//     bool isDiscount = false,
//     bool isBold = false,
//   }) {
//     return Padding(
//       padding: EdgeInsets.only(top: 2.h),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: isTablet ? 8.sp : 12.sp,
//               color: isDiscount
//                   ? const Color(0xFF10B981)
//                   : const Color(0xFF6B7280),
//               fontWeight: isBold ? FontWeight.w500 : FontWeight.normal,
//             ),
//           ),
//           Text(
//             "${isDiscount ? '-₹' : '₹'}${amount.toStringAsFixed(2)}",
//             style: TextStyle(
//               fontSize: isTablet ? 8.sp : 12.sp,
//               color: isDiscount
//                   ? const Color(0xFF10B981)
//                   : const Color(0xFF111827),
//               fontWeight: isBold ? FontWeight.w500 : FontWeight.normal,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Future<void> openSelectedFile() async {
//     final ImagePicker picker = ImagePicker();
//     final XFile? image = await picker.pickImage(
//       source: ImageSource.camera,
//       preferredCameraDevice: CameraDevice.rear,
//     );
//     if (image != null) {
//       setState(() {
//         final file = File(image.path);
//         _selectedFiles = [
//           PlatformFile(
//             name: image.name,
//             path: image.path,
//             size: file.lengthSync(),
//             bytes: file.readAsBytesSync(),
//           ),
//         ];
//       });
//     }
//   }
//
//   void _updateTaxControllersForRoom(
//     Map<String, dynamic> room,
//     String basePriceText,
//     int nights,
//     int count,
//   ) {
//     final double basePrice =
//         double.tryParse(basePriceText.replaceAll(',', '').trim()) ??
//         (room["bookingBasePrice"] ?? 0.0).toDouble();
//
//     final List bookingTaxes = (room["bookingTaxes"] ?? []) as List;
//     final List<String>? editablePercents =
//         room["editableTaxPercentages"] as List<String>?;
//     final List<TextEditingController>? taxAmountControllers =
//         room["taxAmountControllers"] as List<TextEditingController>?;
//
//     if (taxAmountControllers != null) {
//       for (int i = 0; i < bookingTaxes.length; i++) {
//         if (i < taxAmountControllers.length) {
//           final tax = bookingTaxes[i];
//           final double pct =
//               (editablePercents != null && i < editablePercents.length)
//               ? double.tryParse(editablePercents[i]) ??
//                     (tax.taxPercentage ?? 0.0)
//               : (tax.taxPercentage ?? 0.0);
//
//           final double newTaxAmount = (basePrice * nights * count * pct) / 100;
//
//           taxAmountControllers[i].text = newTaxAmount.toStringAsFixed(2);
//
//           final List<String>? editableTaxAmounts =
//               room["editableTaxAmounts"] as List<String>?;
//           if (editableTaxAmounts != null && i < editableTaxAmounts.length) {
//             editableTaxAmounts[i] = newTaxAmount.toStringAsFixed(2);
//           }
//         }
//       }
//     }
//   }
//
//   void _startQrPolling({required String qrId, required int payEntryIndex}) {
//     _stopQrPolling();
//     _currentQrId = qrId;
//     _qrPollingAttempts = 0;
//     _isPollingInProgress = false;
//
//     debugPrint(
//       '[QR Poll] start qrId=$qrId interval=${_qrPollingInterval.inSeconds}s maxAttempts=$_qrMaxPollingAttempts',
//     );
//
//     _qrPollingTimer = Timer.periodic(_qrPollingInterval, (timer) async {
//       if (_isPollingInProgress) {
//         debugPrint(
//           '[QR Poll] skipping attempt because previous poll still running',
//         );
//         return;
//       }
//       _isPollingInProgress = true;
//
//       _qrPollingAttempts++;
//       debugPrint('[QR Poll] attempt #$_qrPollingAttempts for qrId=$qrId');
//
//       try {
//         final statusProvider = Provider.of<GetPaymentStatusProvider>(
//           context,
//           listen: false,
//         );
//         final ok = await statusProvider.fetchPaymentStatus(qrCodeId: qrId);
//         debugPrint('[QR Poll] fetchPaymentStatus returned ok=$ok');
//
//         if (ok && statusProvider.paymentStatus != null) {
//           final rawStatus = statusProvider.paymentStatus!.status ?? '';
//           final paidAt = statusProvider.paymentStatus!.paidAt;
//           debugPrint(
//             '[QR Poll] paymentStatus: status="$rawStatus" paidAt="$paidAt"',
//           );
//
//           final statusLower = rawStatus.toLowerCase();
//           final paid =
//               statusLower.contains('paid') ||
//               statusLower.contains('success') ||
//               statusLower.contains('captured') ||
//               statusLower.contains('completed');
//
//           if (paid) {
//             debugPrint(
//               '[QR Poll] PAYMENT DETECTED for qrId=$qrId (attempt=$_qrPollingAttempts)',
//             );
//
//             final entry = paymentEntries.asMap().containsKey(payEntryIndex)
//                 ? paymentEntries[payEntryIndex]
//                 : null;
//             if (entry != null) {
//               final refController =
//                   entry["refController"] as TextEditingController?;
//               if (refController != null) {
//                 refController.text = qrId;
//                 debugPrint(
//                   '[QR Poll] set refController for entry $payEntryIndex to "${refController.text}"',
//                 );
//               }
//               entry["paymentMethod"] ??= entry["paymentMethod"];
//               entry["isLocked"] = true;
//               if (mounted) {
//                 setState(() {});
//               }
//             }
//
//             if (mounted && _isQrDialogOpen) {
//               try {
//                 final didPop = Navigator.of(
//                   context,
//                   rootNavigator: true,
//                 ).canPop();
//                 debugPrint(
//                   '[QR Poll] rootNavigator.canPop() = $didPop; attempting pop() for expiry',
//                 );
//                 Navigator.of(context, rootNavigator: true).pop();
//                 debugPrint(
//                   '[QR Poll] Navigator.pop() called for expiry qrId=$qrId',
//                 );
//               } catch (e) {
//                 debugPrint('[QR Poll] Navigator.pop() failed on expiry: $e');
//                 try {
//                   Navigator.of(context).pop();
//                   debugPrint(
//                     '[QR Poll] fallback Navigator.pop() called for expiry qrId=$qrId',
//                   );
//                 } catch (e2) {
//                   debugPrint(
//                     '[QR Poll] fallback Navigator.pop() failed on expiry: $e2',
//                   );
//                 }
//               }
//             } else {
//               debugPrint('[QR Poll] dialog not open at expiry; skipping pop');
//             }
//
//             try {
//               await _removePendingQrIdAndPersist(payEntryIndex);
//               debugPrint(
//                 '[QR Poll] removed persisted entry for payIndex=$payEntryIndex',
//               );
//             } catch (e) {
//               debugPrint('[QR Poll] failed removing persisted entry: $e');
//             }
//             _stopQrPolling();
//
//             if (mounted) {
//               ToastService.showSuccess(context, "Payment received (QR)");
//             }
//             _isPollingInProgress = false;
//             return;
//           }
//         }
//       } catch (e) {
//         debugPrint('[QR Poll] exception during poll: $e');
//       } finally {
//         _isPollingInProgress = false;
//       }
//
//       if (_qrPollingAttempts >= _qrMaxPollingAttempts) {
//         debugPrint(
//           '[QR Poll] reached max attempts ($_qrPollingAttempts) for qrId=$qrId => expiring',
//         );
//         if (mounted) {
//           try {
//             final didPop = Navigator.of(context, rootNavigator: true).canPop();
//             debugPrint(
//               '[QR Poll] rootNavigator.canPop() = $didPop; attempting pop() for expiry',
//             );
//             Navigator.of(context, rootNavigator: true).pop();
//             debugPrint(
//               '[QR Poll] Navigator.pop() called for expiry qrId=$qrId',
//             );
//           } catch (e) {
//             debugPrint('[QR Poll] Navigator.pop() failed on expiry: $e');
//             try {
//               Navigator.of(context).pop();
//               debugPrint(
//                 '[QR Poll] fallback Navigator.pop() called for expiry qrId=$qrId',
//               );
//             } catch (e2) {
//               debugPrint(
//                 '[QR Poll] fallback Navigator.pop() failed on expiry: $e2',
//               );
//             }
//           }
//         } else {
//           debugPrint('[QR Poll] widget not mounted at expiry; skipping pop');
//         }
//         _stopQrPolling();
//         if (mounted) {
//           ToastService.showError(
//             context,
//             "QR expired or payment not received.",
//           );
//         }
//       }
//     });
//   }
//
//   Future<void> _savePendingQrIdsToSecureStorage() async {
//     try {
//       final jsonMap = _activeQrIds.map((k, v) => MapEntry(k.toString(), v));
//       final encoded = jsonEncode(jsonMap);
//       await _secureStorage.write(key: _secureStoreKey, value: encoded);
//       debugPrint('[Persist] saved ${_activeQrIds.length} pending qrIds');
//     } catch (e) {
//       debugPrint('[Persist] save failed: $e');
//     }
//   }
//
//   Future<void> _loadPendingQrIdsFromSecureStorage() async {
//     try {
//       final raw = await _secureStorage.read(key: _secureStoreKey);
//       if (raw == null || raw.isEmpty) {
//         debugPrint('[Persist] no pending qrIds in secure storage');
//         return;
//       }
//       final decoded = jsonDecode(raw) as Map<String, dynamic>;
//       _activeQrIds.clear();
//       decoded.forEach((k, v) {
//         final idx = int.tryParse(k);
//         if (idx != null && v is String && v.isNotEmpty) {
//           _activeQrIds[idx] = v;
//         }
//       });
//       debugPrint('[Persist] loaded ${_activeQrIds.length} pending qrIds');
//       if (_activeQrIds.isNotEmpty) {
//         WidgetsBinding.instance.addPostFrameCallback((_) {
//           _recheckPendingQrStatuses();
//         });
//       }
//     } catch (e) {
//       debugPrint('[Persist] load failed: $e');
//     }
//   }
//
//   Future<void> _recheckPendingQrStatuses() async {
//     if (_activeQrIds.isEmpty) {
//       debugPrint('[Recheck] no pending qrIds to check');
//       return;
//     }
//     debugPrint('[Recheck] checking ${_activeQrIds.length} pending qrIds');
//
//     final statusProvider = Provider.of<GetPaymentStatusProvider>(
//       context,
//       listen: false,
//     );
//     final entries = Map<int, String>.from(_activeQrIds);
//     for (final kv in entries.entries) {
//       final payIndex = kv.key;
//       final qrId = kv.value;
//
//       try {
//         debugPrint('[Recheck] checking payIndex=$payIndex qrId=$qrId');
//         final ok = await statusProvider.fetchPaymentStatus(qrCodeId: qrId);
//         debugPrint('[Recheck] fetch returned ok=$ok for qrId=$qrId');
//
//         if (ok && statusProvider.paymentStatus != null) {
//           final status = (statusProvider.paymentStatus!.status ?? '')
//               .toLowerCase();
//           final paidAt = statusProvider.paymentStatus!.paidAt;
//           final paid =
//               status.contains('paid') ||
//               status.contains('success') ||
//               status.contains('captured') ||
//               status.contains('completed');
//
//           if (paid) {
//             debugPrint(
//               '[Recheck] payment detected for qrId=$qrId payIndex=$payIndex',
//             );
//
//             if (mounted) {
//               final entry = paymentEntries.asMap().containsKey(payIndex)
//                   ? paymentEntries[payIndex]
//                   : null;
//               if (entry != null) {
//                 final refController =
//                     entry["refController"] as TextEditingController?;
//                 if (refController != null) {
//                   refController.text = qrId;
//                   debugPrint(
//                     '[Recheck] set refController for entry $payIndex to "${refController.text}"',
//                   );
//                 }
//                 entry["paymentMethod"] ??= entry["paymentMethod"];
//                 entry["isLocked"] = true;
//                 setState(() {});
//               }
//             }
//             await _removePendingQrIdAndPersist(payIndex);
//             if (mounted) {
//               ToastService.showSuccess(context, "Payment received (QR).");
//             }
//           } else {
//             debugPrint(
//               '[Recheck] still not paid for qrId=$qrId status=$status',
//             );
//           }
//         }
//       } catch (e) {
//         debugPrint('[Recheck] exception while rechecking qrId=$qrId : $e');
//       }
//     }
//   }
//
//   Future<void> _removePendingQrIdAndPersist(int payIndex) async {
//     try {
//       if (_activeQrIds.containsKey(payIndex)) {
//         _activeQrIds.remove(payIndex);
//         await _savePendingQrIdsToSecureStorage();
//         debugPrint('[Persist] removed pending qrId for index $payIndex');
//       }
//     } catch (e) {
//       debugPrint('[Persist] remove failed: $e');
//     }
//   }
//
//   void _stopQrPolling() {
//     debugPrint(
//       '[QR Poll] stop called (currentQrId=$_currentQrId attempts=$_qrPollingAttempts)',
//     );
//     try {
//       _qrPollingTimer?.cancel();
//     } catch (e) {
//       debugPrint('[QR Poll] error cancelling timer: $e');
//     }
//     _qrPollingTimer = null;
//     _currentQrId = null;
//     _qrPollingAttempts = 0;
//     _isQrDialogOpen = false;
//     _isPollingInProgress = false;
//   }
//
//   Widget _getFileIcon(PlatformFile file) {
//     if (file.extension?.toLowerCase() == 'pdf') {
//       return Image.asset(
//         'assets/images/doc.png',
//         width: 16.w,
//         height: 16.h,
//         fit: BoxFit.contain,
//       );
//     } else {
//       return Image.asset(
//         'assets/images/doc.png',
//         width: 16.w,
//         height: 16.h,
//         fit: BoxFit.contain,
//       );
//     }
//   }
//
//   void _showFilePreview(PlatformFile file) {
//     final ext = file.extension?.toLowerCase();
//
//     if (ext == 'pdf') {
//       _showPdfPreview(file);
//     } else {
//       _showImagePreview(file);
//     }
//   }
//
//   void _showPdfPreview(PlatformFile file) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => Scaffold(
//           backgroundColor: Colors.grey[900],
//           appBar: AppBar(
//             backgroundColor: Colors.black,
//             leading: IconButton(
//               icon: const Icon(Icons.arrow_back, color: Colors.white),
//               onPressed: () => Navigator.pop(context),
//             ),
//             title: Text(file.name, style: const TextStyle(color: Colors.white)),
//             actions: [
//               IconButton(
//                 icon: const Icon(Icons.delete, color: Colors.white),
//                 onPressed: () {
//                   Navigator.pop(context);
//                   setState(() {
//                     _selectedFiles.remove(file);
//                   });
//                 },
//               ),
//             ],
//           ),
//           body: Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(Icons.picture_as_pdf, size: 80.sp, color: Colors.red),
//                 SizedBox(height: 16.h),
//                 Text(
//                   file.name,
//                   style: TextStyle(
//                     fontSize: 16.sp,
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 SizedBox(height: 8.h),
//                 Text(
//                   'PDF Document',
//                   style: TextStyle(fontSize: 14.sp, color: Colors.white70),
//                 ),
//                 SizedBox(height: 8.h),
//                 Text(
//                   'Size: ${(file.size / 1024).toStringAsFixed(2)} KB',
//                   style: TextStyle(fontSize: 12.sp, color: Colors.white54),
//                 ),
//                 SizedBox(height: 24.h),
//                 ElevatedButton(
//                   onPressed: () {},
//                   style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//                   child: const Text('PDF File - Cannot Preview'),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   String getMimePrefix(PlatformFile file) {
//     final extension = file.extension?.toLowerCase();
//
//     if (extension == 'pdf') return "data:application/pdf;base64,";
//     if (extension == 'jpg' || extension == 'jpeg') {
//       return "data:image/jpeg;base64,";
//     }
//     if (extension == 'png') return "data:image/png;base64,";
//     if (extension == 'doc') return "data:application/msword;base64,";
//     if (extension == 'docx') {
//       return "data:application/vnd.openxmlformats-officedocument.wordprocessingml.document;base64,";
//     }
//
//     return "data:application/octet-stream;base64,";
//   }
//
//   void _showImagePreview(PlatformFile file) {
//     final hasBytes = file.bytes != null;
//     final hasPath = file.path != null && file.path!.isNotEmpty;
//
//     if (!hasBytes && !hasPath) {
//       ToastService.showError(
//         context,
//         "Cannot preview ${file.name} - file data is missing",
//       );
//
//       return;
//     }
//
//     final Widget imageWidget;
//     if (hasBytes) {
//       imageWidget = Image.memory(
//         file.bytes!,
//         fit: BoxFit.contain,
//         errorBuilder: (context, error, stackTrace) {
//           debugPrint('Image loading error: $error');
//           return Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.error_outline, size: 50.sp, color: Colors.white),
//               SizedBox(height: 16.h),
//               Text(
//                 'Failed to load image',
//                 style: TextStyle(fontSize: 16.sp, color: Colors.white),
//               ),
//               SizedBox(height: 8.h),
//               Text(
//                 'Error: $error',
//                 style: TextStyle(fontSize: 12.sp, color: Colors.white),
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           );
//         },
//       );
//     } else {
//       imageWidget = Image.network(
//         file.path!,
//         fit: BoxFit.contain,
//         errorBuilder: (context, error, stackTrace) {
//           debugPrint('Image loading error: $error');
//           return Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.error_outline, size: 50.sp, color: Colors.white),
//               SizedBox(height: 16.h),
//               Text(
//                 'Failed to load image',
//                 style: TextStyle(fontSize: 16.sp, color: Colors.white),
//               ),
//               SizedBox(height: 8.h),
//               Text(
//                 'Error: $error',
//                 style: TextStyle(fontSize: 12.sp, color: Colors.white),
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           );
//         },
//       );
//     }
//
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => Scaffold(
//           backgroundColor: Colors.black,
//           appBar: AppBar(
//             backgroundColor: Colors.transparent,
//             leading: IconButton(
//               icon: const Icon(Icons.arrow_back, color: Colors.white),
//               onPressed: () => Navigator.pop(context),
//             ),
//             actions: [
//               IconButton(
//                 icon: const Icon(Icons.delete, color: Colors.white),
//                 onPressed: () {
//                   Navigator.pop(context);
//                   setState(() {
//                     _selectedFiles.remove(file);
//                   });
//                 },
//               ),
//             ],
//           ),
//           body: Center(
//             child: InteractiveViewer(
//               panEnabled: true,
//               minScale: 0.5,
//               maxScale: 3.0,
//               child: imageWidget,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   void _showFullScreenPhotoViewer(XFile file) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => Scaffold(
//           backgroundColor: Colors.black,
//           appBar: AppBar(
//             backgroundColor: Colors.transparent,
//             leading: IconButton(
//               icon: const Icon(Icons.arrow_back, color: Colors.white),
//               onPressed: () => Navigator.pop(context),
//             ),
//             actions: [
//               IconButton(
//                 icon: const Icon(Icons.delete, color: Colors.white),
//                 onPressed: () {
//                   Navigator.pop(context);
//                   setState(() {
//                     _selectedFiles.remove(file);
//                   });
//                 },
//               ),
//             ],
//           ),
//           body: Center(
//             child: InteractiveViewer(
//               panEnabled: true,
//               minScale: 0.5,
//               maxScale: 3.0,
//               child: Image.file(
//                 File(file.path),
//                 fit: BoxFit.contain,
//                 errorBuilder: (context, error, stackTrace) {
//                   return Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(
//                         Icons.error_outline,
//                         size: 50.sp,
//                         color: Colors.white,
//                       ),
//                       SizedBox(height: 16.h),
//                       Text(
//                         'Failed to load image',
//                         style: TextStyle(fontSize: 16.sp, color: Colors.white),
//                       ),
//                     ],
//                   );
//                 },
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   void _onGuestFieldsChanged() {
//     if (!mounted) return;
//
//     final hasDetails = _hasGuestDetails;
//     if (!hasDetails) {
//       setState(() {
//         final retained = <Map<String, dynamic>>[];
//         for (var entry in paymentEntries) {
//           if (entry["isLocked"] == true) {
//             retained.add(entry);
//           } else {
//             try {
//               (entry["amountController"] as TextEditingController?)?.dispose();
//               (entry["refController"] as TextEditingController?)?.dispose();
//             } catch (_) {}
//           }
//         }
//         paymentEntries = retained.isNotEmpty
//             ? retained
//             : [
//                 {
//                   "amountController": TextEditingController(),
//                   "paymentMethod": null,
//                   "refController": TextEditingController(),
//                   "isLocked": false,
//                 },
//               ];
//       });
//     } else {
//       setState(() {});
//     }
//   }
//
//   void _handleRazorpaySuccess(PaymentSuccessResponse response) async {
//     if (_currentPayIndex != null) {
//       _removePendingQrIdAndPersist(_currentPayIndex!).catchError((e) {
//         debugPrint('[RazorpaySuccess] failed to remove persisted QR: $e');
//       });
//     }
//
//     if (_currentPayIndex != null && _currentPayIndex! < paymentEntries.length) {
//       final entry = paymentEntries[_currentPayIndex!];
//       final refController = entry["refController"] as TextEditingController?;
//       if (refController != null) {
//         refController.text = response.paymentId ?? '';
//       }
//       if ((entry["paymentMethod"] == null ||
//           (entry["paymentMethod"] as String).isEmpty)) {
//         entry["paymentMethod"] = 'UPI';
//       }
//       entry["isLocked"] = true;
//       setState(() {});
//     }
//
//     ToastService.showSuccess(context, "Payment successful — verifying...");
//     Future(() async {
//       try {
//         final model = RazorpayResponseModel(
//           razorpayOrderId: response.orderId ?? '',
//           razorpayPaymentId: response.paymentId ?? '',
//           razorpaySignature: response.signature ?? '',
//         );
//         final razorpayProvider = Provider.of<RazorpayResponseProvider>(
//           context,
//           listen: false,
//         );
//         final success = await razorpayProvider.razorpayResponseProvider(model);
//         if (!success) {
//           if (mounted) {
//             ToastService.showError(
//               context,
//               razorpayProvider.error ?? 'Verification failed',
//             );
//           }
//         }
//       } catch (e) {
//         if (mounted) {
//           ToastService.showError(context, "Payment Verification error");
//         }
//       } finally {
//         _razorpayOpen = false;
//       }
//     });
//
//     _razorpayOpen = false;
//   }
//
//   void _handleRazorpayError(PaymentFailureResponse response) {
//     debugPrint(
//       "Razorpay Failure: code=${response.code}, message=${response.message}, data=${response.error}",
//     );
//     final message =
//         'Payment failed: ${response.message ?? 'Unknown error'} (code ${response.code})';
//     ToastService.showError(context, message);
//
//     _razorpayOpen = false;
//   }
//
//   void _handleExternalWallet(ExternalWalletResponse response) {
//     _razorpayOpen = false;
//   }
//
//   void _openRazorpayCheckout({
//     required String orderId,
//     required int amountInPaise,
//     required int payEntryIndex,
//   }) {
//     if (_razorpayOpen) return;
//     _razorpayOpen = true;
//     _currentPayIndex = payEntryIndex;
//     FocusScope.of(context).unfocus();
//
//     final contact = guestMobileController.text.trim();
//     final namePrefill = guestNameController.text.trim().isNotEmpty
//         ? guestNameController.text.trim()
//         : 'Intellistay';
//     final options = <String, dynamic>{
//       'key': 'rzp_live_oh5EvAYNRPzxLQ',
//
//       ///rzp_live_RvQFoaXebRu32O-hotel hariet
//       'order_id': orderId,
//       'amount': amountInPaise,
//       'currency': 'INR',
//       'name': 'Intellistay', //'Intellistay',
//       'description': 'Booking Payment',
//       'prefill': {
//         'contact': contact,
//         'email': guestEmailController.text.trim(),
//         'name': namePrefill,
//       },
//       'notes': {
//         'booking_type': selectedTab ?? 'Direct Walk-in',
//         'branch':
//             Provider.of<SelectedBranchProvider>(
//               context,
//               listen: false,
//             ).selectedBranchId ??
//             '',
//       },
//       'theme': {'color': '#75985E'},
//     };
//     try {
//       debugPrint('Opening Razorpay with options: ${jsonEncode(options)}');
//       _razorpay.open(options);
//     } catch (e, st) {
//       debugPrint('Error opening Razorpay: $e\n$st');
//       ToastService.showError(context, "Could not open payment gateway");
//
//       _razorpayOpen = false;
//     }
//   }
//
//   int _resolveInt(dynamic value) {
//     if (value is int) return value;
//     if (value is String) return int.tryParse(value) ?? 0;
//     if (value is Function) {
//       final result = value();
//       if (result is int) return result;
//       return int.tryParse(result.toString()) ?? 0;
//     }
//     return 0;
//   }
//
//   Future<void> _loadUserData() async {
//     try {
//       final user = await _secureStorage.read(key: 'userName') ?? "";
//       setState(() {
//         userName = user;
//       });
//     } catch (e) {
//       setState(() {
//         userName = "User";
//       });
//     }
//   }
//
//   void _updateRoomList() {
//     if (_isModalOpen) return;
//     final roomCount = int.tryParse(noOfRoomsController.text) ?? 0;
//     if (roomCount < 1) {
//       return;
//     }
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!mounted) return;
//       setState(() {
//         if (roomCount > roomDetails.length) {
//           for (int i = roomDetails.length; i < roomCount; i++) {
//             roomDetails.add({
//               "roomType": null,
//               "roomNumber": null,
//               "adultCount": 0,
//               "childrenCount": 0,
//             });
//           }
//         } else if (roomCount < roomDetails.length) {
//           roomDetails.removeRange(roomCount, roomDetails.length);
//         }
//       });
//     });
//   }
//
//   void _handleScanButtonTap() {
//     if (selectedIdProof == null || selectedIdProof!.isEmpty) {
//       ToastService.showError(context, "Please select an ID Proof type first");
//       return;
//     }
//     final bool scanOnlyAddress = !_isNameOrIdEmpty && _isAddressEmpty;
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => IDCardScannerWidget(
//           selectedIdProof: selectedIdProof,
//           scanOnlyAddress: scanOnlyAddress,
//           onScanComplete: (name, idNumber, address, dob, capturedImage) async {
//             setState(() {
//               if (name.isNotEmpty) guestNameController.text = name;
//               if (idNumber.isNotEmpty) idNumberController.text = idNumber;
//               if (address.isNotEmpty) notesController.text = address;
//               if (dob.isNotEmpty) {
//                 _setDateFromString(dob);
//               }
//               if (capturedImage != null) {
//                 _selectedFiles.add(
//                   PlatformFile(
//                     name: capturedImage.name,
//                     path: capturedImage.path,
//                     size: File(capturedImage.path).lengthSync(),
//                     bytes: File(capturedImage.path).readAsBytesSync(),
//                   ),
//                 );
//               }
//             });
//           },
//           onClose: () => Navigator.pop(context),
//         ),
//       ),
//     );
//   }
//
//   Widget buildTab(String title) {
//     final bool isTablet = ScreenUtil().screenWidth > 600;
//     final bool isSelected = selectedTab == title;
//     return Expanded(
//       child: GestureDetector(
//         onTap: () {
//           setState(() {
//             selectedTab = title;
//             if (title == "Reservation") {
//               final now = DateTime.now();
//               final tomorrow = now.add(const Duration(days: 1));
//               checkInDate = DateTime(
//                 tomorrow.year,
//                 tomorrow.month,
//                 tomorrow.day,
//                 14,
//                 0,
//               );
//               checkOutDate = DateTime(
//                 tomorrow.year,
//                 tomorrow.month,
//                 tomorrow.day + 1,
//                 14,
//                 0,
//               );
//             }
//           });
//         },
//         child: Container(
//           height: 28.h,
//           decoration: BoxDecoration(
//             color: isSelected ? const Color(0xFF75985E) : Colors.transparent,
//             borderRadius: BorderRadius.circular(6.r),
//           ),
//           alignment: Alignment.center,
//           child: Text(
//             title,
//             style: TextStyle(
//               fontSize: isTablet ? 8.sp : 12.sp,
//               fontWeight: FontWeight.w600,
//               color: isSelected ? Colors.white : Colors.black,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   void _showPaymentChoiceSheet({
//     required int amountInPaise,
//     required int payEntryIndex,
//     required String? orderId,
//   }) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.white,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
//       ),
//       builder: (ctx) {
//         return Padding(
//           padding: EdgeInsets.all(14.w),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Row(
//                     children: [
//                       Text(
//                         "Pay Now",
//                         style: AppTextStyles.baseTextStyle().copyWith(
//                           fontSize: 15.sp,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ],
//                   ),
//                   GestureDetector(
//                     onTap: () => Navigator.pop(context),
//                     child: Image.asset(
//                       'assets/images/close.png',
//                       width: 22.w,
//                       height: 22.h,
//                       fit: BoxFit.contain,
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: 5.h),
//               InkWell(
//                 onTap: () {
//                   Navigator.pop(ctx);
//                   _createAndShowQr(
//                     amountInPaise: amountInPaise,
//                     payEntryIndex: payEntryIndex,
//                   );
//                 },
//                 child: Padding(
//                   padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 8.w),
//                   child: Row(
//                     children: [
//                       Image.asset(
//                         'assets/images/qr.png',
//                         width: 25.w,
//                         height: 25.h,
//                       ),
//                       SizedBox(width: 10.w),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'Pay by QR (UPI Scan)',
//                               style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 13.sp,
//                                 color: Color(0xff000000),
//                               ),
//                             ),
//                             SizedBox(height: 2.h),
//                             Text(
//                               'Generate a one-time UPI QR for ₹${(amountInPaise / 100).toStringAsFixed(2)}',
//                               style: TextStyle(
//                                 fontWeight: FontWeight.w500,
//                                 fontSize: 11.5.sp,
//                                 color: Color(0xff6E6E6E),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               SizedBox(height: 8.h),
//               InkWell(
//                 onTap: () {
//                   Navigator.pop(ctx);
//                   if (orderId != null && orderId.isNotEmpty) {
//                     _openRazorpayCheckout(
//                       orderId: orderId,
//                       amountInPaise: amountInPaise,
//                       payEntryIndex: payEntryIndex,
//                     );
//                   } else {
//                     ToastService.showError(
//                       context,
//                       'Unable to open checkout (missing order id)',
//                     );
//                   }
//                 },
//                 child: Padding(
//                   padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 8.w),
//                   child: Row(
//                     children: [
//                       Image.asset(
//                         'assets/images/upi.png',
//                         width: 25.w,
//                         height: 25.h,
//                       ),
//                       SizedBox(width: 10.w),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'Other options (UPI / Card / Wallet)',
//                               style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 13.sp,
//                                 color: Color(0xff000000),
//                               ),
//                             ),
//                             SizedBox(height: 2.h),
//                             Text(
//                               'Open Razorpay checkout',
//                               style: TextStyle(
//                                 fontWeight: FontWeight.w500,
//                                 fontSize: 11.5.sp,
//                                 color: Color(0xff6E6E6E),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//
//               SizedBox(height: 8.h),
//             ],
//           ),
//         );
//       },
//     );
//   }
//
//   Future<void> _createAndShowQr({
//     required int amountInPaise,
//     required int payEntryIndex,
//   }) async {
//     final provider = Provider.of<CreateRazorpayQrCodeProvider>(
//       context,
//       listen: false,
//     );
//     final name =
//         'Intellistay - ${guestNameController.text.trim().isNotEmpty ? guestNameController.text.trim() : 'Guest'}';
//     final ok = await provider.createQrCode(
//       name: name,
//       amountInPaise: amountInPaise,
//     );
//     if (!ok) {
//       debugPrint('[Screen] createQrCode failed error=${provider.error}');
//
//       ToastService.showError(context, provider.error ?? 'Failed to create QR');
//
//       return;
//     }
//     final imageUrl = provider.imageUrl;
//     final qrId = provider.qrId;
//     debugPrint('[Screen] createQrCode OK qrId=$qrId imageUrl=$imageUrl');
//     if (imageUrl == null || qrId == null) {
//       ToastService.showError(context, "QR created but image or id missing");
//
//       return;
//     }
//     _currentQrId = qrId;
//     _activeQrIds[payEntryIndex] = qrId;
//     await _savePendingQrIdsToSecureStorage();
//     _startQrPolling(qrId: qrId, payEntryIndex: payEntryIndex);
//     _isQrDialogOpen = true;
//     showDialog(
//       context: context,
//       useRootNavigator: true,
//       barrierDismissible: true,
//       builder: (_) {
//         return Dialog(
//           insetPadding: EdgeInsets.zero,
//           backgroundColor: Colors.white,
//           child: SizedBox(
//             width: double.infinity,
//             height: MediaQuery.of(context).size.height,
//             child: RazorpayQrView(imageUrl: imageUrl),
//           ),
//         );
//       },
//     ).then((_) {
//       debugPrint('[Screen] QR dialog closed by user (then). qrId=$qrId');
//       _isQrDialogOpen = false;
//     });
//   }
//
//   bool get _hasAnyPaymentActivity {
//     for (final entry in paymentEntries) {
//       final amountController =
//           entry["amountController"] as TextEditingController?;
//       final hasAmount =
//           amountController != null &&
//           (double.tryParse(amountController.text.replaceAll(',', '').trim()) ??
//                   0.0) >
//               0;
//       final isLocked = entry["isLocked"] == true;
//       if (hasAmount || isLocked) return true;
//     }
//     return false;
//   }
//
//   Future<bool> _handleBackNavigation() async {
//     final bool isTablet = ScreenUtil().screenWidth > 600;
//     if (!_hasAnyPaymentActivity) return true;
//
//     final result = await showDialog<bool>(
//       context: context,
//       builder: (ctx) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16.r),
//           ),
//           backgroundColor: Colors.white,
//           title: Text(
//             'Discard payment?',
//             style: TextStyle(
//               fontSize: isTablet ? 8.sp : 16.sp,
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//           content: Text(
//             'You have entered or received payments. If you go back now, these changes will be lost.',
//             style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop(true);
//               },
//               child: Text(
//                 'Discard',
//                 style: TextStyle(
//                   fontWeight: FontWeight.w600,
//                   color: Colors.grey.shade800,
//                 ),
//               ),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.of(context).pop(false);
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF75985E),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8.r),
//                 ),
//                 elevation: 0,
//               ),
//               child: Text(
//                 'Stay',
//                 style: TextStyle(
//                   fontWeight: FontWeight.w700,
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//     return result ?? false;
//   }
//
//   void _updatePackageForRoom(Map<String, dynamic> room) {
//     try {
//       final selectedItems = room["selectedItems"] as Map<String, dynamic>?;
//       if (selectedItems == null) return;
//       final pkg = selectedItems["package"] as Map<String, dynamic>?;
//       if (pkg == null) return;
//       final int personCount =
//           ((room["adultCount"] ?? 0) as int) +
//           ((room["childrenCount"] ?? 0) as int);
//       pkg["personCount"] = personCount;
//       final packageProvider = Provider.of<TouristPackageProvider>(
//         context,
//         listen: false,
//       );
//       final int selectedPackageId = (pkg["packageId"] ?? 0) is int
//           ? (pkg["packageId"] ?? 0) as int
//           : int.tryParse('${pkg["packageId"]}') ?? 0;
//       if (selectedPackageId != 0) {
//         final matched = packageProvider.touristPackageList.firstWhere(
//           (p) => p.packageId == selectedPackageId,
//         );
//         if (matched != null) {
//           final double unit = matched.packagePricePerPerson;
//           final double basePrice = unit * (personCount > 0 ? personCount : 1);
//           final List<Map<String, dynamic>> taxDetails = matched.taxes.map((t) {
//             final taxAmount =
//                 (unit * (t.taxPercentage / 100)) *
//                 (personCount > 0 ? personCount : 1);
//             return {
//               "taxId": t.taxId,
//               "taxName": t.taxName,
//               "taxPercentage": t.taxPercentage,
//               "taxAmount": taxAmount,
//             };
//           }).toList();
//           final double taxTotal = taxDetails.fold(
//             0.0,
//             (s, x) => s + (x["taxAmount"] ?? 0.0),
//           );
//           pkg["price"] = unit;
//           pkg["basePrice"] = unit;
//           pkg["personCount"] = personCount;
//           pkg["taxDetails"] = taxDetails;
//           pkg["taxAmount"] = taxTotal;
//           pkg["totalPrice"] = basePrice + taxTotal;
//         } else {
//           final double unitFallback = (pkg["price"] ?? pkg["basePrice"] ?? 0.0)
//               .toDouble();
//           final double basePrice =
//               unitFallback * (personCount > 0 ? personCount : 1);
//           final List taxRaw = (pkg["taxDetails"] ?? []) as List;
//           final List<Map<String, dynamic>> taxDetails = taxRaw
//               .map<Map<String, dynamic>>((t) {
//                 final pct = ((t["taxPercentage"] ?? 0) as num).toDouble();
//                 final taxAmount =
//                     (unitFallback * (pct / 100)) *
//                     (personCount > 0 ? personCount : 1);
//                 return {
//                   "taxId": t["taxId"] ?? t["id"] ?? 0,
//                   "taxName": t["taxName"] ?? t["name"] ?? "",
//                   "taxPercentage": pct,
//                   "taxAmount": taxAmount,
//                 };
//               })
//               .toList();
//           final double taxTotal = taxDetails.fold(
//             0.0,
//             (s, x) => s + (x["taxAmount"] ?? 0.0),
//           );
//           pkg["price"] = unitFallback;
//           pkg["basePrice"] = unitFallback;
//           pkg["personCount"] = personCount;
//           pkg["taxDetails"] = taxDetails;
//           pkg["taxAmount"] = taxTotal;
//           pkg["totalPrice"] = basePrice + taxTotal;
//         }
//       } else {
//         final double unitFallback = (pkg["price"] ?? pkg["basePrice"] ?? 0.0)
//             .toDouble();
//         final double basePrice =
//             unitFallback * (personCount > 0 ? personCount : 1);
//         final List taxRaw = (pkg["taxDetails"] ?? []) as List;
//         final List<Map<String, dynamic>> taxDetails = taxRaw
//             .map<Map<String, dynamic>>((t) {
//               final pct = ((t["taxPercentage"] ?? 0) as num).toDouble();
//               final taxAmount =
//                   (unitFallback * (pct / 100)) *
//                   (personCount > 0 ? personCount : 1);
//               return {
//                 "taxId": t["taxId"] ?? t["id"] ?? 0,
//                 "taxName": t["taxName"] ?? t["name"] ?? "",
//                 "taxPercentage": pct,
//                 "taxAmount": taxAmount,
//               };
//             })
//             .toList();
//         final double taxTotal = taxDetails.fold(
//           0.0,
//           (s, x) => s + (x["taxAmount"] ?? 0.0),
//         );
//         pkg["price"] = unitFallback;
//         pkg["basePrice"] = unitFallback;
//         pkg["personCount"] = personCount;
//         pkg["taxDetails"] = taxDetails;
//         pkg["taxAmount"] = taxTotal;
//         pkg["totalPrice"] = basePrice + taxTotal;
//       }
//       if (mounted) {
//         _recalculateTotals();
//         setState(() {});
//       }
//     } catch (e) {}
//   }
//
//   void _showAttachmentOptions(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.white,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
//       ),
//       builder: (BuildContext bc) {
//         return SafeArea(
//           child: Container(
//             padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
//             child: Wrap(
//               children: <Widget>[
//                 ListTile(
//                   leading: Icon(
//                     Icons.camera_alt,
//                     color: const Color(0xFF75985E),
//                     size: 24.sp,
//                   ),
//                   title: Text(
//                     'Take Photo',
//                     style: TextStyle(
//                       fontSize: 14.sp,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   onTap: () {
//                     Navigator.of(context).pop();
//                     _pickImage(ImageSource.camera);
//                   },
//                 ),
//                 ListTile(
//                   leading: Icon(
//                     Icons.photo_library,
//                     color: const Color(0xFF75985E),
//                     size: 24.sp,
//                   ),
//                   title: Text(
//                     'Choose from Files',
//                     style: TextStyle(
//                       fontSize: 14.sp,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   onTap: () {
//                     Navigator.of(context).pop();
//                     handleAttachDocument();
//                   },
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Future<void> _pickImage(ImageSource source) async {
//     try {
//       debugPrint('Starting image picker with source: $source');
//
//       final ImagePicker picker = ImagePicker();
//       final XFile? image = await picker
//           .pickImage(
//             source: source,
//             maxWidth: 1024,
//             maxHeight: 1024,
//             imageQuality: 70, // Reduced quality to save memory
//           )
//           .timeout(
//             const Duration(seconds: 30),
//             onTimeout: () {
//               debugPrint('Image picker timeout');
//               return null;
//             },
//           );
//
//       if (image != null) {
//         debugPrint('Image selected: ${image.name}, path: ${image.path}');
//
//         await _processAndAddImage(image);
//       } else {
//         debugPrint('No image selected or picker cancelled');
//       }
//     } catch (e, stackTrace) {
//       debugPrint('Image picker error: $e');
//       debugPrint('Stack trace: $stackTrace');
//
//       if (mounted) {
//         ToastService.showError(
//           context,
//           "Failed to ${source == ImageSource.camera ? 'capture photo' : 'pick image'}: ${e.toString()}",
//         );
//       }
//     }
//   }
//
//   Future<void> _processAndAddImage(XFile image) async {
//     try {
//       final file = File(image.path);
//       if (!await file.exists()) {
//         throw Exception('File does not exist at path: ${image.path}');
//       }
//
//       final fileSize = await file.length();
//       debugPrint('File size: ${fileSize / 1024} KB');
//
//       // // Check file size (500KB limit)
//       // if (fileSize > 500 * 1024) {
//       //   if (mounted) {
//       //     ToastService.showError(
//       //       context,
//       //       "File is too large. Maximum size is 500KB.",
//       //     );
//       //   }
//       //   return;
//       // }
//
//       // Read file bytes with proper error handling
//       final bytes = await file.readAsBytes();
//
//       if (bytes.isEmpty) {
//         throw Exception('File bytes are empty');
//       }
//
//       debugPrint('Successfully read ${bytes.length} bytes from image');
//
//       if (mounted) {
//         setState(() {
//           _selectedFiles.add(
//             PlatformFile(
//               name: image.name,
//               path: image.path,
//               size: fileSize,
//               bytes: bytes,
//             ),
//           );
//         });
//       }
//     } catch (e, stackTrace) {
//       debugPrint('Error processing image: $e');
//       debugPrint('Processing stack trace: $stackTrace');
//
//       if (mounted) {
//         ToastService.showError(
//           context,
//           "Failed to process image: ${e.toString()}",
//         );
//       }
//     }
//   }
//
//   void _setDateFromString(String dateString) {
//     try {
//       DateTime? parsedDate;
//
//       if (dateString.contains('/')) {
//         final parts = dateString.split('/');
//         if (parts.length == 3) {
//           final day = int.tryParse(parts[0]);
//           final month = int.tryParse(parts[1]);
//           final year = int.tryParse(parts[2]);
//           if (day != null && month != null && year != null) {
//             parsedDate = DateTime(year, month, day);
//           }
//         }
//       } else if (dateString.contains('-')) {
//         final parts = dateString.split('-');
//         if (parts.length == 3) {
//           final day = int.tryParse(parts[0]);
//           final month = int.tryParse(parts[1]);
//           final year = int.tryParse(parts[2]);
//           if (day != null && month != null && year != null) {
//             parsedDate = DateTime(year, month, day);
//           }
//         }
//       } else if (RegExp(r'\d{4}-\d{2}-\d{2}').hasMatch(dateString)) {
//         parsedDate = DateTime.tryParse(dateString);
//       }
//
//       if (parsedDate != null) {
//         setState(() {
//           selectedDate = parsedDate;
//           dateController.text =
//               "${parsedDate!.year}-${parsedDate!.month.toString().padLeft(2, '0')}-${parsedDate.day.toString().padLeft(2, '0')}";
//         });
//       }
//     } catch (e) {
//       print('Error parsing date: $e');
//     }
//   }
//
//   Future<void> handleAttachDocument() async {
//     try {
//       FilePickerResult? result = await FilePicker.platform.pickFiles(
//         type: FileType.custom,
//         allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
//         allowMultiple: true,
//       );
//
//       if (result != null && result.files.isNotEmpty) {
//         List<PlatformFile> validFiles = [];
//
//         for (var file in result.files) {
//           try {
//             // if (file.size > 500 * 1024) {
//             //   ToastService.showError(
//             //     context,
//             //     "File ${file.name} is too large. Maximum size is 500KB.",
//             //   );
//             //   continue;
//             // }
//             if (file.path != null) {
//               final fileData = File(file.path!);
//               if (await fileData.exists()) {
//                 final bytes = await fileData.readAsBytes();
//                 validFiles.add(
//                   PlatformFile(
//                     name: file.name,
//                     size: file.size,
//                     bytes: bytes,
//                     path: file.path,
//                   ),
//                 );
//                 debugPrint('Successfully loaded file: ${file.name}');
//               } else {
//                 debugPrint('File does not exist at path: ${file.path}');
//               }
//             } else {
//               debugPrint('File path is null for: ${file.name}');
//             }
//           } catch (e) {
//             debugPrint('Error processing file ${file.name}: $e');
//           }
//         }
//
//         if (validFiles.isNotEmpty) {
//           setState(() {
//             _selectedFiles.addAll(validFiles);
//           });
//         }
//       }
//     } catch (e) {
//       debugPrint('File picker error: $e');
//       ToastService.showError(context, "Failed to pick files");
//     }
//   }
//
//   double calculatePerPersonTax(NewBookingPackageDetail p) {
//     return p.taxes.fold<double>(
//       0.0,
//       (sum, t) => sum + ((p.basePrice * t.taxPercentage) / 100),
//     );
//   }
//
//   double calculatePerPersonWithTax(NewBookingPackageDetail p) {
//     final tax = calculatePerPersonTax(p);
//     return p.basePrice + tax;
//   }
//
//   double calculatePackageTotalWithTax(NewBookingPackageDetail p) {
//     return calculatePerPersonWithTax(p) * p.totalNoOfPerson;
//   }
//
//   Widget _buildSelectedItemsCard(Map<String, dynamic> selectedItems) {
//     final bool isTablet = ScreenUtil().screenWidth > 600;
//     final addOns = (selectedItems["addOns"] as List?) ?? [];
//     final services = (selectedItems["services"] as List?) ?? [];
//     final hasPackage = selectedItems["package"] != null;
//
//     if (addOns.isEmpty && services.isEmpty && !hasPackage) {
//       return GestureDetector(
//         onTap: () async {
//           final provider = Provider.of<CheckAvailablityBybranchProvider>(
//             context,
//             listen: false,
//           );
//
//           final selectedType = provider.availabilityData?.availableCount
//               .firstWhere(
//                 (e) => e.roomTypeName == roomDetails.first["roomType"],
//                 orElse: () => AvailableByBranchRoomType(
//                   roomTypeId: 0,
//                   roomTypeName: '',
//                   description: '',
//                   adultCount: 0,
//                   childCount: 0,
//                   basePrice: 0.0,
//                   discountDetails: [],
//                   taxAmount: 0.0,
//                   branchId: 0,
//                   branchName: '',
//                   squareFeet: '',
//                   status: false,
//                   totalAmount: 0.0,
//                   totalAvailableRooms: 0,
//                   roomDetails: [],
//                   images: [],
//                   taxDetails: [],
//                   roomTypeAmenity: [],
//                   addon: [],
//                 ),
//               );
//
//           final result = await pushFast(
//             context,
//             UpdateSelectMoreScreen(
//               previousSelection: selectedItems,
//               addOnData: selectedType?.addon,
//             ),
//             ms: 100,
//           );
//
//           if (result != null) {
//             setState(() {
//               selectedItems
//                 ..clear()
//                 ..addAll(result);
//             });
//             _recalculateTotals();
//           }
//         },
//         child: Container(
//           width: double.infinity,
//           decoration: BoxDecoration(
//             color: const Color(0xFFFFF5F5),
//             borderRadius: BorderRadius.circular(6.r),
//           ),
//           padding: EdgeInsets.symmetric(vertical: 8.h),
//           alignment: Alignment.center,
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Text(
//                 "Select More",
//                 style: TextStyle(
//                   color: const Color(0xFFEB5569),
//                   fontWeight: FontWeight.w600,
//                   fontSize: isTablet ? 8.sp : 13.sp,
//                 ),
//               ),
//               SizedBox(width: 4.w),
//               Image.asset(
//                 'assets/images/addred.png',
//                 width: isTablet ? 12.w : 16.w,
//                 height: isTablet ? 12.h : 16.h,
//                 fit: BoxFit.contain,
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//     bool isExpanded = selectedItems["isExpanded"] ?? true;
//     final items = [
//       ...addOns,
//       ...services,
//       if (selectedItems["package"] != null) selectedItems["package"],
//     ];
//
//     return Column(
//       children: [
//         InkWell(
//           onTap: () {
//             setState(() {
//               selectedItems["isExpanded"] = !isExpanded;
//             });
//           },
//           child: Padding(
//             padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 3.h),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Row(
//                   children: [
//                     Container(
//                       width: 26.w,
//                       height: 22.h,
//                       decoration: BoxDecoration(
//                         color: const Color(0xFFE8EFE8),
//                         borderRadius: BorderRadius.circular(4.r),
//                       ),
//                       child: Icon(
//                         isExpanded
//                             ? Icons.keyboard_arrow_up_rounded
//                             : Icons.keyboard_arrow_down_rounded,
//                         size: isTablet ? 14.sp : 18.sp,
//                         color: const Color(0xFF000000),
//                       ),
//                     ),
//                     SizedBox(width: 4.w),
//                     Text(
//                       "Selected Items - ${items.length.toString().padLeft(2, '0')}",
//                       style: TextStyle(
//                         fontSize: isTablet ? 8.sp : 13.sp,
//                         fontWeight: FontWeight.w700,
//                         color: const Color(0xFF000000),
//                       ),
//                     ),
//                   ],
//                 ),
//                 GestureDetector(
//                   onTap: () async {
//                     final provider =
//                         Provider.of<CheckAvailablityBybranchProvider>(
//                           context,
//                           listen: false,
//                         );
//                     final selectedRoomTypeName = roomDetails.isNotEmpty
//                         ? roomDetails.first["roomType"]
//                         : null;
//
//                     if (selectedRoomTypeName == null) {
//                       ToastService.showError(
//                         context,
//                         "Please select room type and room first",
//                       );
//                       return;
//                     }
//
//                     final selectedType = provider
//                         .availabilityData
//                         ?.availableCount
//                         .firstWhere(
//                           (e) => e.roomTypeName == selectedRoomTypeName,
//                           orElse: () => AvailableByBranchRoomType(
//                             roomTypeId: 0,
//                             roomTypeName: '',
//                             description: '',
//                             adultCount: 0,
//                             childCount: 0,
//                             basePrice: 0.0,
//                             discountDetails: [],
//                             taxAmount: 0.0,
//                             branchId: 0,
//                             branchName: '',
//                             squareFeet: '',
//                             status: false,
//                             totalAmount: 0.0,
//                             totalAvailableRooms: 0,
//                             roomDetails: [],
//                             images: [],
//                             taxDetails: [],
//                             roomTypeAmenity: [],
//                             addon: [],
//                           ),
//                         );
//
//                     final matchingRoom = roomDetails.firstWhere(
//                       (r) => r["roomType"] == selectedRoomTypeName,
//                       orElse: () => {},
//                     );
//
//                     final currentAdultCount = matchingRoom["adultCount"] ?? 0;
//                     final currentChildCount =
//                         matchingRoom["childrenCount"] ?? 0;
//                     final totalPersons = currentAdultCount + currentChildCount;
//
//                     final previousPackageCount =
//                         selectedItems["package"]?["personCount"] ?? 1;
//                     final effectivePersonCount = totalPersons > 0
//                         ? totalPersons
//                         : previousPackageCount;
//
//                     final result = await pushFast(
//                       context,
//                       UpdateSelectMoreScreen(
//                         previousSelection: selectedItems,
//                         addOnData: selectedType?.addon,
//                         personCount: effectivePersonCount,
//                       ),
//                       ms: 100,
//                     );
//
//                     if (result != null) {
//                       setState(() {
//                         selectedItems
//                           ..clear()
//                           ..addAll(result);
//                       });
//                     }
//                     _recalculateTotals();
//                   },
//
//                   child: Row(
//                     children: [
//                       Text(
//                         "Select More",
//                         style: TextStyle(
//                           color: const Color(0xFFEB5569),
//                           fontWeight: FontWeight.w600,
//                           fontSize: isTablet ? 8.sp : 13.sp,
//                         ),
//                       ),
//                       SizedBox(width: 4.w),
//                       Image.asset(
//                         'assets/images/addred.png',
//                         width: isTablet ? 13.w : 16.w,
//                         height: isTablet ? 13.h : 16.h,
//                         fit: BoxFit.contain,
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//
//         // Items section
//         if (isExpanded)
//           Padding(
//             padding: EdgeInsets.only(left: 3.w, right: 3.w, bottom: 10.h),
//             child: Column(
//               children: items.map((item) {
//                 final String title = item["title"] ?? "Unnamed Item";
//                 final String subtitle = item["type"] == "Package"
//                     ? (item["subtitle"] ?? "Package charge per Person")
//                     : (item["description"] ??
//                           item["subtitle"] ??
//                           (item["type"] == "Service"
//                               ? "Additional service charge"
//                               : "Additional add-on charge"));
//
//                 final double unitPrice = (item["price"] ?? 0.0).toDouble();
//                 final int count = (item["count"] ?? 1);
//                 final double total = (item["totalPrice"] ?? (unitPrice * count))
//                     .toDouble();
//                 final String type = item["type"] ?? "Add-On";
//
//                 return Container(
//                   margin: EdgeInsets.only(top: 8.h),
//                   padding: EdgeInsets.symmetric(
//                     horizontal: 8.w,
//                     vertical: 10.h,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(10.r),
//                     border: Border.all(color: const Color(0xFFE8E8E8)),
//                   ),
//                   child: Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Expanded(
//                         flex: 3,
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               type == "Service" ? "$count × $title" : title,
//                               style: TextStyle(
//                                 fontSize: isTablet ? 8.sp : 12.sp,
//                                 fontWeight: FontWeight.w600,
//                                 color: const Color(0xFF000000),
//                               ),
//                               maxLines: 2,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                             SizedBox(height: 4.h),
//                             Text(
//                               subtitle,
//                               style: TextStyle(
//                                 fontSize: isTablet ? 8.sp : 11.sp,
//                                 color: const Color(0xFF70757A),
//                               ),
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                           ],
//                         ),
//                       ),
//
//                       SizedBox(width: 10.w),
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.end,
//                         children: [
//                           Text(
//                             "₹${total.toStringAsFixed(0)}",
//                             style: TextStyle(
//                               fontSize: isTablet ? 8.sp : 12.sp,
//                               fontWeight: FontWeight.bold,
//                               color: const Color(0xFF00A651),
//                             ),
//                           ),
//                           SizedBox(height: 4.h),
//                           if (type == "Service")
//                             Text(
//                               "₹${unitPrice.toStringAsFixed(0)} per service",
//                               style: TextStyle(
//                                 fontSize: isTablet ? 8.sp : 11.sp,
//                                 color: const Color(0xFF70757A),
//                               ),
//                             )
//                           else if (type == "Add-On")
//                             Text(
//                               "per add-on",
//                               style: TextStyle(
//                                 fontSize: isTablet ? 8.sp : 11.sp,
//                                 color: const Color(0xFF70757A),
//                               ),
//                             )
//                           else if (type == "Package")
//                             Text(
//                               "₹${(() {
//                                 double perPerson = 0.0;
//                                 final v = item["perPersonWithTax"];
//                                 if (v is num) {
//                                   perPerson = v.toDouble();
//                                 } else {
//                                   final base = (item["price"] ?? item["pricePerPerson"] ?? 0.0).toDouble();
//                                   final tds = (item["taxDetails"] ?? []) as List? ?? [];
//                                   if (tds.isNotEmpty) {
//                                     double perPersonTax = 0.0;
//                                     bool looksPerPackage = (tds.first["taxAmount"] ?? 0) is num && (item["personCount"] ?? 1) > 0;
//                                     if (looksPerPackage) {
//                                       for (var td in tds) {
//                                         final taxAmt = (td["taxAmount"] ?? 0.0).toDouble();
//                                         perPersonTax += (taxAmt / (item["personCount"] ?? 1));
//                                       }
//                                     } else {
//                                       for (var td in tds) {
//                                         final pct = (td["taxPercentage"] ?? 0.0).toDouble();
//                                         perPersonTax += (base * pct / 100);
//                                       }
//                                     }
//                                     perPerson = base + perPersonTax;
//                                   } else {
//                                     final total = (item["totalPrice"] ?? item["totalAmountWithTax"] ?? 0.0).toDouble();
//                                     final persons = (item["personCount"] ?? item["personCount"] ?? 1);
//                                     perPerson = persons > 0 ? (total / persons) : 0.0;
//                                   }
//                                 }
//                                 return perPerson.toStringAsFixed(0);
//                               }())}",
//                               style: TextStyle(
//                                 fontSize: isTablet ? 8.sp : 11.sp,
//                                 color: const Color(0xFF70757A),
//                               ),
//                             ),
//                         ],
//                       ),
//
//                       SizedBox(width: 8.w),
//                       GestureDetector(
//                         onTap: () {
//                           setState(() {
//                             if (type == "Add-On") {
//                               (selectedItems["addOns"] as List).removeWhere(
//                                 (a) => a["title"] == title,
//                               );
//                             } else if (type == "Service") {
//                               (selectedItems["services"] as List).removeWhere(
//                                 (a) => a["title"] == title,
//                               );
//                             } else if (type == "Package" &&
//                                 selectedItems["package"]?["title"] == title) {
//                               selectedItems["package"] = null;
//                             }
//
//                             if ((selectedItems["addOns"] as List).isEmpty &&
//                                 (selectedItems["services"] as List?)?.isEmpty !=
//                                     false &&
//                                 selectedItems["package"] == null) {
//                               selectedItems.clear();
//                             }
//                             _recalculateTotals();
//                           });
//                         },
//                         child: Container(
//                           width: 30.w,
//                           height: 30.h,
//                           decoration: BoxDecoration(
//                             color: const Color(0xFFFFF1F2),
//                             borderRadius: BorderRadius.circular(5.r),
//                           ),
//                           child: Padding(
//                             padding: EdgeInsets.all(4.w),
//                             child: Image.asset(
//                               'assets/images/trash.png',
//                               width: isTablet ? 10.w : 18.w,
//                               height: isTablet ? 10.h : 18.h,
//                               fit: BoxFit.contain,
//                               color: Color(0xffE13535),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               }).toList(),
//             ),
//           ),
//       ],
//     );
//   }
//
//   Future<String?> showRoomTypeBottomSheetUI(
//     BuildContext context,
//     String? currentSelection,
//   ) async {
//     final provider = Provider.of<CheckAvailablityBybranchProvider>(
//       context,
//       listen: false,
//     );
//     final availableRoomTypes = (provider.availabilityData?.availableCount ?? [])
//         .where((e) => e.status == true)
//         .toList();
//
//     if (availableRoomTypes.isEmpty) {
//       ToastService.showError(context, "No available room types found");
//
//       return null;
//     }
//
//     return await showModalBottomSheet<String>(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       builder: (ctx) {
//         final isTablet = ScreenUtil().screenWidth > 600;
//         return Stack(
//           clipBehavior: Clip.none,
//           alignment: Alignment.topCenter,
//           children: [
//             Container(
//               padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 24.h),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.vertical(
//                   top: Radius.circular(isTablet ? 20.r : 16.r),
//                 ),
//               ),
//               child: SafeArea(
//                 top: false,
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Row(
//                       children: [
//                         Image.asset(
//                           'assets/images/room.png',
//                           height: isTablet ? 15.w : 22.w,
//                           width: isTablet ? 15.w : 22.w,
//                         ),
//                         SizedBox(width: 12.w),
//                         Expanded(
//                           child: Text(
//                             'Select Room Type',
//                             style: TextStyle(
//                               fontSize: isTablet ? 8.sp : 13.sp,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                         ),
//                         IconButton(
//                           padding: EdgeInsets.zero,
//                           constraints: const BoxConstraints(),
//                           icon: Icon(
//                             Icons.close,
//                             size: isTablet ? 10.sp : 20.sp,
//                           ),
//                           onPressed: () => Navigator.pop(context),
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: 4.h),
//
//                     ConstrainedBox(
//                       constraints: BoxConstraints(maxHeight: 500.h),
//                       child: ListView.separated(
//                         shrinkWrap: true,
//                         itemCount: availableRoomTypes.length,
//                         separatorBuilder: (_, __) => SizedBox(height: 4.h),
//                         itemBuilder: (context, index) {
//                           final roomType = availableRoomTypes[index];
//                           final isSelected =
//                               roomType.roomTypeName == currentSelection;
//                           return GestureDetector(
//                             onTap: () =>
//                                 Navigator.pop(context, roomType.roomTypeName),
//                             child: Container(
//                               padding: EdgeInsets.symmetric(
//                                 vertical: 8.h,
//                                 horizontal: 14.w,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: isSelected
//                                     ? const Color(0xFFE9F3E3)
//                                     : Colors.white,
//                                 borderRadius: BorderRadius.circular(8.r),
//                                 border: Border.all(
//                                   color: isSelected
//                                       ? const Color(0xFF75985E)
//                                       : Colors.transparent,
//                                   width: 1.2,
//                                 ),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: const Color(
//                                       0xFF000000,
//                                     ).withOpacity(0.05),
//                                     blurRadius: 32,
//                                     offset: const Offset(0, 0),
//                                   ),
//                                 ],
//                               ),
//                               child: Row(
//                                 children: [
//                                   ClipRRect(
//                                     borderRadius: BorderRadius.circular(8.r),
//                                     child: Image.asset(
//                                       'assets/images/rooms.png',
//                                       height: isTablet ? 35.w : 50.w,
//                                       width: isTablet ? 35.w : 50.w,
//                                       fit: BoxFit.cover,
//                                     ),
//                                   ),
//                                   SizedBox(width: 14.w),
//                                   Expanded(
//                                     child: Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         Row(
//                                           mainAxisAlignment:
//                                               MainAxisAlignment.spaceBetween,
//                                           children: [
//                                             Text(
//                                               roomType.roomTypeName,
//                                               style: TextStyle(
//                                                 fontSize: isTablet
//                                                     ? 8.sp
//                                                     : 12.sp,
//                                                 fontWeight: FontWeight.w600,
//                                                 color: const Color(0xFF3B3B3B),
//                                               ),
//                                             ),
//                                             Text(
//                                               "₹${roomType.basePrice.toStringAsFixed(0)}",
//                                               style: TextStyle(
//                                                 fontSize: isTablet
//                                                     ? 8.sp
//                                                     : 14.sp,
//                                                 fontWeight: FontWeight.w600,
//                                                 color: const Color(0xFF14BA6D),
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                         SizedBox(height: 6.h),
//                                         Row(
//                                           mainAxisAlignment:
//                                               MainAxisAlignment.spaceBetween,
//                                           children: [
//                                             Flexible(
//                                               child: Text(
//                                                 roomType.description ?? "NA",
//                                                 maxLines: 1,
//                                                 overflow: TextOverflow.ellipsis,
//                                                 style: TextStyle(
//                                                   fontSize: isTablet
//                                                       ? 8.sp
//                                                       : 10.sp,
//                                                   color: const Color(
//                                                     0xFF9B9B9B,
//                                                   ),
//                                                   fontWeight: FontWeight.w400,
//                                                 ),
//                                               ),
//                                             ),
//                                             Text(
//                                               "Base Price",
//                                               style: TextStyle(
//                                                 fontSize: isTablet
//                                                     ? 8.sp
//                                                     : 10.sp,
//                                                 fontWeight: FontWeight.w600,
//                                                 color: const Color(0xFF667085),
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             Positioned(
//               top: -50.h,
//               child: GestureDetector(
//                 onTap: () {
//                   Navigator.of(context).pop();
//                 },
//                 child: Container(
//                   width: 45.w,
//                   height: 45.w,
//                   decoration: const BoxDecoration(
//                     color: Color(0xFF484640),
//                     shape: BoxShape.circle,
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black26,
//                         blurRadius: 6,
//                         spreadRadius: 1,
//                       ),
//                     ],
//                   ),
//                   child: Icon(Icons.close, color: Colors.white, size: 20.sp),
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   Future<String?> showRoomNumberBottomSheetUI(
//     BuildContext context,
//     String selectedRoomType,
//   ) async {
//     final provider = Provider.of<CheckAvailablityBybranchProvider>(
//       context,
//       listen: false,
//     );
//     final selectedType = provider.availabilityData?.availableCount.firstWhere(
//       (e) => e.roomTypeName == selectedRoomType,
//       orElse: () => AvailableByBranchRoomType(
//         roomTypeId: 0,
//         roomTypeName: '',
//         description: '',
//         adultCount: 0,
//         childCount: 0,
//         basePrice: 0.0,
//         discountDetails: [],
//         taxAmount: 0.0,
//         branchId: 0,
//         branchName: '',
//         squareFeet: '',
//         status: false,
//         totalAmount: 0.0,
//         totalAvailableRooms: 0,
//         roomDetails: [],
//         images: [],
//         taxDetails: [],
//         roomTypeAmenity: [],
//         addon: [],
//       ),
//     );
//     if (selectedType == null) {
//       ToastService.showError(context, "Please select a room type first.");
//
//       return null;
//     }
//     final usedRoomNumbers = roomDetails
//         .map((r) => r["roomNumber"])
//         .where((r) => r != null)
//         .cast<String>()
//         .toList();
//
//     final availableRooms = selectedType.roomDetails.where((r) {
//       final status = r.roomStatus.trim();
//       return (status == "Clean") && !usedRoomNumbers.contains(r.roomNo);
//     }).toList();
//
//     if (availableRooms.isEmpty) {
//       ToastService.showError(context, "No rooms available for this type.");
//
//       return null;
//     }
//     String? selectedRoom;
//     return await showModalBottomSheet<String>(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (ctx) {
//         final isTablet = ScreenUtil().screenWidth > 600;
//         final screenHeight = MediaQuery.of(context).size.height;
//
//         return StatefulBuilder(
//           builder: (context, setModalState) {
//             return Stack(
//               clipBehavior: Clip.none,
//               alignment: Alignment.topCenter,
//               children: [
//                 Container(
//                   padding: EdgeInsets.fromLTRB(20.w, 7.h, 20.w, 35.h),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.vertical(
//                       top: Radius.circular(isTablet ? 20.r : 24.r),
//                     ),
//                   ),
//                   child: SafeArea(
//                     top: false,
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           children: [
//                             Image.asset(
//                               'assets/images/room.png',
//                               height: isTablet ? 16.w : 22.w,
//                               width: isTablet ? 16.w : 22.w,
//                             ),
//                             SizedBox(width: 10.w),
//                             Expanded(
//                               child: Text(
//                                 'Select Room Number',
//                                 style: TextStyle(
//                                   fontSize: isTablet ? 9.sp : 14.sp,
//                                   fontWeight: FontWeight.w700,
//                                   color: const Color(0xFF000000),
//                                 ),
//                               ),
//                             ),
//                             IconButton(
//                               onPressed: () => Navigator.pop(context),
//                               icon: Icon(
//                                 Icons.close,
//                                 color: Colors.black,
//                                 size: isTablet ? 12.sp : 22.sp,
//                               ),
//                             ),
//                           ],
//                         ),
//                         SizedBox(height: 12.h),
//                         ConstrainedBox(
//                           constraints: BoxConstraints(
//                             maxHeight: screenHeight * 0.6,
//                           ),
//                           child: SingleChildScrollView(
//                             child: GridView.builder(
//                               shrinkWrap: true,
//                               physics: const NeverScrollableScrollPhysics(),
//                               itemCount: availableRooms.length,
//                               gridDelegate:
//                                   SliverGridDelegateWithFixedCrossAxisCount(
//                                     crossAxisCount: 5,
//                                     crossAxisSpacing: 8.w,
//                                     mainAxisSpacing: 8.h,
//                                     childAspectRatio: 2.2,
//                                   ),
//                               itemBuilder: (context, index) {
//                                 final room = availableRooms[index];
//                                 final isSelected = room.roomNo == selectedRoom;
//
//                                 return GestureDetector(
//                                   onTap: () {
//                                     setModalState(
//                                       () => selectedRoom = room.roomNo,
//                                     );
//                                     Future.delayed(
//                                       const Duration(milliseconds: 200),
//                                       () {
//                                         Navigator.pop(context, room.roomNo);
//                                       },
//                                     );
//                                   },
//                                   child: AnimatedContainer(
//                                     duration: const Duration(milliseconds: 200),
//                                     decoration: BoxDecoration(
//                                       color: isSelected
//                                           ? const Color(0xFF34AA65)
//                                           : const Color(0xFFFFFFFF),
//                                       borderRadius: BorderRadius.circular(6.r),
//                                       border: Border.all(
//                                         color: isSelected
//                                             ? const Color(0xFF34AA65)
//                                             : const Color(0xFFEFEFEF),
//                                         width: 1,
//                                       ),
//                                     ),
//                                     alignment: Alignment.center,
//                                     child: Text(
//                                       room.roomNo,
//                                       style: TextStyle(
//                                         fontSize: 12.sp,
//                                         fontWeight: FontWeight.w500,
//                                         color: isSelected
//                                             ? Colors.white
//                                             : const Color(0xFF000000),
//                                       ),
//                                     ),
//                                   ),
//                                 );
//                               },
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 Positioned(
//                   top: -50.h,
//                   child: GestureDetector(
//                     onTap: () {
//                       Navigator.of(context).pop();
//                     },
//                     child: Container(
//                       width: 45.w,
//                       height: 45.w,
//                       decoration: const BoxDecoration(
//                         color: Color(0xFF484640),
//                         shape: BoxShape.circle,
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black26,
//                             blurRadius: 6,
//                             spreadRadius: 1,
//                           ),
//                         ],
//                       ),
//                       child: Icon(
//                         Icons.close,
//                         color: Colors.white,
//                         size: 20.sp,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Widget _buildCounterRow({
//     required String img,
//     required Color iconColor,
//     required String label,
//     required int count,
//     required VoidCallback onIncrease,
//     required VoidCallback onDecrease,
//     bool roomTypeSelected = false,
//     int maxCount = 0,
//   }) {
//     final isTablet = ScreenUtil().screenWidth > 600;
//     final isDisabled = !roomTypeSelected;
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
//       child: Row(
//         children: [
//           Image.asset(img, width: 16.w, height: 16.h),
//           SizedBox(width: 6.w),
//           Expanded(
//             child: Text(
//               label,
//               style: TextStyle(
//                 fontSize: isTablet ? 8.sp : 13.sp,
//                 fontWeight: FontWeight.w600,
//                 color: const Color(0xFF3E3E3E),
//               ),
//             ),
//           ),
//           _buildCounterButton("-", onDecrease, isDisabled),
//           SizedBox(width: 4.w),
//           Container(
//             padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 2.h),
//             decoration: BoxDecoration(
//               border: Border.all(color: const Color(0xFF75985E)),
//               borderRadius: BorderRadius.circular(6.r),
//             ),
//             child: Text(
//               count.toString().padLeft(0, '0'),
//               style: TextStyle(
//                 fontSize: isTablet ? 8.sp : 13.sp,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           SizedBox(width: 4.w),
//           _buildCounterButton(
//             "+",
//             onIncrease,
//             isDisabled,
//             atMax: count >= maxCount,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildCounterButton(
//     String symbol,
//     VoidCallback onTap,
//     bool isDisabled, {
//     bool atMax = false,
//   }) {
//     final isTablet = ScreenUtil().screenWidth > 600;
//     final effectiveDisabled = isDisabled || atMax;
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 4.w),
//       child: GestureDetector(
//         onTap: effectiveDisabled ? null : onTap,
//         child: Container(
//           width: isTablet ? 30.h : 35.w,
//           height: isTablet ? 20.h : 24.h,
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(6.r),
//             border: Border.all(
//               color: effectiveDisabled
//                   ? Colors.grey.shade300
//                   : const Color(0xFFE2E8F0),
//             ),
//             color: effectiveDisabled
//                 ? Colors.grey.shade100
//                 : const Color(0xFFFAFBFE),
//           ),
//           alignment: Alignment.center,
//           child: Text(
//             symbol,
//             style: TextStyle(
//               fontSize: isTablet ? 8.sp : 16.sp,
//               fontWeight: FontWeight.w500,
//               color: effectiveDisabled ? Colors.grey : Colors.black,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Future<void> _openCalendarDialog() async {
//     final isDirectWalkIn = selectedTab == "Direct Walk -In";
//
//     DateTime firstDate;
//     DateTime? initialCheckInDate;
//
//     if (isDirectWalkIn) {
//       final now = DateTime.now();
//       firstDate = DateTime(now.year, now.month, now.day);
//       initialCheckInDate = firstDate;
//     } else {
//       firstDate = DateTime.now();
//       initialCheckInDate = checkInDate;
//     }
//
//     final config = CalendarDatePicker2Config(
//       calendarType: CalendarDatePicker2Type.range,
//       firstDate: firstDate,
//       currentDate: isDirectWalkIn
//           ? initialCheckInDate
//           : (checkInDate ?? DateTime.now()),
//       customModePickerIcon: isDirectWalkIn ? const SizedBox() : null,
//       // hides the mode picker for walk-in
//       controlsTextStyle: const TextStyle(fontWeight: FontWeight.w600),
//       selectedRangeHighlightColor: const Color(0xFF75985E).withOpacity(0.15),
//       selectedRangeDayTextStyle: const TextStyle(
//         color: Colors.white,
//         fontWeight: FontWeight.bold,
//       ),
//       selectedDayHighlightColor: const Color(0xFF75985E),
//       dayTextStyle: const TextStyle(color: Colors.black),
//       weekdayLabelTextStyle: const TextStyle(
//         fontWeight: FontWeight.w600,
//         color: Colors.black,
//       ),
//       selectableDayPredicate: isDirectWalkIn
//           ? (day) => day.isAfter(
//               initialCheckInDate!.subtract(const Duration(days: 1)),
//             )
//           : null,
//     );
//
//     // prepare initial
//     List<DateTime?> initialDates = [];
//     if (isDirectWalkIn) {
//       // For direct walk-in, only checkout date is selectable. Check-in is today.
//       initialDates.add(initialCheckInDate);
//       if (checkOutDate != null && checkOutDate!.isAfter(initialCheckInDate!)) {
//         initialDates.add(checkOutDate);
//       }
//     } else {
//       if (initialCheckInDate != null) initialDates.add(initialCheckInDate);
//       if (checkOutDate != null) initialDates.add(checkOutDate);
//     }
//
//     final result = await showDialog<List<DateTime?>>(
//       context: context,
//       builder: (ctx) {
//         List<DateTime?> selectedDates = List.from(initialDates);
//         TimeOfDay fromTime = isDirectWalkIn
//             ? TimeOfDay.fromDateTime(DateTime.now())
//             : TimeOfDay.fromDateTime(
//                 initialDates.isNotEmpty && initialDates[0] != null
//                     ? initialDates[0]!
//                     : DateTime.now(),
//               );
//
//         DateTime defaultCheckoutDateTime = DateTime.now().copyWith(
//           hour: 14,
//           minute: 0,
//         );
//         if (initialDates.isEmpty || initialDates.length <= 1) {
//           if (defaultCheckoutDateTime.isBefore(DateTime.now())) {
//             defaultCheckoutDateTime = defaultCheckoutDateTime.add(
//               const Duration(days: 1),
//             );
//           }
//         }
//         TimeOfDay toTime = TimeOfDay.fromDateTime(
//           initialDates.length > 1 && initialDates[1] != null
//               ? initialDates[1]!
//               : defaultCheckoutDateTime,
//         );
//         return Center(
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(16.r),
//             child: Material(
//               elevation: 10,
//               color: Colors.white,
//               child: ConstrainedBox(
//                 constraints: BoxConstraints(maxWidth: 340.w, maxHeight: 480.h),
//                 child: Padding(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: 8.w,
//                     vertical: 12.h,
//                   ),
//                   child: StatefulBuilder(
//                     builder: (contextSB, setStateSB) {
//                       return Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           SingleChildScrollView(
//                             physics: const BouncingScrollPhysics(),
//                             child: CalendarDatePicker2(
//                               config: config,
//                               value: selectedDates,
//                               onValueChanged: (dates) {
//                                 setStateSB(() {
//                                   if (isDirectWalkIn) {
//                                     selectedDates = [
//                                       initialCheckInDate,
//                                       if (dates.length > 1) dates[1],
//                                     ];
//                                   } else {
//                                     selectedDates = List.from(dates);
//                                   }
//                                 });
//                               },
//                             ),
//                           ),
//
//                           const SizedBox(height: 12),
//
//                           Container(
//                             padding: EdgeInsets.symmetric(vertical: 5.h),
//                             margin: EdgeInsets.symmetric(horizontal: 10.w),
//                             decoration: BoxDecoration(
//                               color: Color(0xFFEBFAF2),
//                               borderRadius: BorderRadius.circular(8.r),
//                             ),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment
//                                   .spaceAround, // Center the items
//                               children: [
//                                 if (!isDirectWalkIn)
//                                   Expanded(
//                                     child: Column(
//                                       crossAxisAlignment: CrossAxisAlignment
//                                           .center, // Center the content
//                                       children: [
//                                         Text(
//                                           selectedDates.isNotEmpty &&
//                                                   selectedDates[0] != null
//                                               ? 'From: ${DateFormat('dd MMM').format(selectedDates[0]!)}'
//                                               : 'From: -',
//                                           style: TextStyle(
//                                             fontSize: 12.sp,
//                                             color: Colors.grey[700],
//                                           ),
//                                         ),
//                                         SizedBox(height: 4.h),
//                                         GestureDetector(
//                                           onTap: () async {
//                                             final pickedTime =
//                                                 await showTimePicker(
//                                                   context: context,
//                                                   initialTime: fromTime,
//                                                 );
//                                             if (pickedTime != null) {
//                                               setStateSB(() {
//                                                 fromTime = pickedTime;
//                                               });
//                                             }
//                                           },
//                                           child: Row(
//                                             mainAxisAlignment:
//                                                 MainAxisAlignment.center,
//                                             children: [
//                                               Icon(
//                                                 Icons.access_time,
//                                                 size: 14.sp,
//                                                 color: const Color(0xFF75985E),
//                                               ),
//                                               SizedBox(width: 4.w),
//                                               Text(
//                                                 fromTime.format(context),
//                                                 style: TextStyle(
//                                                   fontSize: 13.sp,
//                                                   fontWeight: FontWeight.w600,
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 if (isDirectWalkIn)
//                                   Expanded(
//                                     child: Column(
//                                       children: [
//                                         Text(
//                                           'Check-in is today',
//                                           style: TextStyle(
//                                             fontSize: 12.sp,
//                                             fontWeight: FontWeight.w600,
//                                             color: Colors.black87,
//                                           ),
//                                         ),
//                                         Text(
//                                           DateFormat(
//                                             'dd MMM, yyyy',
//                                           ).format(initialCheckInDate!),
//                                           style: TextStyle(
//                                             fontSize: 12.sp,
//                                             color: Colors.grey[700],
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 Expanded(
//                                   child: GestureDetector(
//                                     onTap: () async {
//                                       final pickedTime = await showTimePicker(
//                                         context: context,
//                                         initialTime: toTime,
//                                       );
//                                       if (pickedTime != null) {
//                                         setStateSB(() {
//                                           toTime = pickedTime;
//                                         });
//                                       }
//                                     },
//                                     child: Column(
//                                       crossAxisAlignment: CrossAxisAlignment
//                                           .center, // Center the content
//                                       children: [
//                                         Text(
//                                           selectedDates.length > 1 &&
//                                                   selectedDates[1] != null
//                                               ? 'To: ${DateFormat('dd MMM').format(selectedDates[1]!)}'
//                                               : 'To: -',
//                                           style: TextStyle(
//                                             fontSize: 12.sp,
//                                             color: Colors.grey[700],
//                                           ),
//                                         ),
//                                         SizedBox(height: 4.h),
//                                         Row(
//                                           mainAxisAlignment:
//                                               MainAxisAlignment.center,
//                                           children: [
//                                             Icon(
//                                               Icons.access_time,
//                                               size: 14.sp,
//                                               color: const Color(0xFF75985E),
//                                             ),
//                                             SizedBox(width: 4.w),
//                                             Text(
//                                               toTime.format(context),
//                                               style: TextStyle(
//                                                 fontSize: 13.sp,
//                                                 fontWeight: FontWeight.w600,
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//
//                           const SizedBox(height: 12),
//
//                           // action buttons
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.end,
//                             children: [
//                               TextButton(
//                                 onPressed: () {
//                                   Navigator.of(ctx).pop(null);
//                                 },
//                                 child: Text(
//                                   'CANCEL',
//                                   style: TextStyle(
//                                     fontWeight: FontWeight.w500,
//                                     color: Colors.grey[700],
//                                     fontSize: 13.sp,
//                                   ),
//                                 ),
//                               ),
//                               SizedBox(width: 8.w),
//                               TextButton(
//                                 onPressed: () {
//                                   List<DateTime?> adjusted = List.from(
//                                     selectedDates,
//                                   );
//                                   if (adjusted.isEmpty) {
//                                     Navigator.of(ctx).pop(null);
//                                     return;
//                                   }
//
//                                   if (!isDirectWalkIn) {
//                                     if (selectedDates.length == 1) {
//                                       ToastService.showError(
//                                         ctx,
//                                         'Please select both check-in and check-out dates.',
//                                       );
//                                       return;
//                                     }
//                                   }
//
//                                   DateTime? fromDate = adjusted.isNotEmpty
//                                       ? adjusted[0]
//                                       : null;
//                                   DateTime? toDate = adjusted.length > 1
//                                       ? adjusted[1]
//                                       : null;
//
//                                   if (isDirectWalkIn) {
//                                     fromDate = initialCheckInDate;
//                                     toDate = selectedDates.length > 1
//                                         ? selectedDates[1]
//                                         : null;
//                                     if (toDate == null) {
//                                       ToastService.showError(
//                                         ctx,
//                                         'Please select a check-out date.',
//                                       );
//                                       return;
//                                     }
//                                   }
//
//                                   if (fromDate != null) {
//                                     fromDate = DateTime(
//                                       fromDate.year,
//                                       fromDate.month,
//                                       fromDate.day,
//                                       fromTime.hour,
//                                       fromTime.minute,
//                                     );
//                                   }
//                                   if (toDate != null) {
//                                     toDate = DateTime(
//                                       toDate.year,
//                                       toDate.month,
//                                       toDate.day,
//                                       toTime.hour,
//                                       toTime.minute,
//                                     );
//                                   }
//
//                                   final finalAdjusted = <DateTime?>[
//                                     fromDate,
//                                     toDate,
//                                   ];
//
//                                   Navigator.of(ctx).pop(finalAdjusted);
//                                 },
//                                 child: Text(
//                                   'OK',
//                                   style: TextStyle(
//                                     fontWeight: FontWeight.w700,
//                                     color: const Color(0xFF75985E),
//                                     fontSize: 13.sp,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       );
//                     },
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//
//     if (result != null && result.isNotEmpty) {
//       setState(() {
//         List<DateTime?> adjustedDates = List.from(result);
//         if (isDirectWalkIn && adjustedDates.length > 1) {
//           final now = DateTime.now();
//           checkInDate = DateTime(
//             now.year,
//             now.month,
//             now.day,
//             now.hour,
//             now.minute,
//           );
//           checkOutDate = adjustedDates[1];
//           if (checkOutDate != null) {
//             checkOutDate = DateTime(
//               checkOutDate!.year,
//               checkOutDate!.month,
//               checkOutDate!.day,
//               12,
//               0, // Force 12 PM
//             );
//           }
//         } else {
//           checkInDate = adjustedDates.isNotEmpty ? adjustedDates[0] : null;
//           checkOutDate = adjustedDates.length > 1 ? adjustedDates[1] : null;
//
//           // clear room selections
//           for (var room in roomDetails) {
//             room["roomType"] = null;
//             room["roomNumber"] = null;
//             room["selectedItems"] = null;
//           }
//           _prefilled = false;
//         }
//       });
//
//       if (checkInDate != null && checkOutDate != null) {
//         final availabilityProvider =
//             Provider.of<CheckAvailablityBybranchProvider>(
//               context,
//               listen: false,
//             );
//         availabilityProvider.checkAvailabilityByBranch(
//           checkInDate!,
//           checkOutDate!,
//           context: context,
//         );
//       }
//     }
//   }
// }
//
// class KeyboardAvoidingWrapper extends StatelessWidget {
//   final Widget child;
//   final bool enable;
//
//   const KeyboardAvoidingWrapper({
//     super.key,
//     required this.child,
//     this.enable = true,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     if (!enable) return child;
//
//     return SingleChildScrollView(
//       reverse: false,
//       child: Padding(
//         padding: EdgeInsets.only(
//           bottom: MediaQuery.of(context).viewInsets.bottom,
//         ),
//         child: child,
//       ),
//     );
//   }
// }
