import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../../core/services/toaster_message/toast_service.dart';
import '../../../models/account/account_list_model.dart';
import '../../../models/booking/new_getall_booking_response_model.dart';
import '../../../models/razorpay/razorpay_response_model.dart';
import '../../../providers/account/account_list_provider.dart';
import '../../../providers/account_payment_tracker/account_payment_tracker_provider.dart';
import '../../../providers/payment_method/payment_method_provider.dart';
import '../../../providers/razorpay/create_razorpay_qr.dart';
import '../../../providers/razorpay/razorpay_qr_details.dart';
import '../../../providers/razorpay/razorpay_response.dart';
import '../../razorpay/qr_payment_dialog.dart';

class NewAddPaymentScreen extends StatefulWidget {
  final NewBookingRoomMapItem? booking;
  final List<Map<String, dynamic>>? initialPaymentEntries;
  final String? initialPartialReason;

  const NewAddPaymentScreen({
    super.key,
    required this.booking,
    this.initialPaymentEntries,
    this.initialPartialReason,
  });

  @override
  State<NewAddPaymentScreen> createState() => _NewAddPaymentScreenState();
}

class PaymentEntry {
  double amount;
  String? method;
  String reference;
  String? otaPaymentType;
  int? selectedAccountId;

  PaymentEntry({
    this.amount = 0.0,
    this.method,
    this.reference = "",
    this.otaPaymentType,
    this.selectedAccountId,
  });
}

class _NewAddPaymentScreenState extends State<NewAddPaymentScreen> {
  List<PaymentEntry> payments = [PaymentEntry()];
  List<Map<String, dynamic>> paymentEntries = [];
  bool isKeyCardAssigned = true;
  late bool isActive;
  late Razorpay _razorpay;
  int? _currentPayIndex;
  bool _razorpayOpen = false;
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
  double totalPendingAmount = 0;
  final eps = 0.01;
  late double _paidAtCheckin;
  final TextEditingController _partialReasonController =
      TextEditingController();
  bool _showPartialReason = false;
  int? _selectedAccountId;
  final TextEditingController _discountController = TextEditingController();
  double _discountValue = 0.0;

  double calculatePendingAmount() {
    double paid = payments.fold(0, (sum, item) => sum + item.amount);
    return totalPendingAmount - paid;
  }

  bool _requiresBankAccount(String? method) {
    final m = method?.replaceAll(" ", "").toLowerCase();
    return m == "pos-indianbank" ||
        m == "paytm" ||
        m == "pos" ||
        m == "upi";
  }

  double _currentBalanceDue() {
    final b = widget.booking;
    if (b == null) return 0.0;
    final grand = b.grandTotal;
    final prevPaid = b.totalPaid;
    return (grand - prevPaid).clamp(0.0, double.infinity);
  }

  String _formatNumber(double value) {
    try {
      final f = NumberFormat('#,##,##0.00', 'en_IN');
      return f.format(value);
    } catch (_) {
      return value.toStringAsFixed(2);
    }
  }

  String _stripFormatting(String s) {
    return s.replaceAll(',', '').trim();
  }

  double get _bookingPending {
    return (_currentBalanceDue() - _discountValue)
        .clamp(0.0, double.infinity);
  }

  @override
  void initState() {
    super.initState();
    isActive = true;

    _paidAtCheckin = widget.booking?.totalPaid ?? 0.0;
    totalPendingAmount = _currentBalanceDue();

    if (widget.initialPaymentEntries != null &&
        widget.initialPaymentEntries!.isNotEmpty) {
      paymentEntries = [];
      payments = [];

      for (final e in widget.initialPaymentEntries!) {
        final amountText =
            (e["amountController"] as TextEditingController).text;
        final refText = (e["refController"] as TextEditingController).text;

        final amountCtrl = TextEditingController(text: amountText);
        final refCtrl = TextEditingController(text: refText);
        final focusNode = FocusNode();

        focusNode.addListener(() {
          if (focusNode.hasFocus) {
            amountCtrl.text = _stripFormatting(amountCtrl.text);
            amountCtrl.selection = TextSelection.fromPosition(
              TextPosition(offset: amountCtrl.text.length),
            );
          } else {
            final parsed =
                double.tryParse(_stripFormatting(amountCtrl.text)) ?? 0.0;
            amountCtrl.text = _formatNumber(parsed);
          }
        });

        paymentEntries.add({
          "amountController": amountCtrl,
          "paymentMethod": e["paymentMethod"],
          "refController": refCtrl,
          "focusNode": focusNode,
          "isLocked": e["isLocked"] ?? false,
          "selectedAccountId": null,
        });

        payments.add(
          PaymentEntry(
            amount: double.tryParse(_stripFormatting(amountText)) ?? 0.0,
            method: e["paymentMethod"],
            reference: refText,
          ),
        );
      }
    } else {
      payments = [PaymentEntry()];

      final amountCtrl = TextEditingController(
        text: _formatNumber(totalPendingAmount),
      );
      final refCtrl = TextEditingController();
      final focusNode = FocusNode();

      focusNode.addListener(() {
        if (focusNode.hasFocus) {
          amountCtrl.text = _stripFormatting(amountCtrl.text);
          amountCtrl.selection = TextSelection.fromPosition(
            TextPosition(offset: amountCtrl.text.length),
          );
        } else {
          final parsed =
              double.tryParse(_stripFormatting(amountCtrl.text)) ?? 0.0;
          amountCtrl.text = _formatNumber(parsed);
        }
      });

      paymentEntries = [
        {
          "amountController": amountCtrl,
          "paymentMethod": null,
          "refController": refCtrl,
          "focusNode": focusNode,
          "isLocked": false,
        },
      ];
    }

    if (widget.initialPartialReason != null &&
        widget.initialPartialReason!.trim().isNotEmpty) {
      _partialReasonController.text = widget.initialPartialReason!;
      _showPartialReason = true;
    }
    Future.microtask(() {
      context.read<PaymentMethodProvider>().fetchPaymentMethods(
        statusType: "active",
      );
    });

    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleRazorpaySuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleRazorpayError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

    _loadPendingQrIdsFromSecureStorage();
  }

