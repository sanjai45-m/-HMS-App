import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/dashboard/cashbook_transaction_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class CashBookProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  CashBookTransactionResponse? _cashBookData;

  DateTime? _fromDate;
  DateTime? _toDate;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  CashBookTransactionResponse? get cashBookData => _cashBookData;
  DateTime? get fromDate => _fromDate;
  DateTime? get toDate => _toDate;

  Future<bool> fetchCashBookTransactions({
    required BuildContext context,
    required DateTime fromDate,
    required DateTime toDate,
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
      _fromDate = fromDate;
      _toDate = toDate;
      notifyListeners();

      final branchProvider = Provider.of<SelectedBranchProvider>(
        context,
        listen: false,
      );
      final branchId = branchProvider.selectedBranchId;

      final fromStr =
          "${fromDate.year}-${fromDate.month.toString().padLeft(2, '0')}-${fromDate.day.toString().padLeft(2, '0')}";
      final toStr =
          "${toDate.year}-${toDate.month.toString().padLeft(2, '0')}-${toDate.day.toString().padLeft(2, '0')}";

      String url =
          "${BaseUrl.apiUrl}Dashboard/GetCashBookDashboard?fromDate=$fromStr&toDate=$toStr";

      if (branchId != null && branchId.isNotEmpty) {
        url += "&BranchId=$branchId";
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        _cashBookData = CashBookTransactionResponse.fromJson(body);
        return true;
      } else {
        final body = json.decode(response.body);
        _errorMessage =
            body['message'] ?? "Failed to fetch cash book transactions.";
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

  Future<bool> fetchTodayCashBookTransactions(BuildContext context) async {
    final today = DateTime.now();
    return fetchCashBookTransactions(
      context: context,
      fromDate: today,
      toDate: today,
    );
  }

  void clearData() {
    _cashBookData = null;
    _errorMessage = null;
    _fromDate = null;
    _toDate = null;
    notifyListeners();
  }
}
