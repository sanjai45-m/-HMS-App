import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/foodOrder/update_order_status_model.dart';
import '../login/refresh_token_provider.dart';

class UpdateOrderStatusProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  /// Updates order status for multiple orders
  Future<bool> updateOrderStatus({
    required List<int> orderIds,
    required int orderStatus,
  }) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        _successMessage = null;
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}FoodOrder/UpdateOrderStatus");

      final requestBody = UpdateOrderStatusModel(
        orderIds: orderIds,
        orderStatus: orderStatus,
      );

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(requestBody.toJson()),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _successMessage = _getSuccessMessage(orderStatus);
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to update order status.";
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Helper method to get appropriate success message based on status
  String _getSuccessMessage(int orderStatus) {
    switch (orderStatus) {
      case 1: // Pending
        return 'Order marked as Pending';
      case 2: // Preparing
        return 'Order marked as Preparing';
      case 3: // Ready
        return 'Order marked as Ready';
      case 4: // Delivered
        return 'Order marked as Delivered';
      case 5: // Cancelled
        return 'Order cancelled successfully';
      default:
        return 'Order status updated successfully';
    }
  }

  /// Get next status ID based on current status
  int getNextStatusId(int currentStatusId) {
    switch (currentStatusId) {
      case 1: // Pending -> Preparing
        return 2;
      case 2: // Preparing -> Ready
        return 3;
      case 3: // Ready -> Delivered
        return 4;
      default:
        return currentStatusId;
    }
  }

  /// Get action button text based on current status
  String getActionButtonText(int orderStatusId) {
    switch (orderStatusId) {
      case 1: // Pending
        return 'Mark as Preparing';
      case 2: // Preparing
        return 'Mark as Ready';
      case 3: // Ready
        return 'Mark as Delivered';
      case 4: // Delivered
        return 'Completed';
      case 5: // Cancelled
        return 'Cancelled';
      default:
        return 'Update Status';
    }
  }

  /// Get dialog title based on target status
  String getDialogTitle(int targetStatus) {
    switch (targetStatus) {
      case 2:
        return 'Confirm Order Preparation';
      case 3:
        return 'Confirm Order Ready';
      case 4:
        return 'Confirm Order Delivery';
      case 5:
        return 'Cancel Order';
      default:
        return 'Update Order Status';
    }
  }

  /// Get dialog description based on target status and order info
  String getDialogDescription(int targetStatus, String orderId, {String roomNo = '', String guestName = ''}) {
    switch (targetStatus) {
      case 2:
        return 'Are you sure you want to mark Order ID: $orderId as Preparing?';
      case 3:
        return 'Are you sure you want to mark Order ID: $orderId as Ready for delivery?';
      case 4:
        if (roomNo.isNotEmpty && guestName.isNotEmpty) {
          return 'Are you sure the order $orderId has been successfully delivered to $roomNo and the guest $guestName?';
        }
        return 'Are you sure you want to mark Order ID: $orderId as Delivered?';
      case 5:
        return 'Are you sure you want to cancel Order ID: $orderId? This action cannot be undone.';
      default:
        return 'Are you sure you want to update the status of Order ID: $orderId?';
    }
  }

  /// Get primary button label based on target status
  String getPrimaryButtonLabel(int targetStatus) {
    switch (targetStatus) {
      case 2:
        return 'Mark as Preparing';
      case 3:
        return 'Mark as Ready';
      case 4:
        return 'Confirm Delivery';
      case 5:
        return 'Yes, Cancel Order';
      default:
        return 'Update Status';
    }
  }

  /// Check if the primary button should be destructive (red)
  bool isDestructiveAction(int targetStatus) {
    return targetStatus == 5; // Only cancellation is destructive
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void clearData() {
    _isLoading = false;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}