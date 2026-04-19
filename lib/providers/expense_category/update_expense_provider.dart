// providers/expense_category/update_expense_category_provider.dart
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class UpdateExpenseCategoryProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> updateExpenseCategory({
    required int expenseCategoryId,
    required String expenseCategoryName,
    required String description,
    required bool status,
    XFile? image,
    BuildContext? context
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
      _successMessage = null;
      notifyListeners();

      int? finalBranchId ;
      if (context != null) {
        final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
          context,
          listen: false,
        );
        if (selectedBranchProvider.hasSelectedBranch) {
          finalBranchId = int.tryParse(
            selectedBranchProvider.selectedBranchId ?? '',
          );
        }
      }
      final url = Uri.parse("${BaseUrl.apiUrl}ExpenseCategory/update");
      var request = http.MultipartRequest('POST', url);

      request.headers['Authorization'] = 'Bearer $accessToken';
      request.fields['BranchId'] = finalBranchId.toString();
      request.fields['ExpenseCategoryId'] = expenseCategoryId.toString();
      request.fields['ExpenseCategoryName'] = expenseCategoryName;
      request.fields['Description'] = description;
      request.fields['Status'] = status.toString();

      if (image != null) {
        final imageBytes = await image.readAsBytes();
        final multipartFile = http.MultipartFile.fromBytes(
          'Image',
          imageBytes,
          filename: image.name,
          contentType: MediaType('image', 'jpeg'),
        );
        request.files.add(multipartFile);
      }

      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _successMessage = "Expense category updated successfully!";
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to update expense category.";
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}