import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

// RazorpayHandler (clean)
class RazorpayHandler {
  Razorpay? _razorpay;
  void Function(String orderId, String paymentId, String signature)? _onSuccess;
  void Function(String error)? _onError;

  RazorpayHandler() {
    _razorpay = Razorpay();
    _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
    _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, _handleError);
  }

  void start({
    required String apiKey,
    required String orderId,
    required int amountInPaise,
    required String name,
    required String mobile,
    required String email,
    required void Function(String orderId, String paymentId, String signature) onSuccess,
    required void Function(String error) onError,
  }) {
    _onSuccess = onSuccess;
    _onError = onError;
    final options = {
      'key': apiKey,
      'amount': amountInPaise,
      'order_id': orderId,
      'name': name,
      'prefill': {'contact': mobile, 'email': email},
    };
    _razorpay!.open(options);
  }

  void _handleSuccess(PaymentSuccessResponse r) {
    if (r.orderId != null && r.paymentId != null && r.signature != null) {
      _onSuccess?.call(r.orderId!, r.paymentId!, r.signature!);
    } else {
      _onError?.call("Payment success response missing fields");
    }
  }

  void _handleError(PaymentFailureResponse r) {
    _onError?.call("Payment failed: ${r.code} ${r.message}");
  }

  void dispose() {
    _razorpay?.clear();
  }
}