  @override
  void dispose() {
    for (final entry in paymentEntries) {
      try {
        entry["amountController"]?.dispose();
        entry["refController"]?.dispose();
        entry["focusNode"]?.dispose();
      } catch (_) {}
    }
    _stopQrPolling();
    try {
      _razorpay.clear();
    } catch (_) {}
    _partialReasonController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  double _computeGrandTotalWithOrders(NewBookingRoomMapItem b) {
    int nights;
    try {
      nights = b.checkOutDate.difference(b.checkInDate).inDays;
    } catch (_) {
      nights = 1;
    }
    if (nights <= 0) nights = 1;

    final roomNet = (b.basePrice.clamp(0.0, double.infinity)) * nights;

    final addonsNet = b.addOnDetails.fold<double>(
      0.0,
      (sum, a) => sum + a.basedPrice,
    );

    final packagesNet = b.packageDetails.fold<double>(0.0, (sum, p) {
      final taxSum = p.taxes.fold<double>(
        0.0,
        (s, t) => s + (t.taxAmount.isFinite ? t.taxAmount : 0.0),
      );
      final net = (p.totalPrice - taxSum).clamp(0.0, double.infinity);
      return sum + net;
    });

    final servicesNet = b.serviceDetails.fold<double>(0.0, (sum, s) {
      final qty = s.quantity <= 0 ? 1 : s.quantity;
      final net = s.basePrice * qty;
      return sum + net;
    });

    double ordersNet = 0.0;
    for (final o in b.orderDetails) {
      for (final f in o.foodDetails) {
        final qty = f.quantity <= 0 ? 1 : f.quantity;
        final base =
            (f.discountedPrice > 0 ? f.discountedPrice : f.price) * qty;
        ordersNet += base;
      }
    }

    final extrasNet = addonsNet + packagesNet + servicesNet;

    double taxes = 0.0;
    for (final t in b.taxes) {
      taxes += t.taxAmount.isFinite ? t.taxAmount : 0.0;
    }
    for (final a in b.addOnDetails) {
      for (final t in a.taxes) {
        taxes += t.taxAmount.isFinite ? t.taxAmount : 0.0;
      }
    }
    for (final p in b.packageDetails) {
      for (final t in p.taxes) {
        taxes += t.taxAmount.isFinite ? t.taxAmount : 0.0;
      }
    }
    for (final s in b.serviceDetails) {
      for (final t in s.serviceTaxDetails) {
        taxes += t.taxAmount.isFinite ? t.taxAmount : 0.0;
      }
    }
    for (final o in b.orderDetails) {
      for (final f in o.foodDetails) {
        for (final t in f.taxes) {
          taxes += t.taxAmount.isFinite ? t.taxAmount : 0.0;
        }
      }
    }

    final subTotal = roomNet + extrasNet + ordersNet;
    final grand = (subTotal + taxes).clamp(0.0, double.infinity);
    return grand;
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
      entry["paymentMethod"] = 'UPI';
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
                entry["paymentMethod"] = 'UPI';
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

  void _showPaymentChoiceSheet({
    required int amountInPaise,
    required int payEntryIndex,
    required String? orderId,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
      ),
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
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
                        style: TextStyle(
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
                      width: isTablet ? 15.w : 22.w,
                      height: isTablet ? 15.h : 22.h,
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
                        width: isTablet ? 20.w : 25.w,
                        height: isTablet ? 20.h : 25.h,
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
                                fontSize: isTablet ? 7.sp : 11.5.sp,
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
                        width: isTablet ? 20.w : 25.w,
                        height: isTablet ? 20.h : 25.h,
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
                                fontSize: isTablet ? 7.sp : 11.5.sp,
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

  Future<void> _createAndShowQr({
    required int amountInPaise,
    required int payEntryIndex,
  }) async {
    final provider = Provider.of<CreateRazorpayQrCodeProvider>(
      context,
      listen: false,
    );
    final name =
        'Intellistay - ${widget.booking?.customerDetailDto.name ?? 'Guest'}';
    final ok = await provider.createQrCode(
      name: name,
      amountInPaise: amountInPaise,
    );
    if (!ok) {
      debugPrint('[Reservation] createQrCode failed error=${provider.error}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Failed to create QR')),
      );
      return;
    }

    final imageUrl = provider.imageUrl;
    final qrId = provider.qrId;

    debugPrint('[Reservation] createQrCode OK qrId=$qrId imageUrl=$imageUrl');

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

  void _openRazorpayCheckout({
    required String orderId,
    required int amountInPaise,
    required int payEntryIndex,
  }) {
    if (_razorpayOpen) return;
    _razorpayOpen = true;
    _currentPayIndex = payEntryIndex;
    FocusScope.of(context).unfocus();

    final contact = widget.booking?.customerDetailDto.mobile?.toString() ?? '';
    final namePrefill =
        (widget.booking?.customerDetailDto.name?.trim().isNotEmpty == true)
        ? widget.booking!.customerDetailDto.name!.trim()
        : 'Intellistay';
    final email = widget.booking?.customerDetailDto.email ?? '';
    final options = <String, dynamic>{
      'key': 'rzp_live_oh5EvAYNRPzxLQ',
      // 'rzp_live_RvQFoaXebRu32O'-hotel hariet, //rzp_live_oh5EvAYNRPzxLQ- Intellistay       --        Hotel Harriet - rzp_live_RvQFoaXebRu32O
      'order_id': orderId,
      'amount': amountInPaise,
      'currency': 'INR',
      'name': 'Intellistay', //'Intellistay',
      'description': 'Booking Payment',
      'prefill': {'contact': contact, 'email': email, 'name': namePrefill},
      'notes': {'booking_type': 'Reservation'},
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

  void _enforceTotals() {
    final pendingBooking = _bookingPending;

    double sum = 0.0;

    for (int i = 0; i < paymentEntries.length; i++) {
      final map = paymentEntries[i];
      final ctrl = map["amountController"] as TextEditingController?;
      if (ctrl == null) continue;
      double val = double.tryParse(_stripFormatting(ctrl.text)) ?? 0.0;

      final remaining = (pendingBooking - sum).clamp(0.0, double.infinity);
      if (val > remaining) {
        val = remaining;
        final formatted = _formatNumber(val);
        try {
          ctrl.text = formatted;
        } catch (_) {}
      }
      if (i < payments.length) {
        payments[i].amount = val;
      }
      sum += val;
    }
    final totalPending = _bookingPending;
    final enteredSum = paymentEntries.fold<double>(0.0, (s, map) {
      final val =
          double.tryParse(
            _stripFormatting(
              (map["amountController"] as TextEditingController?)?.text ?? '0',
            ),
          ) ??
          0.0;
      return s + val;
    });

    if (enteredSum + eps >= totalPending) {
      _showPartialReason = false;
      _partialReasonController.clear();
    }

    setState(() {});
  }

  bool get _hasUnsavedPaymentData {
    for (final e in paymentEntries) {
      final amountController = e["amountController"] as TextEditingController?;
      final refController = e["refController"] as TextEditingController?;
      final method = e["paymentMethod"];
      final isLocked = e["isLocked"] == true;

      final amountText = amountController?.text ?? '';
      final amt = double.tryParse(_stripFormatting(amountText)) ?? 0.0;
      final ref = refController?.text.trim() ?? '';

      final hasMethod = method != null && method.toString().trim().isNotEmpty;

      if (amt > 0 || hasMethod || ref.isNotEmpty || isLocked) {
        return true;
      }
    }
    return false;
  }

  Future<bool> _confirmDiscardChanges() async {
    if (!_hasUnsavedPaymentData) {
      return true;
    }

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final isTablet = ScreenUtil().screenWidth > 600;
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
            'You have entered payment details that are not saved. If you go back now, they will be lost.',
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

    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final sizingInfo = getDeviceType(MediaQuery.of(context).size);
    final isTablet = sizingInfo == DeviceScreenType.tablet;
    // final totalPendingFromBooking = _currentBalanceDue();
    // final totalPendingFromBooking = (_currentBalanceDue() - _discountValue).clamp(0.0, double.infinity);
    final totalPendingFromBooking = _bookingPending;
    final enteredSum = paymentEntries.fold<double>(0.0, (s, map) {
      final val =
          double.tryParse(
            _stripFormatting(
              (map["amountController"] as TextEditingController?)?.text ?? '0',
            ),
          ) ??
          0.0;
      return s + val;
    });
    final overallPending = (totalPendingFromBooking - enteredSum).clamp(
      0.0,
      double.infinity,
    );

    return WillPopScope(
      onWillPop: () async {
        return await _confirmDiscardChanges();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F7F7),
        appBar: PreferredSize(
          preferredSize: AppBar().preferredSize,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF75985E), Color(0xFF567A3F)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: AppBar(
              surfaceTintColor: Colors.transparent,
              centerTitle: true,
              elevation: 0,
              backgroundColor: Colors.transparent,
              leading: IconButton(
                icon: Image.asset(
                  'assets/images/white_back_button.png',
                  width: isTablet ? 18.w : 30.w,
                  height: isTablet ? 18.h : 30.h,
                ),
                onPressed: () async {
                  final shouldPop = await _confirmDiscardChanges();
                  if (shouldPop) {
                    Navigator.of(context).pop();
                  }
                },
              ),
              title: Text(
                "Add Payment",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 15.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: Container(
          height: 70.h,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                spreadRadius: 0,
                blurRadius: 2,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Center(
            child: Container(
              height: 35.h,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: ElevatedButton(
                onPressed: () {
                  for (int i = 0; i < paymentEntries.length; i++) {
                    final e = paymentEntries[i];
                    final amountText =
                        (e["amountController"] as TextEditingController?)
                            ?.text ??
                        '';
                    final amountValue =
                        double.tryParse(_stripFormatting(amountText)) ?? 0.0;
                    final method = e["paymentMethod"];
                    final otaPaymentType = e["otaPaymentType"] as String?;
                    final hasMethod =
                        method != null && method.toString().trim().isNotEmpty;
                    final methodStr = (method ?? '').toString();
                    final isOnline = methodStr == 'UPI' || methodStr == 'Card';
                    final isLocked = e["isLocked"] == true;
                    if (amountValue > 0 && _requiresBankAccount(method)) {
                      if (e["selectedAccountId"] == null) {
                        ToastService.showError(
                          context,
                          "Please select bank account for Payment ${i + 1}.",
                        );
                        return;
                      }
                    }

                    if (amountValue > 0 && !hasMethod) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Please select a payment method for Payment ${i + 1}.',
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    if (methodStr == 'OTA' &&
                        amountValue > 0 &&
                        (otaPaymentType == null || otaPaymentType.isEmpty)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Please select OTA Payment Type (Paid with Hotel or Paid at OTA) for Payment ${i + 1}.',
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    if (hasMethod && amountValue <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Please enter amount for Payment ${i + 1}.',
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    // if (isOnline && amountValue > 0 && !isLocked) {
                    //   ScaffoldMessenger.of(context).showSnackBar(
                    //     SnackBar(
                    //       content: Text(
                    //         'Please complete online payment for Payment ${i + 1} using Pay Now, or change method to Cash.',
                    //       ),
                    //       backgroundColor: Colors.red,
                    //     ),
                    //   );
                    //   return;
                    // }
                  }

                  // final totalPendingFromBooking = _currentBalanceDue();
                  final totalPendingFromBooking = _bookingPending;
                  final enteredSum = paymentEntries.fold<double>(0.0, (s, map) {
                    final val =
                        double.tryParse(
                          _stripFormatting(
                            (map["amountController"] as TextEditingController?)
                                    ?.text ??
                                '0',
                          ),
                        ) ??
                        0.0;
                    return s + val;
                  });

                  if (enteredSum - totalPendingFromBooking > eps) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Total payments cannot exceed pending amount of ₹${_formatNumber(totalPendingFromBooking)}',
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  if (_discountValue > _currentBalanceDue()) {
                    ToastService.showError(context, "Discount cannot exceed pending amount");
                    return;
                  }

                  if (enteredSum + eps < totalPendingFromBooking) {
                    setState(() {
                      _showPartialReason = true;
                    });

                    if (_partialReasonController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            "Please provide reason for partial payment",
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                  } else {
                    _showPartialReason = false;
                  }

                  final toSend = paymentEntries.map((e) {
                    final amountText = (e["amountController"] as TextEditingController?)?.text ?? '';
                    final amountValue = double.tryParse(_stripFormatting(amountText)) ?? 0.0;
                    final method = e["paymentMethod"];
                    final refText = (e["refController"] as TextEditingController?)?.text ?? '';
                    final otaType = e["otaPaymentType"] as String?;

                    String? otaPaymentStatus;
                    if (method == "OTA") {
                      if (otaType == "Prepaid with OTA" || otaType == "Paid at Hotel") {
                        otaPaymentStatus = otaType;
                      } else {
                        otaPaymentStatus = null;
                      }
                    } else {
                      otaPaymentStatus = null;
                    }
                    return {
                      "amount": amountText,
                      "amountValue": amountValue,
                      "paymentMethod": method,
                      "otaPaymentStatus": otaPaymentStatus,
                      "reference": refText,
                      "accountId": e["selectedAccountId"],
                      "reason": _showPartialReason
                          ? _partialReasonController.text.trim()
                          : "",
                    };
                  }).toList();

                  debugPrint(
                    '[AddPayment -> popping] toSend = ${jsonEncode(toSend)}',
                  );
                  Navigator.of(context).pop({
                    "payments": toSend,
                    "discount": _discountValue,
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff75985E),
                  minimumSize: Size(double.infinity, 50.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                child: Text(
                  'Add Payment',
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 13.sp,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(8.w),
              child: Container(
                margin: EdgeInsets.all(12.w),
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Add Payment",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              "Record a new payment. Pending amount: ₹${_formatNumber(overallPending)}",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 10.sp,
                                color: const Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () {
                            if (overallPending <= eps) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'No remaining balance to add another payment',
                                  ),
                                  backgroundColor: Colors.orange,
                                ),
                              );
                              return;
                            }
                            setState(() {
                              payments.add(PaymentEntry());
                              final amountCtrl = TextEditingController(
                                text: _formatNumber(overallPending),
                              );
                              final refCtrl = TextEditingController();
                              final focusNode = FocusNode();
                              focusNode.addListener(() {
                                if (focusNode.hasFocus) {
                                  amountCtrl.text = _stripFormatting(
                                    amountCtrl.text,
                                  );
                                  amountCtrl.selection =
                                      TextSelection.fromPosition(
                                        TextPosition(
                                          offset: amountCtrl.text.length,
                                        ),
                                      );
                                } else {
                                  final parsed =
                                      double.tryParse(
                                        _stripFormatting(amountCtrl.text),
                                      ) ??
                                      0.0;
                                  amountCtrl.text = _formatNumber(parsed);
                                }
                              });
                              paymentEntries.add({
                                "amountController": amountCtrl,
                                "paymentMethod": null,
                                "refController": refCtrl,
                                "focusNode": focusNode,
                                "isLocked": false,
                              });
                            });
                            _showPartialReason = false;
                            _partialReasonController.clear();
                          },
                          child: Container(
                            width: isTablet ? 20.w : 22.w,
                            height: isTablet ? 20.h : 22.h,
                            decoration: const BoxDecoration(
                              color: Color(0xFF4CAF50),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.add,
                              color: Colors.white,
                              size: isTablet ? 10.sp : 20.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Column(
                      children: List.generate(payments.length, (index) {
                        return _paymentCard(index);
                      }),
                    ),
                    if (_showPartialReason)
                      Padding(
                        padding: EdgeInsets.only(top: 16.h),
                        child: TextField(
                          controller: _partialReasonController,
                          maxLines: 2,
                          style: TextStyle(
                            fontSize: isTablet ? 7.5.sp : 12.sp,
                            color: Color(0xff263238),
                          ),
                          decoration: _commonDecoration(
                            "Reason for Partial Payment",
                            hint: "Enter reason",
                          ),
                        ),
                      ),
                    SizedBox(height: 12.h),
                    TextField(
                      controller: _discountController,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                      ],
                      onChanged: (v) {
                        double parsed = double.tryParse(_stripFormatting(v)) ?? 0.0;

                        if (parsed > _currentBalanceDue()) {
                          parsed = _currentBalanceDue();
                          _discountController.text = _formatNumber(parsed);
                          _discountController.selection = TextSelection.fromPosition(
                            TextPosition(offset: _discountController.text.length),
                          );
                        }

                        _discountValue = parsed;

                        if (paymentEntries.isNotEmpty) {
                          final firstCtrl =
                          paymentEntries[0]["amountController"] as TextEditingController?;
                          if (firstCtrl != null) {
                            firstCtrl.text = _formatNumber(_bookingPending);
                          }
                        }

                        _enforceTotals();
                        setState(() {});
                      },
                      decoration: _commonDecoration("Discount (Optional)", hint: "0.00"),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _commonDecoration(String label, {String? hint}) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return InputDecoration(
      isDense: true,
      labelText: label,
      hintText: hint,

      labelStyle: TextStyle(
        fontSize: isTablet ? 8.sp : 12.sp,
        color: Color(0xff263238),
        fontWeight: FontWeight.w500,
      ),
      hintStyle: TextStyle(
        fontSize: isTablet ? 8.sp : 12.sp,
        color: Colors.grey,
      ),

      contentPadding: EdgeInsets.symmetric(
        horizontal: 10.w,
        vertical: isTablet ? 8.h : 12.h,
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.r),
        borderSide: BorderSide(color: Color(0xFFEBEBEB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.r),
        borderSide: BorderSide(color: Color(0xFFEBEBEB)),
      ),

      filled: true,
      fillColor: Color(0xFFF8F8F8),
    );
  }

  Widget _otaPaymentTypeDropdown(int index, bool isLocked) {
    final entryMap = paymentEntries[index];
    final isTablet = ScreenUtil().screenWidth > 600;

    return DropdownButtonFormField<String>(
      value: entryMap["otaPaymentType"] as String?,
      onChanged: isLocked
          ? null
          : (v) {
              entryMap["otaPaymentType"] = v;
              if (index < payments.length) {
                payments[index].otaPaymentType = v;
              }
              setState(() {});
            },
      style: TextStyle(
        fontSize: isTablet ? 8.sp : 12.sp,
        color: isLocked ? Colors.black45 : Colors.black87,
      ),
      decoration: InputDecoration(
        labelText: "OTA Payment Type",
        isDense: true,
        labelStyle: TextStyle(
          fontSize: isTablet ? 8.sp : 12.sp,
          color: Color(0xff263238),
          fontWeight: FontWeight.w500,
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 8.w,
          vertical: isTablet ? 8.h : 10.h,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Color(0xFFEBEBEB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Color(0xFFEBEBEB)),
        ),
        filled: true,
        fillColor: Color(0xFFF8F8F8),
      ),
      items: const ["Prepaid with OTA", "Paid at Hotel"]
          .map(
            (e) => DropdownMenuItem(
              value: e,
              child: Text(
                e,
                style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _paymentCard(int index) {
    final isRemovable = index != 0;

    if (index >= paymentEntries.length) {
      final amountCtrl = TextEditingController(text: _formatNumber(0.0));
      final refCtrl = TextEditingController();
      final focusNode = FocusNode();
      focusNode.addListener(() {
        if (focusNode.hasFocus) {
          amountCtrl.text = _stripFormatting(amountCtrl.text);
          amountCtrl.selection = TextSelection.fromPosition(
            TextPosition(offset: amountCtrl.text.length),
          );
        } else {
          final parsed =
              double.tryParse(_stripFormatting(amountCtrl.text)) ?? 0.0;
          amountCtrl.text = _formatNumber(parsed);
        }
      });
      paymentEntries.add({
        "amountController": amountCtrl,
        "paymentMethod": null,
        "otaPaymentType": null,
        "refController": refCtrl,
        "focusNode": focusNode,
        "isLocked": false,
        "selectedAccountId": null,
      });
    }

    final entryMap = paymentEntries[index];
    final amountController =
        entryMap["amountController"] as TextEditingController?;
    final refController = entryMap["refController"] as TextEditingController?;
    final focusNode = entryMap["focusNode"] as FocusNode?;
    final isLocked = (entryMap["isLocked"] == true);
    String? paymentMethod = entryMap["paymentMethod"] as String?;

    final pendingBooking = _bookingPending;

    double sumOthers = 0.0;
    for (int i = 0; i < paymentEntries.length; i++) {
      if (i == index) continue;
      final map = paymentEntries[i];
      final ctrl = map["amountController"] as TextEditingController?;
      final val = double.tryParse(_stripFormatting(ctrl?.text ?? '0')) ?? 0.0;
      sumOthers += val;
    }

    final maxAllowedForThis = (pendingBooking - sumOthers).clamp(
      0.0,
      double.infinity,
    );
    final currentAmount =
        double.tryParse(_stripFormatting(amountController?.text ?? '0')) ?? 0.0;
    final balanceAfterThis = (maxAllowedForThis - currentAmount).clamp(
      0.0,
      double.infinity,
    );
    final isTablet = ScreenUtil().screenWidth > 600;
    final String? otaType = entryMap["otaPaymentType"] as String?;

    bool shouldShowAccountDropdown =
    _requiresBankAccount(paymentMethod);
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),

      padding: EdgeInsets.all(isLocked ? 8.w : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Payment-${(index + 1).toString().padLeft(2, '0')}",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 11.sp,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1FA155),
                ),
              ),
              if (isRemovable && !isLocked)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      try {
                        paymentEntries[index]["amountController"]?.dispose();
                        paymentEntries[index]["refController"]?.dispose();
                        paymentEntries[index]["focusNode"]?.dispose();
                      } catch (_) {}
                      paymentEntries.removeAt(index);
                      payments.removeAt(index);
                    });
                  },
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: Color(0xFFF0F0F0),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      size: isTablet ? 12.sp : 16.sp,
                      color: Color(0xFF7E7E7E),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: amountController,
                  focusNode: focusNode,
                  readOnly: isLocked,
                  enabled: true,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}'),
                    ),
                  ],
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    color: isLocked ? Colors.black45 : Colors.black,
                  ),
                  onChanged: (v) {
                    if (isLocked) return;
                    final raw = _stripFormatting(v);
                    double parsed = double.tryParse(raw) ?? 0.0;
                    if (parsed > maxAllowedForThis) {
                      parsed = maxAllowedForThis;
                      final formatted = _formatNumber(parsed);
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        try {
                          amountController?.text = formatted;
                          amountController?.selection =
                              TextSelection.fromPosition(
                                TextPosition(offset: formatted.length),
                              );
                          setState(() {});
                        } catch (_) {}
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Amount adjusted to remaining balance: ₹${_formatNumber(parsed)}',
                          ),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    }
                    payments[index].amount = parsed;
                    _enforceTotals();
                    setState(() {});
                  },
                  decoration: _commonDecoration("Amount", hint: "0.00"),
                ),
              ),
              SizedBox(width: 12.w),
              Consumer<PaymentMethodProvider>(
                builder: (context, value, child) {
                  return Expanded(
                    child: DropdownButtonFormField<String>(
                      value: paymentMethod,
                      onChanged: isLocked
                          ? null
                          : (v) {
                              setState(() {
                                entryMap["paymentMethod"] = v;
                                payments[index].method = v;

                                if (v != "OTA") {
                                  entryMap["otaPaymentType"] = null;
                                  payments[index].otaPaymentType = null;
                                }

                                if (!_requiresBankAccount(v)) {
                                  entryMap["selectedAccountId"] = null;
                                  payments[index].selectedAccountId = null;
                                }
                              });
                            },
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: isLocked ? Colors.black45 : Colors.black87,
                      ),
                      decoration: InputDecoration(
                        labelText: "Payment Method",
                        isDense: true,
                        labelStyle: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: Color(0xff263238),
                          fontWeight: FontWeight.w500,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: isTablet ? 8.h : 10.h,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: Color(0xFFEBEBEB)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: Color(0xFFEBEBEB)),
                        ),
                        filled: true,
                        fillColor: Color(0xFFF8F8F8),
                      ),
                      items:
                          value.activePaymentMethods
                              .map(
                                (e) => DropdownMenuItem<String>(
                                  value: e.name,
                                  child: Text(
                                    e.name,
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                    ),
                                  ),
                                ),
                              )
                              .toList() ??
                          [],
                      // items:
                      //     ["Cash", "POS - Indian Bank", "Paytm", "PrepaidWithOTA"]
                      //         .map(
                      //           (e) => DropdownMenuItem(
                      //             value: e,
                      //             child: Text(
                      //               e,
                      //               style: TextStyle(
                      //                 fontSize: isTablet ? 8.sp : 12.sp,
                      //               ),
                      //             ),
                      //           ),
                      //         )
                      //         .toList(),
                    ),
                  );
                },
              ),
            ],
          ),
          SizedBox(height: 10.h),

          // if (paymentMethod == "POS - Indian Bank") ...[
          //   SizedBox(height: 12.h),
          //   _otaPaymentTypeDropdown(index, isLocked),
          // ],
          if (shouldShowAccountDropdown)
            Padding(
              padding: EdgeInsets.only(top: 10.h),
              child: Consumer<AccountsListProvider>(
                builder: (context, accountProvider, child) {
                  String getAccountLabel(AccountModel acc) {
                    final nick = acc.bankNickName?.trim();
                    return nick == null || nick.isEmpty
                        ? acc.bankAccountNo
                        : "${acc.bankAccountNo} ($nick)";
                  }
                  final activeAccounts = accountProvider.accounts
                      .where((a) => a.status == true)
                      .toList();

                  final currentAccountId = entryMap["selectedAccountId"];

                  return FilterDropdownsAddPayment(
                    hint: "By Account",
                    // selectedValue: currentAccountId == null
                    //     ? null
                    //     : activeAccounts
                    //           .firstWhere(
                    //             (a) => a.accountId == currentAccountId,
                    //             orElse: () => activeAccounts.first,
                    //           )
                    //           .bankName,
                    selectedValue: currentAccountId == null
                        ? null
                        : getAccountLabel(
                      activeAccounts.firstWhere(
                            (a) => a.accountId == currentAccountId,
                        orElse: () => activeAccounts.first,
                      ),
                    ),
                    width: double.infinity,
                    options: [
                      "All Accounts",
                      ...activeAccounts.map((a) => getAccountLabel(a)),
                    ],
                    // options: [
                    //   "All Accounts",
                    //   ...activeAccounts.map((a) => a.bankName),
                    // ],
                    onChanged: (value) {
                      setState(() {
                        if (value == "All Accounts") {
                          entryMap["selectedAccountId"] = null;
                          payments[index].selectedAccountId = null;
                        } else {
                          // final selected = activeAccounts.firstWhere(
                          //   (a) => a.bankName == value,
                          // );
                          final selected = activeAccounts.firstWhere(
                                (a) => getAccountLabel(a) == value,
                          );
                          entryMap["selectedAccountId"] = selected.accountId;
                          payments[index].selectedAccountId =
                              selected.accountId;
                        }
                      });

                      final paymentProvider = context
                          .read<AccountPaymentTrackerProvider>();
                      paymentProvider.updateAccountId(
                        entryMap["selectedAccountId"],
                      );
                      paymentProvider.fetchAccountPayments();
                    },
                  );
                },
              ),
            ),
          SizedBox(height: 12.h),
          TextField(
            controller: refController,
            readOnly: isLocked,
            enabled: true,
            onChanged: (v) {
              if (isLocked) return;
              payments[index].reference = v;
            },
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              color: isLocked ? Colors.black45 : Colors.black,
            ),
            decoration: _commonDecoration("Reference ID (Optional)"),
          ),

          // if (!isLocked &&
          //     (double.tryParse(
          //               _stripFormatting(amountController?.text ?? '0'),
          //             ) ??
          //             0.0) >
          //         0 &&
          //     (entryMap["paymentMethod"] as String?) != null &&
          //     ((entryMap["paymentMethod"] as String) == 'UPI' ||
          //         (entryMap["paymentMethod"] as String) == 'Card'))
          //   Padding(
          //     padding: EdgeInsets.only(top: 8.h),
          //     child: GestureDetector(
          //       onTap: () async {
          //         final amtText = (amountController?.text ?? '').trim();
          //         final parsed =
          //             double.tryParse(_stripFormatting(amtText)) ?? 0.0;
          //         if (parsed <= 0) {
          //           ScaffoldMessenger.of(context).showSnackBar(
          //             const SnackBar(
          //               content: Text('Please enter a valid amount'),
          //               backgroundColor: Colors.red,
          //             ),
          //           );
          //           return;
          //         }
          //         final currentSum = paymentEntries.fold<double>(0.0, (s, map) {
          //           final val =
          //               double.tryParse(
          //                 _stripFormatting(
          //                   (map["amountController"] as TextEditingController?)
          //                           ?.text ??
          //                       '0',
          //                 ),
          //               ) ??
          //               0.0;
          //           return s + val;
          //         });
          //         if (currentSum > pendingBooking + 0.0001) {
          //           ScaffoldMessenger.of(context).showSnackBar(
          //             SnackBar(
          //               content: Text(
          //                 'Total payments cannot exceed pending amount of ₹${_formatNumber(pendingBooking)}',
          //               ),
          //               backgroundColor: Colors.red,
          //             ),
          //           );
          //           return;
          //         }
          //         final amountInPaise = (parsed * 100).round();
          //         final razorpayOrderProvider =
          //             Provider.of<CreateRazorpayOrderId>(
          //               context,
          //               listen: false,
          //             );
          //         final created = await razorpayOrderProvider
          //             .createRazorpayOrderId(amountInPaise);
          //         if (!created) {
          //           final err =
          //               razorpayOrderProvider.error ?? 'Failed to create order';
          //           debugPrint("CreateOrder failed: $err");
          //           ScaffoldMessenger.of(context).showSnackBar(
          //             SnackBar(content: Text(err), backgroundColor: Colors.red),
          //           );
          //           return;
          //         }
          //         final orderId = razorpayOrderProvider.orderId;
          //         _showPaymentChoiceSheet(
          //           amountInPaise: amountInPaise,
          //           payEntryIndex: index,
          //           orderId: orderId,
          //         );
          //       },
          //       child: Container(
          //         height: isTablet ? 30.h : 34.h,
          //         width: isTablet ? 80.w : 110.w,
          //         padding: EdgeInsets.symmetric(horizontal: 8.w),
          //         decoration: BoxDecoration(
          //           color: const Color(0xFFFF7766),
          //           borderRadius: BorderRadius.circular(8.r),
          //         ),
          //         child: Row(
          //           mainAxisSize: MainAxisSize.min,
          //           mainAxisAlignment: MainAxisAlignment.center,
          //           children: [
          //             Image.asset(
          //               'assets/images/pointer.png',
          //               width: isTablet ? 8.w : 14.w,
          //             ),
          //             SizedBox(width: 6.w),
          //             Text(
          //               "Pay Now",
          //               style: TextStyle(
          //                 color: Colors.white,
          //                 fontWeight: FontWeight.w600,
          //                 fontSize: isTablet ? 8.sp : 12.sp,
          //               ),
          //             ),
          //           ],
          //         ),
          //       ),
          //     ),
          //   ),
        ],
      ),
    );
  }
}

class FilterDropdownsAddPayment extends StatelessWidget {
  final String hint;
  final String? selectedValue;
  final Function(String?) onChanged;
  final double width;
  final List<String> options;

  const FilterDropdownsAddPayment({
    super.key,
    required this.hint,
    required this.selectedValue,
    required this.onChanged,
    required this.width,
    required this.options,
  });

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return SizedBox(
      width: width,
      child: PopupMenuButton<String>(
        offset: const Offset(0, 35),
        constraints: BoxConstraints(minWidth: width, maxWidth: width),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(1.r)),
        color: Colors.white,
        elevation: 2,
        padding: EdgeInsets.zero,
        itemBuilder: (BuildContext context) {
          return options.map((option) {
            return PopupMenuItem(
              value: option,
              height: 35.h,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Text(option),
            );
          }).toList();
        },
        onSelected: onChanged,
        child: Container(
          height: 40.h,
          padding: EdgeInsets.fromLTRB(8.w, 5.h, 8.w, 5.h),
          decoration: BoxDecoration(
            color: Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(5.r),
            border: Border.all(color: const Color(0xFFF4F4F6), width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  selectedValue ?? hint,
                  style: TextStyle(
                    color: Color(0xFF45474C),
                    fontSize: isTablet ? 8.sp : 12.sp,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Color(0xFF45474C),
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
