import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../login/refresh_token_provider.dart';

class CreateExpenseProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  bool _isSuccess = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isSuccess => _isSuccess;

  Future<bool> createExpense({
    int? accountId,
    required int expenseCategoryId,
    required DateTime date,
    required String? paymentMethod,
    required double amount,
    required double paidAmount,
    required String notes,
    DateTime? dueDate,
    required List<File> documentFiles,
  }) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _isSuccess = false;
      notifyListeners();

      final List<Map<String, dynamic>> documents = [];
      for (final file in documentFiles) {
        final bytes = await file.readAsBytes();
        final base64String = base64Encode(bytes);
        String extension = path.extension(file.path).toLowerCase();
        String mimeType;
        switch (extension) {
          case '.pdf':
            mimeType = 'application/pdf';
            break;
          case '.jpg':
          case '.jpeg':
            mimeType = 'image/jpeg';
            break;
          case '.png':
            mimeType = 'image/png';
            break;
          case '.doc':
            mimeType = 'application/msword';
            break;
          case '.docx':
            mimeType =
                'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
            break;
          default:
            mimeType = 'application/octet-stream';
        }

        final fullBase64 = 'data:$mimeType;base64,$base64String';

        documents.add({'docId': 0, 'document': fullBase64});
      }

      final expenseData = {
        'accountId': accountId,
        'expenseCategoryId': expenseCategoryId,
        'date': date.toIso8601String(),
        'dueDate': dueDate != null
            ? "${dueDate.year.toString().padLeft(4, '0')}-"
                  "${dueDate.month.toString().padLeft(2, '0')}-"
                  "${dueDate.day.toString().padLeft(2, '0')}"
            : null,
        'paymentMethod': paymentMethod,
        'amount': amount,
        "paidAmount": paidAmount,
        'notes': notes,
        'documents': documents,
      };
      log('The create expense payload is ${expenseData.toString()}');

      final url = Uri.parse("${BaseUrl.apiUrl}Expense/CreateExpense");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(expenseData),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _isSuccess = true;
        _errorMessage = null;
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to create expense.";
        _isSuccess = false;
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _isSuccess = false;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateExpense({
    int? accountId,
    required String expenseId,
    required int? expenseCategoryId,
    required DateTime date,
    DateTime? dueDate,
    required String? paymentMethod,
    required double paidAmount,
    required double amount,
    String? notes,
    int? paymentId,
    List<File> documentFiles = const [],
    List<int> docIdsToDelete = const [],
  }) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _isSuccess = false;
      notifyListeners();

      final List<Map<String, dynamic>> documents = [];
      for (final file in documentFiles) {
        final bytes = await file.readAsBytes();
        final base64String = base64Encode(bytes);
        String extension = path.extension(file.path).toLowerCase();
        String mimeType;
        switch (extension) {
          case '.pdf':
            mimeType = 'application/pdf';
            break;
          case '.jpg':
          case '.jpeg':
            mimeType = 'image/jpeg';
            break;
          case '.png':
            mimeType = 'image/png';
            break;
          case '.doc':
            mimeType = 'application/msword';
            break;
          case '.docx':
            mimeType =
                'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
            break;
          default:
            mimeType = 'application/octet-stream';
        }

        final fullBase64 = 'data:$mimeType;base64,$base64String';

        documents.add({'docId': 0, 'document': fullBase64});
      }
      final List<Map<String, dynamic>> payments = [];
      if (paidAmount > 0) {
        payments.add({
          "paymentId": paymentId ?? 0,
          "accountId": accountId,
          "expenseId": int.tryParse(expenseId) ?? 0,
          "paymentType": paymentMethod,
          "notes": notes ?? "Expense payment",
          "paidAmount": paidAmount,
        });
      }
      final expenseData = {
        'expenseId': expenseId,
        'expenseCategoryId': expenseCategoryId,
        'date': date.toIso8601String(),
        'dueDate': dueDate != null
            ? "${dueDate.year.toString().padLeft(4, '0')}-"
                  "${dueDate.month.toString().padLeft(2, '0')}-"
                  "${dueDate.day.toString().padLeft(2, '0')}"
            : null,
        'paymentMethod': paymentMethod,
        'paidAmount': paidAmount,
        'amount': amount,
        'notes': notes ?? '',
        'documents': documents,
        'docIdsToDelete': docIdsToDelete,
        "payments": payments,
      };

      log('The update payload is ${expenseData}');
      final url = Uri.parse("${BaseUrl.apiUrl}Expense/UpdateExpense");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(expenseData),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _isSuccess = true;
        _errorMessage = null;
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to update expense.";
        _isSuccess = false;
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _isSuccess = false;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearState() {
    _isLoading = false;
    _errorMessage = null;
    _isSuccess = false;
    notifyListeners();
  }
}
