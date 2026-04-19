import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/helpers.dart';
import '../../models/booking/get_all_booking_model.dart';
import '../../models/razorpay/razorpay_response_model.dart';
import '../../models/reservation/checkout_model.dart';
import '../../providers/booking/new_getall_booking_provider.dart';
import '../../providers/razorpay/create_razorpay_orderid.dart';
import '../../providers/razorpay/create_razorpay_qr.dart';
import '../../providers/razorpay/razorpay_qr_details.dart';
import '../../providers/razorpay/razorpay_response.dart';
import '../../providers/reservation/checkout_provider.dart';
import '../../widgets/directwalk_in/directwalk_in_cards.dart';
import '../../widgets/new_label_fields.dart';
import '../../widgets/reservation_detail/guest_card.dart';
import '../razorpay/qr_payment_dialog.dart';
import 'latest_reservation/new_checkout_list_screen.dart';

class ReservationDetailsScreen extends StatefulWidget {
  final Booking? booking;

  const ReservationDetailsScreen({super.key, required this.booking});

  @override
  State<ReservationDetailsScreen> createState() =>
      _ReservationDetailsScreenState();
}

class _ReservationDetailsScreenState extends State<ReservationDetailsScreen> {
  List<Map<String, dynamic>> paymentEntries = [];
  bool isKeyCardAssigned = true;
  late bool isActive;
  late Razorpay _razorpay;
  int? _currentPayIndex;
  bool _razorpayOpen = false;

  // QR polling & persistence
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

  String _formatDateTime(DateTime? dt) {
    if (dt == null) return '-';
    return DateFormat('MMM d, yyyy (h:mm a)').format(dt);
  }

  double _currentBalanceDue() {
    final prevPaid = widget.booking?.totalPaidAmount ?? 0.0;
    final grand = widget.booking?.grandTotal ?? 0.0;
    return (grand - prevPaid).clamp(0.0, double.infinity);
  }

  double _sumEnteredPayments() {
    double sum = 0.0;
    for (final entry in paymentEntries) {
      final txt =
          (entry['amountController'] as TextEditingController?)?.text ?? '';
      final sanitized = txt.replaceAll(',', '').trim();
      final parsed = double.tryParse(sanitized) ?? 0.0;
      sum += parsed;
    }
    return sum;
  }

  final eps = 0.01;

  @override
  void initState() {
    super.initState();
    isActive = true;
    _paidAtCheckin = widget.booking?.totalPaidAmount ?? 0.0;

    final firstCtrl = TextEditingController();
    final firstRefCtrl = TextEditingController();
    final firstFocus = FocusNode();

    final balance = _currentBalanceDue();
    if (balance > eps) {
      firstCtrl.text = _formatNumber(balance);
    } else {
      firstCtrl.text = _formatNumber(0.0);
    }

    firstFocus.addListener(() {
      if (firstFocus.hasFocus) {
        firstCtrl.text = _stripFormatting(firstCtrl.text);
        firstCtrl.selection = TextSelection.fromPosition(
          TextPosition(offset: firstCtrl.text.length),
        );
      } else {
        final parsed = double.tryParse(_stripFormatting(firstCtrl.text)) ?? 0.0;
        firstCtrl.text = _formatNumber(parsed);
      }
    });

    paymentEntries = [
      {
        "amountController": firstCtrl,
        "paymentMethod": null,
        "refController": firstRefCtrl,
        "focusNode": firstFocus,
      },
    ];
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
    super.dispose();
  }

  // ---------- Razorpay handlers ----------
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
      if ((entry["paymentMethod"] == null ||
          (entry["paymentMethod"] as String).isEmpty)) {
        entry["paymentMethod"] = 'UPI';
        entry["isLocked"] = true;
      }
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

