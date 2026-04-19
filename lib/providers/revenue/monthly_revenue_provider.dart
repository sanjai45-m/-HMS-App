// providers/revenue/monthly_revenue_provider.dart
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/revenue/monthly_revenue_model.dart';
import '../branch/selected_branch_provider.dart'; // Add this import
import '../login/refresh_token_provider.dart';

// class MonthlyRevenueProvider with ChangeNotifier {
//   bool _isLoading = false;
//   String? _errorMessage;
//   MonthlyRevenueModel? _monthlyRevenue;
//   DateTime? _startDate;
//   DateTime? _endDate;
//
//   bool get isLoading => _isLoading;
//   String? get errorMessage => _errorMessage;
//   MonthlyRevenueModel? get monthlyRevenue => _monthlyRevenue;
//   DateTime? get startDate => _startDate;
//   DateTime? get endDate => _endDate;
//
//   void resetMessages() {
//     _errorMessage = null;
//     notifyListeners();
//   }
//
//   // Date calculation methods
//   Map<String, DateTime> _getDateRangeForFilter(String filter) {
//     final now = DateTime.now();
//     switch (filter) {
//       case 'Today':
//         final start = DateTime(now.year, now.month, now.day);
//         final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
//         return {'start': start, 'end': end};
//
//       case 'Last 7 days':
//         final start = now.subtract(const Duration(days: 7));
//         return {'start': start, 'end': now};
//
//       case 'Last 30 days':
//         final start = now.subtract(const Duration(days: 30));
//         return {'start': start, 'end': now};
//
//       case 'Month-to-Date(MTD)':
//         final start = DateTime(now.year, now.month, 1);
//         return {'start': start, 'end': now};
//
//       default:
//         return {'start': now, 'end': now};
//     }
//   }
//
//   DateTime _getComparisonDate(String comparison, DateTime baseDate) {
//     switch (comparison) {
//       case 'vs Yesterday':
//         return baseDate.subtract(const Duration(days: 1));
//
//       case 'vs same day last week':
//         return baseDate.subtract(const Duration(days: 7));
//
//       case 'vs same day last year':
//         return DateTime(baseDate.year - 1, baseDate.month, baseDate.day);
//
//       case 'vs Last 30 days':
//         return baseDate.subtract(const Duration(days: 30));
//
//       default:
//         return baseDate.subtract(const Duration(days: 1));
//     }
//   }
//
//   String _formatDateForApi(DateTime date) {
//     // Format local DateTime as ISO 8601 string WITHOUT converting to UTC
//     // Manually construct to avoid timezone offset
//     return '${date.year}-${_twoDigits(date.month)}-${_twoDigits(date.day)}'
//         'T${_twoDigits(date.hour)}:${_twoDigits(date.minute)}:${_twoDigits(date.second)}.000';
//   }
//
//   String _twoDigits(int n) => n.toString().padLeft(2, '0');
//
//   Future<bool> getMonthlyRevenue({
//     required String filter,
//     required String comparison,
//     required BuildContext
//     context, // Add context parameter to access SelectedBranchProvider
//   }) async {
//     try {
//       _isLoading = true;
//       _errorMessage = null;
//       notifyListeners();
//
//       final tokenService = TokenService();
//       final isTokenValid = await tokenService.ensureValidAccessToken();
//
//       if (!isTokenValid) {
//         _errorMessage = 'Session expired. Please log in again.';
//         notifyListeners();
//         return false;
//       }
//
//       final accessToken = await tokenService.storage.read(key: 'access_token');
//
//       // Get selected branch from global provider
//       final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
//         context,
//         listen: false,
//       );
//       final String? branchId = selectedBranchProvider.selectedBranchId;
//
//       if (branchId == null || branchId.isEmpty) {
//         _errorMessage = 'No branch selected. Please select a branch first.';
//         _isLoading = false;
//         notifyListeners();
//         return false;
//       }
//
//       debugPrint('Fetching revenue data for branch: $branchId');
//
//       // Get date range for current period
//       final currentRange = _getDateRangeForFilter(filter);
//       final currentStart = currentRange['start']!;
//       final currentEnd = currentRange['end']!;
//
//       // Get date range for comparison period
//       final comparisonStart = _getComparisonDate(comparison, currentStart);
//       final comparisonEnd = _getComparisonDate(comparison, currentEnd);
//
//       // Build URLs for both current and comparison periods with branch ID
//       final currentUrl = Uri.parse(
//         "${BaseUrl.apiUrl}Dashboard/GetMonthlyRevenue?"
//         "startDate=${_formatDateForApi(currentStart)}&"
//         "endDate=${_formatDateForApi(currentEnd)}&"
//         "BranchId=$branchId", // Add branch ID parameter
//       );
//
//       final comparisonUrl = Uri.parse(
//         "${BaseUrl.apiUrl}Dashboard/GetMonthlyRevenue?"
//         "startDate=${_formatDateForApi(comparisonStart)}&"
//         "endDate=${_formatDateForApi(comparisonEnd)}&"
//         "BranchId=$branchId", // Add branch ID parameter
//       );
//
//       debugPrint('Current URL: $currentUrl');
//       debugPrint('Comparison URL: $comparisonUrl');
//
//       // Make parallel API calls
//       final responses = await Future.wait([
//         http.post(
//           currentUrl,
//           headers: {
//             "Content-Type": "application/json",
//             "Authorization": "Bearer $accessToken",
//           },
//         ),
//         http.post(
//           comparisonUrl,
//           headers: {
//             "Content-Type": "application/json",
//             "Authorization": "Bearer $accessToken",
//           },
//         ),
//       ]);
//
//       final currentResponse = responses[0];
//       final comparisonResponse = responses[1];
//
//       debugPrint('Current response status: ${currentResponse.statusCode}');
//       debugPrint(
//         'Comparison response status: ${comparisonResponse.statusCode}',
//       );
//
//       if (currentResponse.statusCode == 200 &&
//           comparisonResponse.statusCode == 200) {
//         final currentBody = json.decode(currentResponse.body);
//         final comparisonBody = json.decode(comparisonResponse.body);
//
//         final currentRevenue = MonthlyRevenueModel.fromJson(currentBody);
//         final comparisonRevenue = MonthlyRevenueModel.fromJson(comparisonBody);
//
//         // Create combined model with comparison data
//         _monthlyRevenue = MonthlyRevenueModel(
//           revenue: currentRevenue.revenue,
//           pastRevenue: comparisonRevenue.revenue,
//           revenuePercentage: _calculatePercentage(
//             currentRevenue.revenue,
//             comparisonRevenue.revenue,
//           ),
//         );
//
//         _startDate = currentStart;
//         _endDate = currentEnd;
//
//         notifyListeners();
//         return true;
//       } else {
//         _errorMessage =
//             'Failed to load revenue data. Status codes: ${currentResponse.statusCode}, ${comparisonResponse.statusCode}';
//         debugPrint('Error response current: ${currentResponse.body}');
//         debugPrint('Error response comparison: ${comparisonResponse.body}');
//         return false;
//       }
//     } catch (e) {
//       _errorMessage = ErrorUtils.extractErrorMessage(e);
//       debugPrint('Exception in getMonthlyRevenue: $_errorMessage');
//       return false;
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   double _calculatePercentage(double current, double previous) {
//     if (previous == 0) return 0.0;
//     return ((current - previous) / previous) * 100;
//   }
//
//   String getComparisonText(String comparison) {
//     if (_monthlyRevenue == null) return '';
//
//     final current = _monthlyRevenue!.revenue;
//     final previous = _monthlyRevenue!.pastRevenue;
//     final percentage = _monthlyRevenue!.revenuePercentage;
//
//     final symbol = percentage >= 0 ? '+' : '';
//
//     switch (comparison) {
//       case 'vs Yesterday':
//         return '($symbol${percentage.toStringAsFixed(1)}%) vs. Yesterday';
//
//       case 'vs same day last week':
//         return '($symbol${percentage.toStringAsFixed(1)}%) vs. Same day last week';
//
//       case 'vs same day last year':
//         return '($symbol${percentage.toStringAsFixed(1)}%) vs. Same day last year';
//
//       case 'vs Last 30 days':
//         return '($symbol${percentage.toStringAsFixed(1)}%) vs. Last 30 days';
//
//       default:
//         return '($symbol${percentage.toStringAsFixed(1)}%) vs. Comparison period';
//     }
//   }
// }


class MonthlyRevenueProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  MonthlyRevenueModel? _monthlyRevenue;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  MonthlyRevenueModel? get monthlyRevenue => _monthlyRevenue;

  Future<bool> getMonthlyRevenue({
    required int branchId,
    required String startDate,
    required String endDate,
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
      _monthlyRevenue = null;
      notifyListeners();

      final url = Uri.parse(
        "${BaseUrl.apiUrl}Dashboard/GetMonthlyRevenue?"
            "startDate=$startDate&endDate=$endDate&BranchId=$branchId",
      );

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);

        _monthlyRevenue = MonthlyRevenueModel.fromJson(body);
        notifyListeners();
        return true;
      } else {
        final body = json.decode(response.body);
        _errorMessage = body['message'] ?? "Failed to fetch monthly revenue.";
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void resetMessages() {
    _errorMessage = null;
    notifyListeners();
  }
}
