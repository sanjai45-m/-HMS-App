import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/providers/payment_method/payment_method_provider.dart';
import 'package:hms_backoffice/views/stay_view/stay_view_ui.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/helpers.dart';
import '../../models/account/account_list_model.dart';
import '../../models/razorpay/razorpay_response_model.dart';
import '../../models/stay_view/stay_view_model.dart';
import '../../models/stay_view/stay_view_room_checkout_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../../providers/razorpay/create_razorpay_qr.dart';
import '../../providers/razorpay/razorpay_qr_details.dart';
import '../../providers/razorpay/razorpay_response.dart';
import '../../providers/stay_view/stay_view_provider.dart';
import '../../providers/stay_view/stay_view_room_checkout.dart';
import '../../widgets/directwalk_in/directwalk_in_cards.dart';
import '../../widgets/new_label_fields.dart';
import '../razorpay/qr_payment_dialog.dart';

class StayViewCheckoutPage extends StatefulWidget {
  final RoomType roomType;
  final RoomDetail room;

  const StayViewCheckoutPage({
    super.key,
    required this.roomType,
    required this.room,
  });

  @override
  State<StayViewCheckoutPage> createState() => _StayViewCheckoutPageState();
}

class _StayViewCheckoutPageState extends State<StayViewCheckoutPage>
    with TickerProviderStateMixin {
  List<Map<String, dynamic>> paymentEntries = [];
  bool _taxesExpanded = true;
  bool _additionalExpanded = true;
  String _selectedPayment = 'Cash';
  bool _packagesExpanded = true;
  bool _servicesExpanded = true;
  bool _isBootstrappingPayments = true;
  bool _orderChargesExpanded = true;
  bool _laundryChargesExpanded = true;
  late final AnimationController _packagesArrowController;
  late final AnimationController _servicesArrowController;
  late final AnimationController _orderChargesArrowController;
  late final AnimationController _laundryChargesArrowController;
  late Razorpay _razorpay;
  int? _currentPayIndex;
  bool _razorpayOpen = false;
  bool _showBankAccountIdField = false;
  final TextEditingController _bankSearchController = TextEditingController();
  final FocusNode _bankSearchFocusNode = FocusNode();
  Timer? _qrPollingTimer;
  int _qrPollingAttempts = 0;
  final int _qrMaxPollingAttempts = 40;
  final Duration _qrPollingInterval = const Duration(seconds: 3);
  String? _currentQrId;
  bool _isQrDialogOpen = false;
  bool _isPollingInProgress = false;
  final Map<int, String> _activeQrIds = {};
  final String _secureStoreKey = 'pending_qr_ids_secure';
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final TextEditingController _checkoutDiscountController = TextEditingController();
  double _checkoutDiscount = 0.0;
  final TextEditingController _amountController = TextEditingController(
    text: '₹ 0.00',
  );
  double _initialAmountDue = 0.0;
  final TextEditingController _partialReasonController =
      TextEditingController();
  String _partialPaymentReason = '';
  bool _showPartialReason = false;

  late final AnimationController _taxesArrowController;
  late final AnimationController _additionalArrowController;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<PaymentMethodProvider>().fetchPaymentMethods(
        statusType: "active",
      );
    });
    _checkoutDiscountController.addListener(() {
      final raw = _checkoutDiscountController.text.replaceAll(RegExp(r'[^0-9.]'), '');
      final entered = double.tryParse(raw) ?? 0.0;

      final reservation = widget.room.reservation?.roomDetail;
      final billTotal = reservation?.grandTotal ?? 0.0;
      final paidAlready = reservation?.totalPaid ?? 0.0;

      final maxAllowed = (billTotal - paidAlready).clamp(0.0, double.infinity);

      double finalValue = entered;

      if (entered > maxAllowed) {
        finalValue = maxAllowed;

        _checkoutDiscountController.removeListener(() {});
        _checkoutDiscountController.text = maxAllowed.toStringAsFixed(2);
        _checkoutDiscountController.selection = TextSelection.fromPosition(
          TextPosition(offset: _checkoutDiscountController.text.length),
        );

        ToastService.showError(
          context,
          'Discount cannot exceed due amount ₹ ${maxAllowed.toStringAsFixed(2)}',
        );
      }

      setState(() {
        _checkoutDiscount = finalValue;
      });
    });
    _taxesArrowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      value: _taxesExpanded ? 1.0 : 0.0,
    );
    _additionalArrowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      value: _additionalExpanded ? 1.0 : 0.0,
    );
    _packagesArrowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      value: _packagesExpanded ? 1.0 : 0.0,
    );
    _servicesArrowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      value: _servicesExpanded ? 1.0 : 0.0,
    );
    _orderChargesArrowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      value: _orderChargesExpanded ? 1.0 : 0.0,
    );
    _laundryChargesArrowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      value: _laundryChargesExpanded ? 1.0 : 0.0,
    );
    final firstAmountController = TextEditingController();
    final firstRefController = TextEditingController();
    final firstFocusNode = FocusNode();

    firstFocusNode.addListener(() {
      if (!firstFocusNode.hasFocus) {
        _ensureValidAmountForController(firstAmountController);
        _updateAmountControllerWithRemaining();
      }
    });

    paymentEntries.add({
      "amountController": firstAmountController,
      "refController": firstRefController,
      "focusNode": firstFocusNode,
      "paymentMethod": null,
      "isLocked": false,
    });

    _attachAmountControllerListener(firstAmountController);

    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleRazorpaySuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleRazorpayError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

    _loadPendingQrIdsFromSecureStorage();
  }

  @override
  void dispose() {
    _taxesArrowController.dispose();
    _additionalArrowController.dispose();
    _checkoutDiscountController.dispose();
    _amountController.dispose();
    _servicesArrowController.dispose();
    _packagesArrowController.dispose();
    _orderChargesArrowController.dispose();
    _laundryChargesArrowController.dispose();
    for (final entry in paymentEntries) {
      try {
        (entry["amountController"] as TextEditingController?)?.removeListener(
          _onPaymentEntriesChanged,
        );
        (entry["amountController"] as TextEditingController?)?.dispose();
        (entry["refController"] as TextEditingController?)?.dispose();
        (entry["focusNode"] as FocusNode?)?.dispose();
      } catch (_) {}
    }
    _stopQrPolling();
    try {
      _razorpay.clear();
    } catch (_) {}
    _partialReasonController.dispose();
    super.dispose();
  }

  bool _requiresBankAccount(String? method) {
    final m = method?.replaceAll(" ", "").toLowerCase();
    return m == "pos-indianbank"||
        m == "pos" ||
        m == "paytm" ||
        m == "upi";
  }

  RoomBookingDetail? get _reservation => widget.room?.reservation?.roomDetail;

  bool get _isVipGuest {
    return widget.room.reservation?.overAllBookingDetails.isVipGuest == true;
  }

  CustomerDetail? get _primaryGuest {
    final guest = widget.room?.reservation?.customerDetailDto;
    if (guest == null) return null;
    if (guest.primaryGuest) return guest;
    return guest;
  }

  void _toggleLaundryCharges() {
    setState(() {
      _laundryChargesExpanded = !_laundryChargesExpanded;
      if (_laundryChargesExpanded) {
        _laundryChargesArrowController.forward();
      } else {
        _laundryChargesArrowController.reverse();
      }
    });
  }

  int _calculateNights(DateTime checkIn, DateTime checkOut) {
    final start = DateTime(checkIn.year, checkIn.month, checkIn.day);
    final end = DateTime(checkOut.year, checkOut.month, checkOut.day);
    return end.difference(start).inDays.clamp(0, 999);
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

    ToastService.showSuccess(context, 'Payment successful — verifying...');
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
            ToastService.showError(
              context,
              razorpayProvider.error ?? 'Verification failed',
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ToastService.showError(context, 'Verification error: $e');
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
    ToastService.showError(context, message);
    _razorpayOpen = false;
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ToastService.showError(
      context,
      'External wallet selected: ${response.walletName}',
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

    final contact = _primaryGuest?.mobile ?? '';
    final namePrefill = (_primaryGuest?.name?.trim().isNotEmpty == true)
        ? _primaryGuest!.name!.trim()
        : 'Intellistay';
    final email = _primaryGuest?.email ?? '';
    final options = <String, dynamic>{
      'key': 'rzp_live_oh5EvAYNRPzxLQ',
      'order_id': orderId,
      'amount': amountInPaise,
      'currency': 'INR',
      'name': 'Intellistay',

      ///Intellistay
      'description': 'Booking Payment',
      'prefill': {'contact': contact, 'email': email, 'name': namePrefill},
      'theme': {'color': '#75985E'},
    };
    try {
      debugPrint('Opening Razorpay with options: ${jsonEncode(options)}');
      _razorpay.open(options);
    } catch (e, st) {
      debugPrint('Error opening Razorpay: $e\n$st');
      ToastService.showError(context, 'Could not open payment gateway: $e');
      _razorpayOpen = false;
    }
  }

  void _showPaymentChoiceSheet({
    required int amountInPaise,
    required int payEntryIndex,
    required String? orderId,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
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
                          fontSize: isTablet ? 8.sp : 15.sp,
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
                                fontSize: isTablet ? 8.sp : 13.sp,
                                color: Color(0xff000000),
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'Generate a one-time UPI QR for ₹${(amountInPaise / 100).toStringAsFixed(2)}',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: isTablet ? 8.sp : 11.5.sp,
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
                    ToastService.showError(
                      context,
                      'Unable to open checkout (missing order id)',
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
                                fontSize: isTablet ? 8.sp : 13.sp,
                                color: Color(0xff000000),
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'Open Razorpay checkout',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: isTablet ? 8.sp : 11.5.sp,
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

  double get _totalCollected => _sumPaymentEntries();

  bool get _isFullPayment {
    if (_isVipGuest) return true;
    return (_totalCollected >= _initialAmountDue - 0.01);
  }

  bool get _isPartialPayment {
    if (_isVipGuest) return false;
    return _totalCollected >= 0 && !_isFullPayment;
  }

  Future<void> _createAndShowQr({
    required int amountInPaise,
    required int payEntryIndex,
  }) async {
    final provider = Provider.of<CreateRazorpayQrCodeProvider>(
      context,
      listen: false,
    );
    final name = 'Intellistay - ${_primaryGuest?.name ?? 'Guest'}';
    final ok = await provider.createQrCode(
      name: name,
      amountInPaise: amountInPaise,
    );
    if (!ok) {
      debugPrint('[Reservation] createQrCode failed error=${provider.error}');
      ToastService.showError(context, provider.error ?? 'Failed to create QR');
      return;
    }

    final imageUrl = provider.imageUrl;
    final qrId = provider.qrId;

    debugPrint('[Reservation] createQrCode OK qrId=$qrId imageUrl=$imageUrl');

    if (imageUrl == null || qrId == null) {
      ToastService.showError(context, "QR created but image or id missing");
      return;
    }

    _currentQrId = qrId;
    _activeQrIds[payEntryIndex] = qrId;
    await _savePendingQrIdsToSecureStorage();
    debugPrint(
      '[Reservation] persisted pending qrId for payIndex=$payEntryIndex qrId=$qrId',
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
      debugPrint('[Reservation] QR dialog closed by user (then). qrId=$qrId');
      _isQrDialogOpen = false;
    });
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
      // prevent overlapping executions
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

            // populate ref field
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

            // remove persisted entry so it won't be rechecked later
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
              ToastService.showSuccess(context, 'Payment received (QR).');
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

        // Try to close the dialog regardless of _isQrDialogOpen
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
          ToastService.showError(
            context,
            'QR expired or payment not received.',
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
              ToastService.showSuccess(context, 'Payment received (QR).');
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

  double _parseNumber(String s) {
    final cleaned = s.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  double _sumPaymentEntriesExcludingController(TextEditingController? exclude) {
    double sum = 0.0;
    for (final entry in paymentEntries) {
      final ctrl = (entry["amountController"] as TextEditingController?);
      if (ctrl == null) continue;
      if (ctrl == exclude) continue;
      sum += _parseNumber(ctrl.text);
    }
    return sum;
  }

  void _ensureValidAmountForController(TextEditingController controller) {
    final raw = controller.text;
    final val = _parseNumber(raw);
    final remainingForThis =
        (_initialAmountDue - _sumPaymentEntriesExcludingController(controller))
            .clamp(0.0, double.infinity);

    if (val <= 0) {
      return;
    }

    if (val > remainingForThis) {
      final fixed = remainingForThis.toStringAsFixed(2);
      controller.removeListener(_onPaymentEntriesChanged);
      controller.text = fixed;
      controller.selection = TextSelection.fromPosition(
        TextPosition(offset: controller.text.length),
      );
      _attachAmountControllerListener(controller);

      if (!_isBootstrappingPayments) {
        ToastService.showError(
          context,
          'Amount cannot exceed remaining ₹ ${remainingForThis.toStringAsFixed(2)}',
        );
      }
    }
  }

  void _validateAllEntriesOrShowErrorAndRun(VoidCallback onValid) {
    if (_isVipGuest) {
      onValid();
      return;
    }
    if (_initialAmountDue <= 0) {
      paymentEntries.clear();
      onValid();
      return;
    }

    if (paymentEntries.isEmpty) {
      ToastService.showError(context, 'No payment entries present.');
      return;
    }

    double total = 0.0;
    for (int i = 0; i < paymentEntries.length; i++) {
      final entry = paymentEntries[i];
      final amtCtrl = entry["amountController"] as TextEditingController?;
      final refCtrl = entry["refController"] as TextEditingController?;
      final method = entry["paymentMethod"];
      final bool isLocked = entry["isLocked"] == true;

      final amt = _parseNumber(amtCtrl?.text ?? '');
      final methodStr = (method ?? '').toString().trim();
      final bool hasMethod = methodStr.isNotEmpty;
      final bool isOnline = methodStr == 'Card' || methodStr == 'UPI';

      if (amt > 0 && !hasMethod) {
        ToastService.showError(
          context,
          'Please select a payment method for Payment ${i + 1}.',
        );
        return;
      }

      if (amt > 0 && _requiresBankAccount(method)) {
        if (entry["selectedAccountId"] == null) {
          ToastService.showError(
            context,
            "Please select bank account for Payment ${i + 1}.",
          );
          return;
        }
      }

      //
      // if (hasMethod && amt <= 0) {
      //   ToastService.showError(
      //     context,
      //     'Please enter a valid amount for Payment ${i + 1}.',
      //   );
      //   return;
      // }

      // if (isOnline && amt > 0 && !isLocked) {
      //   ToastService.showError(
      //     context,
      //     'Please complete online payment for Payment ${i + 1} using Pay Now, or change method to Cash.',
      //   );
      //   return;
      // }

      // if (isOnline && amt > 0 && (refCtrl?.text.trim().isEmpty ?? true)) {
      //   ToastService.showError(
      //     context,
      //     'Reference No is required for ${methodStr} (Payment ${i + 1}).',
      //   );
      //   return;
      // }

      total += amt;
    }

    final double due = _initialAmountDue <= 0 ? 0.0 : _initialAmountDue;

    if (total == 0 && due > 0) {
      if (_partialPaymentReason.isEmpty) {
        ToastService.showError(
          context,
          'Please provide a reason for not collecting any payment.',
        );
        return;
      }
    } else if (due > 0 && total < due - 0.009) {
      if (_partialPaymentReason.isEmpty) {
        ToastService.showError(
          context,
          'Please provide a reason for partial payment.',
        );
        return;
      }
    }

    if (total > due + 0.009) {
      ToastService.showError(
        context,
        'Total payment (₹ ${total.toStringAsFixed(2)}) exceeds due amount (₹ ${due.toStringAsFixed(2)}).',
      );
      return;
    }

    onValid();
  }

  double _sumPaymentEntries() {
    double sum = 0.0;
    for (final entry in paymentEntries) {
      final txt =
          (entry["amountController"] as TextEditingController?)?.text ?? '';
      sum += _parseNumber(txt);
    }
    return sum;
  }

  void _updateAmountControllerWithRemaining() {
    final remaining = (_initialAmountDue - _sumPaymentEntries()).clamp(
      0.0,
      double.infinity,
    );
    _amountController.text = '₹ ${remaining.toStringAsFixed(2)}';
    setState(() {});
  }

  void _onPaymentEntriesChanged() {
    if (_isBootstrappingPayments) return;

    _updateAmountControllerWithRemaining();

    final shouldShowReason = _initialAmountDue > 0 && !_isFullPayment;

    if (_showPartialReason != shouldShowReason) {
      setState(() {
        _showPartialReason = shouldShowReason;
        if (!shouldShowReason) {
          _partialReasonController.clear();
          _partialPaymentReason = '';
        }
      });
    }
  }

  void _toggleTaxes() {
    setState(() {
      _taxesExpanded = !_taxesExpanded;
      if (_taxesExpanded) {
        _taxesArrowController.forward();
      } else {
        _taxesArrowController.reverse();
      }
    });
  }

  void _toggleAdditional() {
    setState(() {
      _additionalExpanded = !_additionalExpanded;
      if (_additionalExpanded) {
        _additionalArrowController.forward();
      } else {
        _additionalArrowController.reverse();
      }
    });
  }

  void _togglePackages() {
    setState(() {
      _packagesExpanded = !_packagesExpanded;
      if (_packagesExpanded) {
        _packagesArrowController.forward();
      } else {
        _packagesArrowController.reverse();
      }
    });
  }

  void _toggleServices() {
    setState(() {
      _servicesExpanded = !_servicesExpanded;
      if (_servicesExpanded) {
        _servicesArrowController.forward();
      } else {
        _servicesArrowController.reverse();
      }
    });
  }

  void _toggleOrderCharges() {
    setState(() {
      _orderChargesExpanded = !_orderChargesExpanded;
      if (_orderChargesExpanded) {
        _orderChargesArrowController.forward();
      } else {
        _orderChargesArrowController.reverse();
      }
    });
  }

  void _attachAmountControllerListener(TextEditingController controller) {
    late VoidCallback listener;
    listener = () {
      final raw = controller.text;
      final val = _parseNumber(raw);
      final remaining =
          (_initialAmountDue -
                  _sumPaymentEntriesExcludingController(controller))
              .clamp(0.0, double.infinity);
      if (val > remaining) {
        final fixed = remaining.toStringAsFixed(2);
        controller.removeListener(listener);
        controller.text = fixed;
        controller.selection = TextSelection.fromPosition(
          TextPosition(offset: controller.text.length),
        );
        if (!_isBootstrappingPayments && mounted) {
          ToastService.showError(
            context,
            'Amount cannot exceed remaining ₹ ${remaining.toStringAsFixed(2)}',
          );
        }
        controller.addListener(listener);
      }
      _onPaymentEntriesChanged();
    };
    try {
      controller.removeListener(_onPaymentEntriesChanged);
    } catch (_) {}
    controller.addListener(listener);
  }

  @override
  Widget build(BuildContext context) {
    final roomType = widget.roomType;

    final roomDetail = widget.room;

    final RoomBookingDetail? reservation = roomDetail?.reservation?.roomDetail;
    int noOfDays = 0;
    if (reservation != null) {
      final checkIn = reservation.checkInDate;
      final checkOut = reservation.checkOutDate;
      noOfDays = _calculateNights(checkIn, checkOut);
    }

    final CustomerDetail? guest = roomDetail?.reservation?.customerDetailDto;

    final RoomBookingDetail? bookingDetail =
        roomDetail?.reservation?.roomDetail;
    final bool isOtaBooking =
        widget.room.reservation?.overAllBookingDetails.isOtaBooking ?? false;
    final double roomCharge = isOtaBooking
        ? (bookingDetail?.basePrice ?? 0)
        : (bookingDetail?.basePrice ?? 0) * noOfDays;
    // Taxes
    final List<Tax> roomTaxes = bookingDetail?.taxes ?? [];
    final double totalRoomTax = roomTaxes.fold(
      0.0,
      (sum, t) => sum + (t.taxAmount),
    );

    // Add-ons
    final List<AddOnDetail> addOns = bookingDetail?.addOnDetails ?? [];
    final double addOnTotal = addOns.fold(0, (sum, a) => sum + a.basedPrice);
    final double addOnTaxTotal = addOns.fold(
      0,
      (sum, a) => sum + a.taxes.fold(0, (s, tax) => s + tax.taxAmount),
    );

    final List<OrderDetail> orders = bookingDetail?.orderDetails ?? [];
    final double orderTotal = orders.fold(
      0,
      (sum, order) => sum + order.totalPrice,
    );
    final double orderTaxTotal = orders.fold(
      0,
      (sum, order) =>
          sum +
          order.foodDetails.fold(
            0,
            (foodSum, food) =>
                foodSum +
                food.taxes.fold(0, (taxSum, tax) => taxSum + tax.taxAmount),
          ),
    );

    // Packages
    final List<PackageDetail> packages = bookingDetail?.packageDetails ?? [];
    final double packageTotal = packages.fold(
      0,
      (sum, p) => sum + p.totalPrice,
    );
    final double packageTaxTotal = packages.fold(
      0,
      (sum, p) => sum + p.taxes.fold(0, (s, tax) => s + tax.taxAmount),
    );

    // Services
    final List<StayViewServiceDetail> services =
        bookingDetail?.serviceDetails ?? [];
    final double serviceTotal = services.fold(
      0,
      (sum, s) => sum + s.totalPrice,
    );
    final double serviceTaxTotal = services.fold(
      0,
      (sum, s) =>
          sum + s.serviceTaxDetails.fold(0, (s2, tax) => s2 + tax.taxAmount),
    );
    final laundryRequests = widget.room.reservation?.laundryRequest ?? [];
    final double laundryTotal = laundryRequests.fold(
      0,
      (sum, laundry) => sum + laundry.grandTotal,
    );
    final double laundryTaxTotal = laundryRequests.fold(
      0,
      (sum, laundry) =>
          sum +
          laundry.laundryTaxes.fold(0, (taxSum, tax) => taxSum + tax.taxAmount),
    );
    // final double billTotal =
    //     reservation!.grandTotal
    //         +
    //     addOnTotal +
    //     addOnTaxTotal +
    //     packageTotal +
    //     serviceTotal +
    //     serviceTaxTotal +
    //     orderTotal;
    final double billTotal = reservation!.grandTotal;
    final discount = reservation!.additionalDiscountValue;
    final double paidAlready = reservation?.totalPaid ?? 0.0;
    // final double totalbill = billTotal;
    final double manualDiscount = _checkoutDiscount;
    final double totalbill = (billTotal - manualDiscount)
        .clamp(0.0, double.infinity);
    // final double amountDueRaw = billTotal - paidAlready;
    // final double amountDue = amountDueRaw < 0 ? 0.0 : amountDueRaw;

    final double amountDue = _isVipGuest
        ? 0.0
        : ((totalbill - paidAlready) < 0
        ? 0.0
        : (totalbill - paidAlready));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_initialAmountDue != amountDue) {
        // _initialAmountDue = amountDue;
        // _amountController.text = '₹ ${amountDue.toStringAsFixed(2)}';
        _initialAmountDue = _isVipGuest ? 0.0 : amountDue;
        _amountController.text = '₹ ${_initialAmountDue.toStringAsFixed(2)}';

        _updateAmountControllerWithRemaining();
      }

      if (_isBootstrappingPayments) {
        if (_initialAmountDue > 0 && paymentEntries.isNotEmpty) {
          final firstCtrl =
              paymentEntries[0]["amountController"] as TextEditingController?;
          if (firstCtrl != null) {
            if (firstCtrl.text.trim().isEmpty) {
              firstCtrl.text = amountDue.toStringAsFixed(2);
              firstCtrl.selection = TextSelection.fromPosition(
                TextPosition(offset: firstCtrl.text.length),
              );
            }
            try {
              firstCtrl.removeListener(_onPaymentEntriesChanged);
            } catch (_) {}
            firstCtrl.addListener(_onPaymentEntriesChanged);
          }
        }
      }

      _isBootstrappingPayments = false;
      _onPaymentEntriesChanged();
    });

    final orderItems = _getOrderItemsForRoom(reservation, widget.room.roomId);

    // Colors
    const pageBg = Color(0xFFF6F6F6);
    const headerGreen = Color(0xFFD6EFE0);
    const accentGreen = Color(0xFF3EAF7C);
    const mutedText = Color(0xFF4A4A4A);
    const subText = Color(0xFF5B5B5B);
    const inputFill = Color(0xFFF9F9F9);

    return ResponsiveBuilder(
      builder: (context, sizing) {
        final bool isOtaBooking =
            widget.room.reservation?.overAllBookingDetails.isOtaBooking ??
            false;
        final sizingInfo = getDeviceType(MediaQuery.of(context).size);
        final isTablet = sizingInfo == DeviceScreenType.tablet;
        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            backgroundColor: pageBg,
            bottomNavigationBar: _buildBottomBar(),
            appBar: _buildAppBar(headerGreen),
            body: SingleChildScrollView(
              child: Container(
                color: Colors.white,
                padding: EdgeInsets.all(22.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeaderInfo(mutedText, subText),

                    SizedBox(height: 14.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 12.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEFDF4),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Room ${roomDetail.roomNumber ?? '-'} — ${roomType.roomTypeName}',
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 14.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          _labelValueRow(
                            Icons.person_outline,
                            'Guest Name:',
                            guest?.name ?? 'N/A',
                          ),
                          _labelValueRow(
                            Icons.phone_outlined,
                            'Phone:',
                            '+91 ${guest?.mobile ?? 'N/A'}',
                          ),
                          if (guest?.email.isNotEmpty ?? false) ...[
                            _labelValueRow(
                              Icons.email_outlined,
                              'Email:',
                              guest!.email,
                            ),
                          ],
                        ],
                      ),
                    ),

                    SizedBox(height: 12.h),
                    _twoColumnRow(
                      left: 'Room Charges ($noOfDays nights)',
                      right: '₹${roomCharge.toStringAsFixed(2)}',
                      leftStyle: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                      rightStyle: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    if (roomTaxes.isNotEmpty) ...[
                      SizedBox(height: 12.h),
                      _expandableSection(
                        title: 'Taxes',
                        amount: '₹${(totalRoomTax).toStringAsFixed(2)}',
                        expanded: _taxesExpanded,
                        toggle: _toggleTaxes,
                        animationController: _taxesArrowController,
                        children: roomTaxes
                            .map(
                              (t) => _chargeLine(
                                '${t.taxName} (${t.taxPercentage.toStringAsFixed(1)}%)',
                                '₹${t.taxAmount.toStringAsFixed(2)}',
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    if (addOns.isNotEmpty) ...[
                      SizedBox(height: 8.h),
                      _expandableSection(
                        title: 'AddOn Charges',
                        amount:
                            '₹${(addOnTotal + addOnTaxTotal).toStringAsFixed(2)}',
                        expanded: _additionalExpanded,
                        toggle: _toggleAdditional,
                        animationController: _additionalArrowController,
                        children: addOns.expand((a) {
                          final taxLines = a.taxes
                              .map(
                                (t) => _chargeLine(
                                  '  ${t.taxName} (${t.taxPercentage.toStringAsFixed(1)}%)',
                                  '₹${t.taxAmount.toStringAsFixed(2)}',
                                ),
                              )
                              .toList();
                          return [
                            _chargeLine(
                              'AddOn',
                              '₹${a.basedPrice.toStringAsFixed(2)}',
                            ),
                            ...taxLines,
                          ];
                        }).toList(),
                      ),
                    ],
                    if (laundryRequests.isNotEmpty) ...[
                      SizedBox(height: 5.h),
                      _expandableSection(
                        title: 'Laundry Charges',
                        amount: '₹${(laundryTotal).toStringAsFixed(2)}',
                        expanded: _laundryChargesExpanded,
                        toggle: _toggleLaundryCharges,
                        animationController: _laundryChargesArrowController,
                        children: laundryRequests.expand((laundry) {
                          return laundry.laundryProducts.map((product) {
                            return Padding(
                              padding: EdgeInsets.only(
                                left: 8.w,
                                bottom: 2.h,
                                top: 4.h,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${product.productName} - ${product.serviceName} (x${product.quantity})',
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 11.sp,
                                        color: const Color(0xFF7A7A7A),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '₹${product.totalPrice.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 11.sp,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF4A4A4A),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          });
                        }).toList(),
                      ),
                    ],

                    if (packages.isNotEmpty) ...[
                      SizedBox(height: 8.h),
                      _expandableSection(
                        title: 'Packages',
                        amount: '₹${(packageTotal).toStringAsFixed(2)}',
                        expanded: _packagesExpanded,
                        toggle: _togglePackages,
                        animationController: _packagesArrowController,
                        children: packages.expand((p) {
                          final taxLines = p.taxes
                              .map(
                                (t) => _chargeLine(
                                  '  ${t.taxName} (${t.taxPercentage.toStringAsFixed(1)}%)',
                                  '₹${t.taxAmount.toStringAsFixed(2)}',
                                ),
                              )
                              .toList();
                          final double packageBaseTotal =
                              (p.basePrice ?? 0) * (p.totalNoOfPerson ?? 1);

                          return [
                            _chargeLine(
                              '${p.packageName} (${p.totalNoOfPerson})',
                              '₹${packageBaseTotal.toStringAsFixed(2)}',
                            ),
                            ...taxLines,
                          ];
                        }).toList(),
                      ),
                    ],
                    if (services.isNotEmpty) ...[
                      SizedBox(height: 8.h),
                      _expandableSection(
                        title: 'Services',
                        amount: '₹${(serviceTotal).toStringAsFixed(2)}',
                        expanded: _servicesExpanded,
                        toggle: _toggleServices,
                        animationController: _servicesArrowController,
                        children: services.expand((s) {
                          final taxLines = s.serviceTaxDetails
                              .map(
                                (t) => _chargeLine(
                                  '  ${t.taxName} (${t.taxPercentage.toStringAsFixed(1)}%)',
                                  '₹${t.taxAmount.toStringAsFixed(2)}',
                                ),
                              )
                              .toList();

                          final double serviceBaseTotal =
                              s.basePrice * s.quantity;

                          return [
                            _chargeLine(
                              '${s.serviceName} (x${s.quantity})',
                              '₹${serviceBaseTotal.toStringAsFixed(2)}',
                            ),
                            ...taxLines,
                          ];
                        }).toList(),
                      ),
                    ],
                    SizedBox(height: 2.h),
                    if (orderItems.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      _expandableSection(
                        title: 'Order Charges',
                        amount: '₹${(orderTotal).toStringAsFixed(2)}',
                        expanded: _orderChargesExpanded,
                        toggle: _toggleOrderCharges,
                        animationController: _orderChargesArrowController,
                        children: orderItems.expand((order) {
                          final orderNo = order['orderNo'] as String;
                          final foodItems =
                              order['foodItems'] as List<Map<String, dynamic>>;

                          return foodItems.map((food) {
                            return Padding(
                              padding: EdgeInsets.only(
                                left: 8.w,
                                bottom: 1.h,
                                top: 1.h,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${food['name']} (x${food['quantity']})',
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 11.sp,
                                        color: const Color(0xFF7A7A7A),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '₹${(food['total'] as double).toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 11.sp,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF4A4A4A),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          });
                        }).toList(),
                      ),
                    ],
                    SizedBox(height: 6.h),
                    if (discount != null && discount! > 0) ...[
                      _twoColumnRow(
                        left: 'Discount',
                        right: '- ₹${discount!.toStringAsFixed(2)}',
                        leftStyle: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.redAccent,
                        ),
                        rightStyle: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.redAccent,
                        ),
                      ),
                    ],
                    SizedBox(height: 8.h),
                    buildHypenLabeledField(
                      "Additional Discount",
                      "--Enter Discount Amount--",
                      hintImagePath: 'assets/images/first_name.png',
                      controller: _checkoutDiscountController,
                      labelColor: const Color(0xff3A3C43),
                      keyboardType: TextInputType.number,
                      hintColor: const Color(0xff6F7176),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d{0,2}'),
                        ),
                      ],
                      labelFontWeight: FontWeight.w600,
                    ),
                    SizedBox(height: 3.h),
                    DashedDivider(color: Color(0xffEAECF0)),
                    SizedBox(height: 5.h),
                    _twoColumnRow(
                      left: 'Bill Total',
                      right: '₹${totalbill.toStringAsFixed(2)}',
                      leftStyle: TextStyle(
                        fontSize: isTablet ? 8.sp : 14.sp,
                        fontWeight: FontWeight.w800,
                        color: mutedText,
                      ),
                      rightStyle: TextStyle(
                        fontSize: isTablet ? 8.sp : 14.sp,
                        fontWeight: FontWeight.w800,
                        color: mutedText,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    _twoColumnRow(
                      left: 'Paid Already',
                      right: '₹${paidAlready.toStringAsFixed(2)}',
                      leftStyle: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF4CAF50),
                      ),
                      rightStyle: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF4CAF50),
                      ),
                    ),
                    // _twoColumnRow(
                    //   left: 'Amount Due',
                    //   right: '₹${amountDue.toStringAsFixed(2)}',
                    //   leftStyle: TextStyle(
                    //     fontSize: 14.sp,
                    //     fontWeight: FontWeight.w800,
                    //     color: mutedText,
                    //   ),
                    //   rightStyle: TextStyle(
                    //     fontSize: 14.sp,
                    //     fontWeight: FontWeight.w800,
                    //     color: mutedText,
                    //   ),
                    // ),
                    SizedBox(height: 14.h),
                    Text(
                      'Amount',
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 14.sp,
                        color: const Color(0xff4B5563),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    TextField(
                      controller: _amountController,
                      readOnly: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: inputFill,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 12.h,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6.r),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        color: mutedText,
                      ),
                    ),

                    SizedBox(height: 12.h),
                    _buildCollectPaymentCard(isTablet),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCollectPaymentCard(bool isTablet) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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

            if (!_isVipGuest) ...[
              ElevatedButton.icon(
                onPressed: _isVipGuest
                    ? null
                    : () {
                        final remaining =
                            (_initialAmountDue - _sumPaymentEntries()).clamp(
                              0.0,
                              double.infinity,
                            );
                        if (remaining <= 0) {
                          ToastService.showError(
                            context,
                            'No outstanding balance to collect.',
                          );
                          return;
                        }
                        if (_showPartialReason) {
                          _partialReasonController.clear();
                          _partialPaymentReason = '';
                          _showPartialReason = false;
                        }

                        setState(() {
                          final controller = TextEditingController(
                            text: remaining.toStringAsFixed(2),
                          );
                          final refCtrl = TextEditingController(text: '');
                          final focus = FocusNode();

                          focus.addListener(() {
                            if (!focus.hasFocus) {
                              _ensureValidAmountForController(controller);
                              _updateAmountControllerWithRemaining();
                            }
                          });

                          paymentEntries.add({
                            "amountController": controller,
                            "refController": refCtrl,
                            "focusNode": focus,
                            "paymentMethod": null,
                            "isLocked": false,
                          });
                          controller.addListener(_onPaymentEntriesChanged);
                          _updateAmountControllerWithRemaining();
                        });
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF9F9F9),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  minimumSize: Size(0.w, 26.h),
                  elevation: 0,
                ),
                icon: Padding(
                  padding: EdgeInsets.zero,
                  child: Icon(
                    Icons.add,
                    color: const Color(0xff2A2A2A),
                    size: isTablet ? 13.sp : 18.sp,
                  ),
                ),
                label: Text(
                  "Add Payment",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 11.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff2A2A2A),
                  ),
                ),
              ),
            ],
          ],
        ),

        SizedBox(height: 1.h),
        Column(
          children: List.generate(paymentEntries.length, (index) {
            final payment = paymentEntries[index];
            final bool isLocked = payment["isLocked"] == true;
            return Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: _cardContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                            if (payment["paymentMethod"] != null && !isLocked)
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    payment["paymentMethod"] = null;
                                    payment["otaPaymentType"] = null;
                                    payment["selectedBankAccount"] = null;
                                    payment["selectedAccountId"] = null;
                                    payment["refController"]?.clear();
                                  });

                                  _onPaymentEntriesChanged();
                                },
                                child: Icon(
                                  Icons.clear,
                                  size: isTablet ? 10.sp : 16.sp,
                                  color: Colors.red,
                                ),
                              ),

                            if (payment["paymentMethod"] != null && !isLocked)
                              SizedBox(width: 8.w),

                            if (paymentEntries.length > 1 && !isLocked)
                              GestureDetector(
                                onTap: () {
                                  try {
                                    (payment["amountController"]
                                            as TextEditingController?)
                                        ?.removeListener(
                                          _onPaymentEntriesChanged,
                                        );
                                    (payment["amountController"]
                                            as TextEditingController?)
                                        ?.dispose();
                                    (payment["refController"]
                                            as TextEditingController?)
                                        ?.dispose();
                                    (payment["focusNode"] as FocusNode?)
                                        ?.dispose();
                                  } catch (_) {}

                                  setState(() {
                                    paymentEntries.removeAt(index);
                                  });

                                  _updateAmountControllerWithRemaining();
                                  _onPaymentEntriesChanged();
                                },
                                child: Image.asset(
                                  'assets/images/resclose.png',
                                  width: 18.w,
                                  height: 18.h,
                                  fit: BoxFit.contain,
                                  color: Colors.red,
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
                      hintImagePath: 'assets/images/first_name.png',
                      controller: payment["amountController"],
                      focusNode: payment["focusNode"],
                      labelColor: const Color(0xff3A3C43),
                      keyboardType: TextInputType.number,
                      hintColor: const Color(0xff6F7176),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d{0,2}'),
                        ),
                      ],
                      labelFontWeight: FontWeight.w600,
                      readOnly: isLocked,
                    ),

                    SizedBox(height: 6.h),
                    Consumer<PaymentMethodProvider>(
                      builder: (context, value, child) {
                        return buildDirectWalkInDropdown(
                          label: "Payment Method",
                          value: payment["paymentMethod"],
                          items:
                              value.activePaymentMethods
                                  .map((e) => e.name)
                                  .toList() ??
                              [],
                          // items: const [
                          //   'Cash',
                          //   'POS - Indian Bank',
                          //   'Paytm',
                          //   'PrepaidWithOTA',
                          // ],
                          onChanged: (v) {
                            setState(() {
                              payment["paymentMethod"] = v;

                              if (!_requiresBankAccount(v)) {
                                payment["selectedBankAccount"] = null;
                                payment["selectedAccountId"] = null;
                              }
                            });
                          },
                          iconPath: 'assets/images/email_icons.png',
                          labelFontSize: isTablet ? 8.sp : 12.5.sp,
                          arrowIconSize: isTablet ? 8.sp : 20.sp,
                          labelFontWeight: FontWeight.w600,
                          enabled: !isLocked,
                        );
                      },
                    ),

                    // if (payment["paymentMethod"] == "OTA") ...[
                    //   SizedBox(height: 8.h),
                    //
                    //   buildDirectWalkInDropdown(
                    //     label: "OTA Payment",
                    //     value: payment["otaPaymentType"],
                    //     items: const ['Prepaid with OTA', 'Paid at Hotel'],
                    //     onChanged: (v) =>
                    //         setState(() => payment["otaPaymentType"] = v),
                    //     enabled: payment["isLocked"] != true,
                    //     iconPath: 'assets/images/reservation_payment.png',
                    //     labelFontSize: isTablet ? 8.sp : 12.5.sp,
                    //     arrowIconSize: isTablet ? 8.sp : 20.sp,
                    //     labelFontWeight: FontWeight.w600,
                    //   ),
                    // ],
                    // if (!isLocked &&
                    //     (payment["amountController"] as TextEditingController)
                    //         .text
                    //         .isNotEmpty &&
                    //     (payment["paymentMethod"] == "Card" ||
                    //         payment["paymentMethod"] == "UPI")) ...[
                    //   Padding(
                    //     padding: EdgeInsets.only(top: 5.h),
                    //     child: GestureDetector(
                    //       onTap: () async {
                    //         final amtText =
                    //             (payment["amountController"]
                    //                     as TextEditingController)
                    //                 .text
                    //                 .trim();
                    //         final parsed = double.tryParse(
                    //           amtText.replaceAll(',', ''),
                    //         );
                    //         if (parsed == null || parsed <= 0) {
                    //           ToastService.showError(
                    //             context,
                    //             'Please enter a valid amount',
                    //           );
                    //           return;
                    //         }
                    //         final amountInPaise = (parsed * 100).round();
                    //         // final amountInPaise = 100;
                    //
                    //         final razorpayOrderProvider =
                    //             Provider.of<CreateRazorpayOrderId>(
                    //               context,
                    //               listen: false,
                    //             );
                    //         final created = await razorpayOrderProvider
                    //             .createRazorpayOrderId(amountInPaise);
                    //
                    //         if (!created) {
                    //           final err =
                    //               razorpayOrderProvider.error ??
                    //               'Failed to create order';
                    //           debugPrint("CreateOrder failed: $err");
                    //           ToastService.showError(context, err);
                    //           return;
                    //         }
                    //         final orderId = razorpayOrderProvider.orderId;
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
                    //         padding: EdgeInsets.symmetric(horizontal: 6.w),
                    //         decoration: BoxDecoration(
                    //           color: const Color(0xFFFF7766),
                    //           borderRadius: BorderRadius.circular(8.r),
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
                    //                 fontWeight: FontWeight.w600,
                    //                 fontSize: isTablet ? 8.sp : 11.sp,
                    //               ),
                    //             ),
                    //           ],
                    //         ),
                    //       ),
                    //     ),
                    //   ),
                    // ],
                    SizedBox(height: 12.h),
                    if (_requiresBankAccount(payment["paymentMethod"])) ...[
                      Consumer<AccountsListProvider>(
                        builder: (context, provider, _) {
                          final accounts = provider.accounts;
                          final currentEntry = paymentEntries[index];
                          final selectedBankAccount =
                              currentEntry["selectedBankAccount"];
                          final selectedAccountId =
                              currentEntry["selectedAccountId"];
                          return buildDropdownWithIconSearch<AccountModel>(
                            label: "Bank Account",
                            hint: "Select Bank Account",
                            isSearchable: true,
                            searchHint: "Search by name or account...",
                            value: selectedBankAccount,
                            iconPath: 'assets/images/department.png',
                            items: accounts,
                            isRequired: false,
                            getItemLabel: (acc) {
                              final nick = acc.bankNickName?.trim();
                              return nick == null || nick.isEmpty
                                  ? acc.bankAccountNo
                                  : "${acc.bankAccountNo} ($nick)";
                            },
                            onChanged: (acc) {
                              setState(() {
                                currentEntry["selectedBankAccount"] = acc;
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
                            searchController: _bankSearchController,
                            externalFocusNode: _bankSearchFocusNode,
                          );
                        },
                      ),
                      SizedBox(height: 6.h),
                    ],
                    buildHypenLabeledField(
                      "Reference No",
                      "--Enter Reference No--",
                      hintImagePath: 'assets/images/company.png',
                      controller: payment["refController"],
                      labelColor: const Color(0xff3A3C43),
                      hintColor: const Color(0xff6F7176),
                      labelFontWeight: FontWeight.w600,
                      readOnly: isLocked,
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
        if (_showPartialReason) ...[
          SizedBox(height: 10.h),
          Text(
            'Reason for Partial Payment',
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xff3A3C43),
            ),
          ),
          SizedBox(height: 4.h),
          TextField(
            controller: _partialReasonController,
            maxLines: 2,
            style: TextStyle(
              fontSize: isTablet ? 7.5.sp : 12.sp,
              color: Color(0xff263238),
            ),
            decoration: InputDecoration(
              hintText: 'Enter reason',
              filled: true,
              fillColor: const Color(0xFFF9F9F9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6.r),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) => _partialPaymentReason = v.trim(),
          ),
        ],
      ],
    );
  }

  Widget _cardContainer({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildBottomBar() {
    return Consumer<StayViewRoomCheckoutProvider>(
      builder: (context, checkoutProvider, _) {
        final bool isTablet = ScreenUtil().screenWidth > 600;
        return Container(
          padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 20.w),
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Color(0x12000000),
                offset: Offset(0, -2),
                blurRadius: 8,
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: checkoutProvider.isLoading
                ? null
                : () {
                    _validateAllEntriesOrShowErrorAndRun(() async {
                      if (_isPartialPayment &&
                          _partialReasonController.text.trim().isEmpty) {
                        ToastService.showError(
                          context,
                          'Please enter a reason for partial payment.',
                        );
                        return;
                      }

                      final roomDetail = widget.room;
                      final RoomBookingDetail? bookingDetail =
                          roomDetail.reservation?.roomDetail;

                      if (bookingDetail == null) {
                        return;
                      }

                      final bookRoomMapId = bookingDetail?.bookRoomMapId ?? 0;

                      final List<CheckoutPayment>
                      payments = paymentEntries.map((entry) {
                        final method = entry["paymentMethod"]?.toString() ?? '';
                        final ref =
                            (entry["refController"] as TextEditingController?)
                                ?.text
                                .trim() ??
                            '';
                        final amt = _parseNumber(
                          (entry["amountController"] as TextEditingController?)
                                  ?.text ??
                              '',
                        );

                        String? otaPaymentStatus;
                        if (method == "OTA") {
                          final otaType = entry["otaPaymentType"];
                          if (otaType == "Prepaid with OTA" ||
                              otaType == "Paid at Hotel") {
                            otaPaymentStatus = otaType;
                          } else {
                            otaPaymentStatus = null;
                          }
                        } else {
                          otaPaymentStatus = null;
                        }

                        return CheckoutPayment(
                          paymentMode: method,
                          otaPaymentStatus: otaPaymentStatus,
                          paymentReference: ref,
                          paidAmount: amt,
                          bankAccountId: entry["selectedAccountId"],
                        );
                      }).toList();

                      final request = StayViewRoomCheckoutModel(
                        bookRoomMapId: bookRoomMapId,
                        payments: payments,
                        reason: _isPartialPayment ? _partialPaymentReason : '',
                        discount: _checkoutDiscount > 0 ? _checkoutDiscount : null,
                      );

                      final success = await checkoutProvider
                          .stayViewRoomCheckout(request);

                      if (success) {
                        _partialReasonController.clear();
                        _partialPaymentReason = '';
                        _showPartialReason = false;
                        if (mounted) {
                          ToastService.showSuccess(
                            context,
                            checkoutProvider.successMessage ??
                                "Room Checked Out Successfully.",
                          );
                          final provider = Provider.of<StayViewProvider>(
                            context,
                            listen: false,
                          );
                          await provider.fetchStayView();
                          pushFast(context, StayViewScreen(), ms: 100);
                        }
                      } else {
                        if (mounted) {
                          ToastService.showError(
                            context,
                            checkoutProvider.errorMessage ??
                                "Failed to Check Out Room.",
                          );
                        }
                      }
                    });
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff75985E),
              minimumSize: Size(double.infinity, isTablet ? 30.h : 36.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: checkoutProvider.isLoading
                ? SizedBox(
                    width: 22.w,
                    height: 22.h,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    'Settle Bill & Process Payment',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 14.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(Color headerGreen) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return PreferredSize(
      preferredSize: Size.fromHeight(120.h),
      child: Container(
        decoration: BoxDecoration(color: headerGreen),
        padding: EdgeInsets.only(top: 48.h, left: 12.w, right: 12.w),
        child: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: Image.asset(
                'assets/images/black_back_button.png',
                width: isTablet ? 22.w : 28.w,
                height: isTablet ? 22.h : 28.h,
              ),
            ),
            Expanded(
              child: Text(
                'Final Bill Review',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: isTablet ? 8.sp : 15.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(width: 48.w),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderInfo(Color mutedText, Color subText) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 34.w,
          height: 29.h,
          decoration: BoxDecoration(
            color: Color(0xffEBF7E3),
            borderRadius: BorderRadius.circular(isTablet ? 4.r : 8.r),
          ),
          child: Center(
            child: Image.asset(
              'assets/images/dollar.png',
              width: isTablet ? 10.w : 15.w,
              height: isTablet ? 10.h : 15.w,
              fit: BoxFit.contain,
            ),
          ),
        ),
        SizedBox(width: 6.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Room Move',
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 14.sp,
                  fontWeight: FontWeight.w600,
                  color: mutedText,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                'Review the complete stay and billing details',
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 11.sp,
                  color: subText,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _expandableSection({
    required String title,
    required String amount,
    required bool expanded,
    required VoidCallback toggle,
    required AnimationController animationController,
    required List<Widget> children,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    const subText = Color(0xFF5B5B5B);
    return Column(
      children: [
        GestureDetector(
          onTap: toggle,
          behavior: HitTestBehavior.opaque,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  AnimatedBuilder(
                    animation: animationController,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: animationController.value * 3.1416,
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: isTablet ? 10.sp : 20.sp,
                          color: subText,
                        ),
                      );
                    },
                  ),
                ],
              ),
              Text(
                amount,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: Padding(
            padding: EdgeInsets.only(top: 5.h, left: 8.w),
            child: Column(children: children),
          ),
          crossFadeState: expanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 220),
        ),
      ],
    );
  }

  Widget _labelValueRow(IconData icon, String label, String value) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Row(
        children: [
          Icon(
            icon,
            size: isTablet ? 10.sp : 15.sp,
            color: const Color(0xFF737373),
          ),
          SizedBox(width: 4.w),
          SizedBox(
            width: 110.w,
            child: Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF737373),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: const Color(0xFF212121),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _twoColumnRow({
    required String left,
    required String right,
    TextStyle? leftStyle,
    TextStyle? rightStyle,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(left, style: leftStyle),
        Text(right, style: rightStyle),
      ],
    );
  }

  Widget _chargeLine(String title, String value) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              color: const Color(0xFF7A7A7A),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF4A4A4A),
            ),
          ),
        ],
      ),
    );
  }
}

List<Map<String, dynamic>> _getOrderItemsForRoom(
  RoomBookingDetail? reservation,
  int roomId,
) {
  if (reservation == null) return [];

  if (reservation.roomId != roomId) return [];

  final List<Map<String, dynamic>> orderItems = [];

  for (final order in reservation.orderDetails) {
    final foodItems = order.foodDetails.map((food) {
      final foodTaxes = food.taxes
          .map(
            (tax) => {
              'label': tax.taxName,
              'value': tax.taxAmount,
              'percentage': tax.taxPercentage,
            },
          )
          .toList();

      final double perItemPrice = food.discountedPrice ?? food.price;
      final double total = perItemPrice * food.quantity;

      final double taxTotal = foodTaxes.fold(
        0.0,
        (sum, tax) => sum + (tax['value'] as double),
      );

      return {
        'name': food.foodName,
        'quantity': food.quantity,
        'price': food.price,
        'discountedPrice': food.discountedPrice,
        'total': total,
        'taxes': foodTaxes,
        'taxTotal': taxTotal,
      };
    }).toList();

    orderItems.add({
      'orderNo': order.orderNo,
      'foodItems': foodItems,
      'totalPrice': order.totalPrice,
    });
  }

  return orderItems;
}