    final contact = widget.booking?.primaryGuest?.mobile ?? '';
    final namePrefill =
        widget.booking?.primaryGuest?.name.trim().isNotEmpty == true
        ? widget.booking!.primaryGuest!.name.trim()
        : 'Intellistay';
    final email = widget.booking?.primaryGuest?.email ?? '';
    final options = <String, dynamic>{
      'key': 'rzp_live_oh5EvAYNRPzxLQ',

      ///rzp_live_RvQFoaXebRu32O-hotel hariet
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

  // ---------- Payment choice sheet (QR vs Razorpay) ----------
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
                        style: TextStyle(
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

  // ---------- Create QR, persist, show dialog ----------
  Future<void> _createAndShowQr({
    required int amountInPaise,
    required int payEntryIndex,
  }) async {
    final provider = Provider.of<CreateRazorpayQrCodeProvider>(
      context,
      listen: false,
    );
    final name =
        'Intellistay - ${widget.booking?.primaryGuest?.name ?? 'Guest'}';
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

  // ---------- QR polling & persistence helpers (copied verbatim) ----------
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

        // Then stop polling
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

  String _stripFormatting(String s) {
    return s.replaceAll(',', '').trim();
  }

  String _formatDateOnly(DateTime? dt) {
    if (dt == null) return '-';
    return DateFormat('MMM d, yyyy').format(dt);
  }

  String _formatCurrency(double amount) {
    return NumberFormat.currency(locale: 'en_IN', symbol: '₹').format(amount);
  }

  String get _guestName {
    return widget.booking?.primaryGuest?.name ?? 'Guest';
  }

  String get _guestAvatarLetter {
    return _guestName.isNotEmpty
        ? _guestName.substring(0, 1).toUpperCase()
        : 'G';
  }

  String get _guestSummary {
    if (widget.booking == null) return 'No details';
    return '${widget.booking!.adultCount} Adults, ${widget.booking!.childCount} Children';
  }

  String get _nights {
    if (widget.booking?.roomDetails.isEmpty ?? true) return '-';
    return widget.booking!.roomDetails.first.calculatedNights.toString();
  }

  String get _checkInTime {
    if (widget.booking?.roomDetails.isEmpty ?? true) return '-';
    return _formatDateTime(widget.booking!.roomDetails.first.checkInDate);
  }

  String get _checkOutTime {
    if (widget.booking?.roomDetails.isEmpty ?? true) return '-';
    return _formatDateTime(widget.booking!.roomDetails.first.checkOutDate);
  }

  String get _paymentStatus {
    return widget.booking?.paymentStatus ?? 'Pending';
  }

  String? get _specialRequest {
    final request = widget.booking?.specialRequest;
    if (request == null ||
        request.isEmpty ||
        request == 'No special requests') {
      return null;
    }
    return request;
  }

  String get _packageTitle {
    try {
      if (widget.booking?.roomDetails != null &&
          widget.booking!.roomDetails.isNotEmpty &&
          widget.booking!.roomDetails.first.packageDetails != null &&
          widget.booking!.roomDetails.first.packageDetails.isNotEmpty) {
        return widget
                .booking!
                .roomDetails
                .first
                .packageDetails
                .first
                .packageName ??
            'No package selected';
      }
    } catch (_) {}
    return 'No package selected';
  }

  String? get _packageImageUrl {
    try {
      final images =
          widget.booking?.roomDetails.first.packageDetails.first.images;
      if (images != null && images.isNotEmpty) {
        return images.first.imagePath;
      }
    } catch (_) {}
    return null;
  }

  String _getButtonText() {
    if (widget.booking == null) return 'View Details';

    final status = widget.booking!.bookingStatus.toLowerCase();

    switch (status) {
      case 'reserved':
        return 'Check-In';
      case 'checkedin':
        return 'Proceed to Check-Out';
      case 'checkedout':
        return 'Receive Payment & Complete Checkout';
      default:
        return 'View Details';
    }
  }

  Color _getButtonColor() {
    if (widget.booking == null) return const Color(0xFFEB5569);

    final status = widget.booking!.overallBookingStatus.toLowerCase();

    switch (status) {
      case 'reserved':
        return const Color(0xFF75985E);
      case 'checkedin':
        return const Color(0xFF75985E);
      case 'checkedout':
        return const Color(0xFF75985E);
      default:
        return const Color(0xFFEB5569);
    }
  }

  late double _paidAtCheckin;

  Future<void> _handleCheckout() async {
    if (widget.booking == null) return;

    final checkoutProvider = Provider.of<CheckoutProvider>(
      context,
      listen: false,
    );

    final List<CheckoutPayment> payments = [];
    double sumNewPayments = 0.0;

    for (int i = 0; i < paymentEntries.length; i++) {
      final entry = paymentEntries[i];
      final TextEditingController? amountCtrl = entry['amountController'];
      final TextEditingController? refCtrl = entry['refController'];
      final dynamic method = entry['paymentMethod'];

      final rawAmount = (amountCtrl?.text ?? '').trim();
      final sanitized = rawAmount.replaceAll(',', '');

      if (sanitized.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please enter amount for Payment ${i + 1}.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final parsed = double.tryParse(sanitized);

      if (parsed != null && parsed > 0.0) {
        if (method == null || (method is String && method.trim().isEmpty)) {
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
      }

      final refText = (refCtrl?.text ?? '').trim();

      if (method == null ||
          (method is String && method.toString().trim().isEmpty)) {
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

      final methodStr = method.toString().toLowerCase();
      if (methodStr != 'cash') {
        // if (refText.isEmpty) {
        //   ScaffoldMessenger.of(context).showSnackBar(
        //     SnackBar(
        //       content: Text(
        //         'Reference No is required for ${method.toString()} (Payment ${i + 1}).',
        //       ),
        //       backgroundColor: Colors.red,
        //     ),
        //   );
        //   return;
        // }
      }

      payments.add(
        CheckoutPayment(
          paymentMode: method.toString(),
          paymentReference: refText,
          paidAmount: parsed ?? 0.0,
        ),
      );

      sumNewPayments += parsed!;
    }

    final double previousPaid = widget.booking!.totalPaidAmount;
    final double grandTotal = widget.booking!.grandTotal;
    final double balanceDue = (grandTotal - previousPaid);

    const double eps = 0.01;

    if (sumNewPayments + eps < balanceDue) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Insufficient amount collected.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // if (sumNewPayments - balanceDue > eps) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(
    //       content: Text('Amount exceeds balance due.'),
    //       backgroundColor: Colors.red,
    //     ),
    //   );
    //   return;
    // }

    final double combinedPaid = previousPaid + sumNewPayments;

    String paymentStatus;
    if (combinedPaid <= 0) {
      paymentStatus = 'not paid';
    } else if ((combinedPaid - grandTotal).abs() < eps ||
        combinedPaid >= grandTotal) {
      paymentStatus = 'paid';
    } else {
      paymentStatus = 'partial';
    }

    final checkoutModel = CheckoutModel(
      paymentStatus: paymentStatus,
      payments: payments,
    );

    final success = await checkoutProvider.checkoutBooking(
      checkoutModel,
      widget.booking!.bookingId,
    );

    if (success && mounted) {
      ToastService.showSuccess(
        context,
        checkoutProvider.successMessage ?? 'Checkout completed successfully!',
      );
      final bookingProvider = Provider.of<RoomSeparatedBookingProvider>(
        context,
        listen: false,
      );
      bookingProvider.setFilters(bookingStatusId: [3]);
      await bookingProvider.fetchBookings();
      pushAndRemoveUntilFast(
        context,
        NewCheckoutListScreen(),
        (route) => false,
        ms: 100,
      );
    } else if (mounted) {
      ToastService.showError(
        context,
        checkoutProvider.error ?? 'Checkout failed!',
      );
    }
  }

  void _handleButtonPress() {
    if (widget.booking == null) return;

    final status = widget.booking!.bookingStatus.toLowerCase();

    switch (status) {
      case 'reserved':
        return;
      case 'checkedin':
        final bool isPaymentDue =
            widget.booking!.grandTotal != widget.booking!.totalPaidAmount;
        final bool showPaymentMethods =
            isPaymentDue &&
            widget.booking!.bookingStatus.toLowerCase() != 'reserved' &&
            widget.booking!.bookingStatus.toLowerCase() != 'checkedout';

        _showCheckoutConfirmation();
        return;
      case 'checkedout':
        break;
      default:
        break;
    }
  }

  void _showCheckoutConfirmation() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final theme = Theme.of(context);

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          backgroundColor: Colors.white,
          elevation: 8,
          title: Text(
            'Confirm Checkout',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18.sp,
              color: Colors.black87,
            ),
          ),
          content: Text(
            'Are you sure you want to checkout $_guestName?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14.sp, color: Colors.black54),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _handleCheckout();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEB5569),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: const Text(
                'Checkout',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final sizingInfo = getDeviceType(MediaQuery.of(context).size);
    final isTablet = sizingInfo == DeviceScreenType.tablet;
    final checkoutProvider = Provider.of<CheckoutProvider>(context);

    return Scaffold(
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
                width: 30.w,
                height: 30.h,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),

            title: Text(
              "_guestName",
              style: TextStyle(
                fontSize: isTablet ? 18.sp : 15.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: Colors.white,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: SizedBox(
              height:
                  widget.booking?.bookingStatus.toLowerCase() != 'checkedout'
                  ? 100.h
                  : 60.h,
              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total for Stay",
                        style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
                      ),
                      Text(
                        widget.booking!.grandTotal.toString(),
                        style: TextStyle(fontSize: 12.sp, color: Colors.black),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total Paid at Check-in",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: const Color(0xFF1FA155),
                        ),
                      ),
                      Text(
                        _formatCurrency(_paidAtCheckin),
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: const Color(0xFF1FA155),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total Balance Due",
                        style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
                      ),
                      Text(
                        _formatCurrency(
                          widget.booking!.grandTotal - _paidAtCheckin,
                        ),
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: const Color(0xFFE13535),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  if (widget.booking?.bookingStatus.toLowerCase() !=
                      'checkedout')
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: checkoutProvider.isLoading
                            ? null
                            : _handleButtonPress,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 10.h),
                          backgroundColor: _getButtonColor(),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          elevation: 0,
                        ),
                        child: checkoutProvider.isLoading
                            ? SizedBox(
                                width: 20.w,
                                height: 20.w,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Text(
                                _getButtonText(),
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: widget.booking == null
          ? _buildErrorState(isTablet)
          : GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                children: [
                  guestCard(
                    booking: widget.booking,
                    avatarLetter: _guestAvatarLetter,
                    guestName: _guestName,
                    summary: _guestSummary,
                    isTablet: isTablet,
                    context: context,
                    onEdit: () {},
                  ),

                  SizedBox(height: 8.h),

                  // Booking details card with real data
                  _buildBookingDetailsCard(isTablet),

                  SizedBox(height: 8.h),

                  // Room details card
                  _buildRoomDetailsCard(isTablet),

                  SizedBox(height: 8.h),

                  // Package details card (inserted after room details)
                  _buildPackageCard(isTablet),

                  SizedBox(height: 8.h),

                  _buildPaymentCard(isTablet),

                  SizedBox(height: 8.h),
                  if (widget.booking != null &&
                      (widget.booking!.grandTotal -
                              widget.booking!.totalPaidAmount) >
                          eps &&
                      widget.booking!.bookingStatus.toLowerCase() !=
                          'reserved' &&
                      widget.booking!.bookingStatus.toLowerCase() !=
                          'checkedout')
                    _buildCollectPaymentCard(isTablet),
                  SizedBox(height: 8.h),
                  _buildSpecialRequestsCard(isTablet),

                  SizedBox(height: 8.h),
                ],
              ),
            ),
    );
  }

  Widget _buildErrorState(bool isTablet) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: Colors.red, size: 50.sp),
          SizedBox(height: 16.h),
          Text(
            'No booking data available',
            style: TextStyle(
              fontSize: isTablet ? 16.sp : 14.sp,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingDetailsCard(bool isTablet) {
    return _cardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Booking Details'),
          SizedBox(height: 5.h),
          dottedSeparator(),
          SizedBox(height: 8.h),
          Text(
            'Booking ID',
            style: TextStyle(
              fontSize: isTablet ? 11.sp : 10.sp,
              color: const Color(0xFF74809A),
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5.r),
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xFFFFF8EC), Color(0xFFFFFFFF)],
              ),
            ),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Confirmation #: ',
                    style: TextStyle(
                      color: const Color(0xFFB54D1D),
                      fontWeight: FontWeight.w700,
                      fontSize: isTablet ? 13.sp : 12.5.sp,
                    ),
                  ),
                  TextSpan(
                    text: widget.booking?.bookingCode ?? '-',
                    style: TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w700,
                      fontSize: isTablet ? 14.sp : 13.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 8.h),

          // Source
          _detailRow(
            label: 'Source',
            value: widget.booking?.source ?? '-',
            isTablet: isTablet,
          ),

          SizedBox(height: 8.h),

          // Check In
          _detailRow(
            label: 'Check In',
            value: _checkInTime,
            isTablet: isTablet,
            icon: Image.asset('assets/images/pin.png', height: 20),
          ),

          SizedBox(height: 8.h),

          // Check Out
          _detailRow(
            label: 'Check Out',
            value: _checkOutTime,
            isTablet: isTablet,
            icon: Image.asset('assets/images/check_out.png', height: 20),
          ),

          SizedBox(height: 8.h),
        ],
      ),
    );
  }

  Widget _buildRoomDetailsCard(bool isTablet) {
    return _cardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Room Details'),
          SizedBox(height: 5.h),
          dottedSeparator(),
          SizedBox(height: 8.h),

          if (widget.booking?.roomDetails.isNotEmpty ?? false)
            ...widget.booking!.roomDetails.map(
              (room) => _roomDetailItem(room, isTablet),
            )
          else
            Text(
              'No room details available',
              style: TextStyle(
                fontSize: isTablet ? 12.sp : 11.sp,
                color: Colors.grey,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPackageCard(bool isTablet) {
    final hasPackage =
        (_packageTitle.isNotEmpty && _packageTitle != 'No package selected');
    if (!hasPackage) return SizedBox.shrink();

    return _cardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Package Details'),
          SizedBox(height: 5.h),
          dottedSeparator(),
          SizedBox(height: 8.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _packageImageUrl != null && _packageImageUrl!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: Image.network(
                        _packageImageUrl!,
                        width: 55.w,
                        height: 55.w,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Image.asset(
                              'assets/images/tours.png',
                              width: 55.w,
                              height: 55.w,
                              fit: BoxFit.cover,
                            ),
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: Image.asset(
                        'assets/images/tours.png',
                        width: 55.w,
                        height: 55.w,
                        fit: BoxFit.cover,
                      ),
                    ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PACKAGE',
                      style: TextStyle(
                        fontSize: isTablet ? 11.sp : 10.sp,
                        color: const Color(0xFF74809A),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      _packageTitle,
                      style: TextStyle(
                        fontSize: isTablet ? 14.sp : 13.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _roomDetailItem(RoomDetail room, bool isTablet) {
    print('Room Number: ${room.roomNo}');
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: Image.asset(
              'assets/images/rooms.png',
              width: 55.w,
              height: 55.w,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              room.roomTypeName,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          if (room.roomNo.toString().isNotEmpty) ...[
                            SizedBox(width: 8.w),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 7.w,
                                vertical: 3.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                              child: Text(
                                room.roomNo.toString(),
                                style: TextStyle(
                                  fontSize: isTablet ? 6.sp : 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                  ],
                ),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    Icon(
                      Icons.people_alt_outlined,
                      size: 15.sp,
                      color: Colors.orange.shade700,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      '${room.noOfAdult} Adults, ${room.noOfChild} Children',
                      style: TextStyle(
                        fontSize: isTablet ? 11.sp : 10.sp,
                        color: Color(0xff6B7280),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    isKeyCardAssigned
                        ? Row(
                            children: [
                              Image.asset(
                                'assets/images/key.png',
                                width: isTablet ? 9.w : 14.w,
                                height: isTablet ? 9.h : 14.h,
                                fit: BoxFit.contain,
                                color: Color(0xff1FA155),
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                "Key Card Assigned",
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: Color(0xff1FA155),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          )
                        : SizedBox(
                            width: 120.w,
                            height: 29.h,
                            child: Container(
                              margin: EdgeInsets.all(1.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF7D6E),
                                borderRadius: BorderRadius.circular(6.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFA7663),
                                    blurRadius: 0,
                                    spreadRadius: 0,
                                    offset: const Offset(0, 0),
                                  ),
                                ],
                              ),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    isKeyCardAssigned = true;
                                  });
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.asset(
                                      'assets/images/key.png',
                                      width: isTablet ? 9.w : 14.w,
                                      height: isTablet ? 9.h : 14.h,
                                      fit: BoxFit.contain,
                                    ),
                                    SizedBox(width: 3.w),
                                    Text(
                                      "Assign Key Card",
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                    SizedBox(width: 5.w),
                    SizedBox(
                      width: 38.w,
                      height: 27.h,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Color(0xFF4C47B2),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Center(
                          child: InkWell(
                            onTap: () {
                              showAutomationStatusDialog(context);
                            },
                            child: Image.asset(
                              'assets/images/connect.png',
                              width: isTablet ? 9.w : 18.w,
                              height: isTablet ? 9.h : 18.h,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void showAutomationStatusDialog(BuildContext context) {
    bool guestKeycardActive = true;
    bool powerOn = true;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              backgroundColor: Colors.white,
              insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Container(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Automation Status",
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Image.asset(
                            'assets/images/oneclose.png',
                            width: 22.w,
                            height: 22.h,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/settings.png',
                          width: 40.w,
                          height: 40.h,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(width: 4.w),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Power ON",
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                "Guest Keycard detected in power slot.",
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Transform.scale(
                          scale: 0.7,
                          child: Material(
                            type: MaterialType.transparency,
                            child: SwitchTheme(
                              data: SwitchThemeData(
                                thumbColor: MaterialStateProperty.all(
                                  Colors.white,
                                ),
                                trackColor:
                                    MaterialStateProperty.resolveWith<Color>((
                                      states,
                                    ) {
                                      return states.contains(
                                            MaterialState.selected,
                                          )
                                          ? const Color(0xFF2563EB)
                                          : const Color(0xFFE0E0E0);
                                    }),
                                trackOutlineColor: MaterialStateProperty.all(
                                  Colors.transparent,
                                ),
                                trackOutlineWidth: MaterialStateProperty.all(
                                  0.0,
                                ),
                              ),
                              child: Switch(
                                value: isActive,
                                onChanged: (value) {
                                  dialogSetState(() {
                                    isActive = value;
                                  });
                                  this.setState(() {});
                                },
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/keycard.png',
                          width: 40.w,
                          height: 40.h,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(width: 4.w),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Guest Keycard Active",
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                "Last Scanned : 10:12 AM",
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Transform.scale(
                          scale: 0.7,
                          child: Material(
                            type: MaterialType.transparency,
                            child: SwitchTheme(
                              data: SwitchThemeData(
                                thumbColor: MaterialStateProperty.all(
                                  Colors.white,
                                ),
                                trackColor:
                                    MaterialStateProperty.resolveWith<Color>((
                                      states,
                                    ) {
                                      return states.contains(
                                            MaterialState.selected,
                                          )
                                          ? const Color(0xFF2563EB)
                                          : const Color(0xFFE0E0E0);
                                    }),
                                trackOutlineColor: MaterialStateProperty.all(
                                  Colors.transparent,
                                ),
                                trackOutlineWidth: MaterialStateProperty.all(
                                  0.0,
                                ),
                              ),
                              child: Switch(
                                value: isActive,
                                onChanged: (value) {
                                  dialogSetState(() {
                                    isActive = value;
                                  });
                                  this.setState(() {});
                                },
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/tv.png',
                          width: 40.w,
                          height: 40.h,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(width: 4.w),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "TV ON",
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                "TV is powered on through guest keycard.",
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Transform.scale(
                          scale: 0.7,
                          child: Material(
                            type: MaterialType.transparency,
                            child: SwitchTheme(
                              data: SwitchThemeData(
                                thumbColor: MaterialStateProperty.all(
                                  Colors.white,
                                ),
                                trackColor:
                                    MaterialStateProperty.resolveWith<Color>((
                                      states,
                                    ) {
                                      return states.contains(
                                            MaterialState.selected,
                                          )
                                          ? const Color(0xFF2563EB)
                                          : const Color(0xFFE0E0E0);
                                    }),
                                trackOutlineColor: MaterialStateProperty.all(
                                  Colors.transparent,
                                ),
                                trackOutlineWidth: MaterialStateProperty.all(
                                  0.0,
                                ),
                              ),
                              child: Switch(
                                value: isActive,
                                onChanged: (value) {
                                  dialogSetState(() {
                                    isActive = value;
                                  });
                                  this.setState(() {});
                                },
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPaymentCard(bool isTablet) {
    final String paymentStatus = _paymentStatus;
    final String paymentNote = _getPaymentNote(paymentStatus);
    final bookingLocal = widget.booking;
    final String packageTitle = _packageTitle;

    final double packageTotal =
        bookingLocal?.roomDetails.isNotEmpty == true &&
            bookingLocal!.roomDetails.first.packageDetails.isNotEmpty
        ? bookingLocal.roomDetails.first.packageDetails.first.basePrice
        : 0.0;
    final int adults = bookingLocal?.adultCount ?? 1;
    final int children = bookingLocal?.childCount ?? 0;
    final int totalGuests = adults + children;
    final int totalNoOfPerson =
        (bookingLocal?.adultCount ?? 0) + (bookingLocal?.childCount ?? 0);
    final double packagePerPerson = totalGuests > 0
        ? packageTotal
        : packageTotal;

    double totalRoomAmount = 0.0;

    if (bookingLocal?.roomDetails != null) {
      for (final room in bookingLocal!.roomDetails) {
        totalRoomAmount += room.totalPrice;
      }
    }

    double recalculatedSubtotal = 0.0;
    if (bookingLocal != null) {
      final int nights = bookingLocal.noOfDays ?? 1;
      final int totalPersons =
          (bookingLocal.adultCount ?? 0) + (bookingLocal.childCount ?? 0);

      for (final room in bookingLocal.roomDetails) {
        recalculatedSubtotal += room.basePrice * nights;
        for (final addOn in room.addOnDetails) {
          recalculatedSubtotal = (addOn.basedPrice ?? 0.0);
        }
      }

      for (final room in bookingLocal.roomDetails) {
        for (final package in room.packageDetails) {
          recalculatedSubtotal += package.basePrice * totalPersons;
        }
      }

      for (final room in bookingLocal.roomDetails) {
        for (final service in room.serviceDetails) {
          recalculatedSubtotal += service.basePrice;
        }
      }
    }

    final double subtotal = (bookingLocal?.subTotal ?? 0);
    final double gst = _calculateTotalGST(bookingLocal);
    final double discount = _calculateTotalDiscount(bookingLocal);
    final double totalAmount =
        bookingLocal?.grandTotal ?? (subtotal + gst - discount);

    final int totalNights = bookingLocal?.noOfDays ?? 0;
    final String packagePerPersonLabel = packageTotal > 0
        ? '₹${_formatNumber(packagePerPerson)} per person x $totalGuests'
        : '—';

    return _cardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            'Payment & Actions',
            TextStyle(
              fontSize: isTablet ? 12.sp : 13.sp,
              color: Colors.green.shade700,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 7.h),
          dottedSeparator(),
          SizedBox(height: 8.h),
          _sectionLabel('Payment Status'),
          SizedBox(height: 8.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 12.w),
            decoration: BoxDecoration(
              color: paymentStatus.toLowerCase().contains('pending')
                  ? Colors.red.shade50
                  : Colors.green.shade50,
              borderRadius: BorderRadius.circular(10.r),
              border: Border(
                left: BorderSide(
                  color: paymentStatus.toLowerCase().contains('pending')
                      ? Colors.red.shade400
                      : Colors.green.shade700,
                  width: 4,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  paymentStatus,
                  style: TextStyle(
                    fontSize: isTablet ? 14.sp : 13.sp,
                    color: paymentStatus.toLowerCase().contains('pending')
                        ? Colors.red.shade700
                        : Colors.green.shade700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  paymentNote,
                  style: TextStyle(
                    fontSize: isTablet ? 12.sp : 12.sp,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),

          if (bookingLocal?.roomDetails != null &&
              bookingLocal!.roomDetails.isNotEmpty)
            ...bookingLocal.roomDetails.map((room) {
              final int nights = bookingLocal?.noOfDays ?? 1;

              final double basePricePerNight = room.basePrice;
              double addOnPricePerNight = 0.0;
              for (final addOn in room.addOnDetails) {
                addOnPricePerNight += addOn.basedPrice;
              }

              final double roomSubTotal =
                  (basePricePerNight + addOnPricePerNight) * nights;

              final double roomTaxTotal = room.taxes.fold(
                0.0,
                (sum, tax) => sum + (tax.taxAmount ?? 0.0),
              );
              final double totalRoomAmount = room.basePrice * nights;
              final String roomPerNightLabel = addOnPricePerNight > 0
                  ? '(₹${_formatNumber(basePricePerNight)} x $nights nights)'
                  : '₹${_formatNumber(basePricePerNight)} x $nights nights';

              return Column(
                children: [
                  _priceRow(
                    title: '${room.roomTypeName} ($nights Nights)',
                    subtitle: roomPerNightLabel,
                    value: '₹ ${_formatNumber(totalRoomAmount)}',
                    isTablet: isTablet,
                  ),
                  SizedBox(height: 8.h),
                  ...room.addOnDetails.map((addOn) {
                    final String addOnLabel =
                        '(₹${_formatNumber(addOn.basedPrice)})';

                    return Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: _priceRow(
                        title: addOn.addOnName,
                        subtitle: addOnLabel,
                        value: '₹ ${_formatNumber(addOn.basedPrice)}',
                        isTablet: isTablet,
                      ),
                    );
                  }),
                  ...room.serviceDetails.map((service) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: _priceRow(
                        title: '${service.serviceName} (x${service.quantity})',
                        subtitle:
                            '₹ ${_formatNumber(service.basePrice)} per item',
                        value: '₹ ${_formatNumber(service.totalPrice)}',
                        isTablet: isTablet,
                      ),
                    );
                  }),
                ],
              );
            }).toList(),
          if (packageTotal > 0) ...[
            _priceRow(
              title: packageTitle,
              subtitle: packagePerPersonLabel,
              value: '₹ ${_formatNumber(packageTotal * totalNoOfPerson)}',
              isTablet: isTablet,
            ),
            SizedBox(height: 12.h),
          ],

          dottedSeparator(),
          SizedBox(height: 8.h),
          _twoColumnLabelValue(
            'Subtotal',
            '₹ ${_formatNumber(subtotal)}',
            isTablet: isTablet,
          ),
          SizedBox(height: 8.h),
          dottedSeparator(),
          if (gst > 0) ...[
            SizedBox(height: 8.h),
            _twoColumnLabelValue(
              'Taxes',
              '₹ ${_formatNumber(gst)}',
              smallNote: _getGSTNote(bookingLocal),
              isTablet: isTablet,
            ),
          ],
          if (discount > 0) ...[
            SizedBox(height: 8.h),
            dottedSeparator(),
            SizedBox(height: 8.h),
            _twoColumnLabelValue(
              'Discount',
              '₹ ${_formatNumber(discount)}',
              isTablet: isTablet,
            ),
          ],
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Pre-payment",
                style: TextStyle(fontSize: isTablet ? 16.sp : 13.sp),
              ),
              Text(
                _formatCurrency(widget.booking!.totalPaidAmount),
                style: TextStyle(
                  fontSize: isTablet ? 16.sp : 13.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if ((widget.booking!.grandTotal - _paidAtCheckin) != 0)
            Column(
              children: [
                SizedBox(height: 10.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    vertical: 10.h,
                    horizontal: 14.w,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5F0DD),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Current Balance',
                        style: TextStyle(
                          fontSize: isTablet ? 16.sp : 13.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        _formatCurrency(
                          widget.booking!.grandTotal - _paidAtCheckin,
                        ),
                        style: TextStyle(
                          fontSize: isTablet ? 16.sp : 13.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12.h),
              ],
            ),
          SizedBox(height: 10.h),
        ],
      ),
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
                fontSize: 13.sp,
                color: const Color(0xff000000),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () {
                final balanceDue = _currentBalanceDue();
                final sumEntered = _sumEnteredPayments();
                final remaining = (balanceDue - sumEntered).clamp(
                  0.0,
                  double.infinity,
                );

                if (remaining <= eps) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('No balance left to collect.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                final newCtrl = TextEditingController(
                  text: _formatNumber(remaining),
                );
                final newRef = TextEditingController();
                final newFocus = FocusNode();

                newFocus.addListener(() {
                  if (newFocus.hasFocus) {
                    newCtrl.text = _stripFormatting(newCtrl.text);
                    newCtrl.selection = TextSelection.fromPosition(
                      TextPosition(offset: newCtrl.text.length),
                    );
                  } else {
                    final parsed =
                        double.tryParse(_stripFormatting(newCtrl.text)) ?? 0.0;
                    newCtrl.text = _formatNumber(parsed);
                  }
                });

                setState(() {
                  paymentEntries.add({
                    "amountController": newCtrl,
                    "paymentMethod": null,
                    "refController": newRef,
                    "focusNode": newFocus,
                  });
                });

                Future.delayed(
                  Duration(milliseconds: 100),
                  () => FocusScope.of(context).requestFocus(newFocus),
                );
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFFFFF),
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
                  size: 18.sp,
                ),
              ),
              label: Text(
                "Add Payment",
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff2A2A2A),
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 1.h),
        Column(
          children: List.generate(paymentEntries.length, (index) {
            final payment = paymentEntries[index];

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
                            fontSize: 12.sp,
                            color: const Color(0xFF000000),
                          ),
                        ),
                        if (paymentEntries.length > 1)
                          GestureDetector(
                            onTap: () {
                              try {
                                payment["amountController"]?.dispose();
                                payment["refController"]?.dispose();
                              } catch (_) {}
                              setState(() {
                                paymentEntries.removeAt(index);
                              });
                            },
                            child: Image.asset(
                              'assets/images/resclose.png',
                              width: 18.w,
                              height: 18.h,
                              fit: BoxFit.contain,
                              color: Colors.black,
                            ),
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
                      labelFontWeight: FontWeight.w600,
                    ),

                    SizedBox(height: 6.h),
                    buildDirectWalkInDropdown(
                      label: "Payment Method",
                      value: payment["paymentMethod"],
                      items: const ['Cash', 'Card', 'UPI'],
                      onChanged: (v) =>
                          setState(() => payment["paymentMethod"] = v),
                      iconPath: 'assets/images/email_icons.png',
                      labelFontSize: 12.5.sp,
                      arrowIconSize: 20.sp,
                      labelFontWeight: FontWeight.w600,
                    ),
                    if ((payment["amountController"] as TextEditingController)
                            .text
                            .isNotEmpty &&
                        (payment["paymentMethod"] == "Card" ||
                            payment["paymentMethod"] == "UPI")) ...[
                      Padding(
                        padding: EdgeInsets.only(top: 5.h),
                        child: GestureDetector(
                          onTap: () async {
                            final amtText =
                                (payment["amountController"]
                                        as TextEditingController)
                                    .text
                                    .trim();
                            final parsed = double.tryParse(
                              amtText.replaceAll(',', ''),
                            );
                            if (parsed == null || parsed <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please enter a valid amount'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                            // final amountInPaise = (parsed * 100).round();
                            final amountInPaise = 100;
                            final razorpayOrderProvider =
                                Provider.of<CreateRazorpayOrderId>(
                                  context,
                                  listen: false,
                                );
                            final created = await razorpayOrderProvider
                                .createRazorpayOrderId(amountInPaise);

                            if (!created) {
                              final err =
                                  razorpayOrderProvider.error ??
                                  'Failed to create order';
                              debugPrint("CreateOrder failed: $err");
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(err),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                            final orderId = razorpayOrderProvider.orderId;
                            debugPrint(
                              "CreateOrder succeeded: orderId=$orderId",
                            );
                            _showPaymentChoiceSheet(
                              amountInPaise: amountInPaise,
                              payEntryIndex: index,
                              orderId: orderId,
                            );
                          },
                          child: Container(
                            height: 28.h,
                            width: 85.w,
                            padding: EdgeInsets.symmetric(horizontal: 6.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF7766),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  'assets/images/pointer.png',
                                  width: 14.w,
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  "Pay Now",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],

                    SizedBox(height: 6.h),
                    buildHypenLabeledField(
                      "Reference No",
                      "--Enter Reference No--",
                      hintImagePath: 'assets/images/company.png',
                      controller: payment["refController"],
                      labelColor: const Color(0xff3A3C43),
                      hintColor: const Color(0xff6F7176),
                      labelFontWeight: FontWeight.w600,
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildSpecialRequestsCard(bool isTablet) {
    if (_specialRequest == null) {
      return SizedBox.shrink();
    }

    return _cardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            'Special Requests',
            TextStyle(
              fontSize: isTablet ? 16.sp : 15.sp,
              color: Colors.green.shade700,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.h),
            decoration: BoxDecoration(
              color: Colors.yellow.shade50,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset('assets/images/star.jpg', height: 20, width: 20),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    _specialRequest!,
                    style: TextStyle(
                      fontSize: isTablet ? 13.sp : 12.sp,
                      fontWeight: FontWeight.w600,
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

  Widget _detailRow({
    required String label,
    required String value,
    required bool isTablet,
    Widget? icon,
  }) {
    return Row(
      children: [
        if (icon != null) ...[icon, SizedBox(width: 8.w)],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: isTablet ? 11.sp : 10.sp,
                  color: const Color(0xFF74809A),
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                value,
                style: TextStyle(
                  fontSize: isTablet ? 13.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getPaymentNote(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return 'Payment completed successfully.';
      case 'pending':
        return 'Guest to pay at the hotel.';
      case 'partial':
        return 'Partial payment received.';
      default:
        return 'Payment status: $status';
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'checkedin':
        return const Color(0xFF21B537);
      case 'checkedout':
        return const Color(0xFF2E89FF);
      case 'confirmed':
      case 'reserved':
        return const Color(0xFFFFA500);
      case 'cancelled':
        return const Color(0xFFDB5A5A);
      default:
        return const Color(0xFF737373);
    }
  }

  double _calculateTotalGST(Booking? booking) {
    if (booking == null) return 0.0;

    double totalGST = 0.0;

    for (final room in booking.roomDetails) {
      for (final tax in room.taxes) {
        totalGST += tax.taxAmount ?? 0.0;
      }
    }

    // Calculate GST from packages
    for (final room in booking.roomDetails) {
      for (final service in room.serviceDetails) {
        for (final tax in service.serviceTaxDetails) {
          totalGST += tax.taxAmount ?? 0.0;
        }
      }
    }

    for (final room in booking.roomDetails) {
      for (final service in room.addOnDetails) {
        for (final tax in service.taxes) {
          totalGST += tax.taxAmount ?? 0.0;
        }
      }
    }

    // Calculate GST from services
    for (final room in booking.roomDetails) {
      for (final package in room.packageDetails) {
        for (final tax in package.taxes) {
          totalGST += tax.taxAmount;
        }
      }
    }

    return totalGST;
  }

  double _calculateTotalDiscount(Booking? booking) {
    if (booking == null) return 0.0;

    double totalDiscount = 0.0;

    // Calculate discount from rooms
    for (final room in booking.roomDetails) {
      totalDiscount += room.discountPrice;
    }

    // Calculate discount from packages
    for (final room in booking.roomDetails) {
      for (final package in room.packageDetails) {
        totalDiscount += package.discountPrice;
      }
    }

    return totalDiscount;
  }

  String _getGSTNote(Booking? booking) {
    if (booking == null) return '(Calculated on Room & Package)';

    final roomTaxRates = <String>{};
    final packageTaxRates = <String>{};

    for (final room in booking.roomDetails) {
      for (final tax in room.taxes) {
        if (tax.taxPercentage > 0) {
          roomTaxRates.add('${tax.taxPercentage}% ${tax.taxName}');
        }
      }
    }

    for (final room in booking.roomDetails) {
      for (final package in room.packageDetails) {
        for (final tax in package.taxes) {
          if (tax.taxPercentage > 0) {
            packageTaxRates.add('${tax.taxPercentage}% ${tax.taxName}');
          }
        }
      }
    }

    final allTaxRates = {...roomTaxRates, ...packageTaxRates};
    if (allTaxRates.isEmpty) return '(Taxes applied)';

    return '(${allTaxRates.join(', ')})';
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

  Widget _sectionTitle(String text, [TextStyle? style]) {
    return Text(
      text,
      style:
          style ??
          TextStyle(
            fontSize: 13.sp,
            color: Colors.green.shade700,
            fontWeight: FontWeight.w800,
          ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        color: Colors.grey.shade700,
        fontWeight: FontWeight.w700,
        fontSize: 12.sp,
      ),
    );
  }

  String _formatNumber(double value) {
    try {
      final f = NumberFormat('#,##,##0.00', 'en_IN');
      return f.format(value);
    } catch (_) {
      return value.toStringAsFixed(2);
    }
  }

  Widget _priceRow({
    required String title,
    required String subtitle,
    required String value,
    required bool isTablet,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: isTablet ? 14.sp : 13.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: isTablet ? 12.sp : 11.sp,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 14.sp : 13.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _twoColumnLabelValue(
    String label,
    String value, {
    String? smallNote,
    required bool isTablet,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 13.sp : 12.sp,
                color: Colors.black87,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: isTablet ? 13.sp : 12.sp,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        if (smallNote != null) ...[
          SizedBox(height: 4.h),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              smallNote,
              style: TextStyle(
                fontSize: isTablet ? 11.sp : 10.sp,
                color: Colors.black54,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

Widget dottedSeparator() {
  return SizedBox(
    height: 2.h,
    child: LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 8.0;
        const dashSpace = 5.0;
        final count = (constraints.maxWidth / (dashWidth + dashSpace)).floor();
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
