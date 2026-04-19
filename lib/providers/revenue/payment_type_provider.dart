import 'dart:convert';
import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/revenue/payment_type_revenue_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class PaymentTypeRevenueProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<PaymentTypeRevenueModel> _paymentTypeRevenue = [];
  DateTime? _startDate;
  DateTime? _endDate;
  double _totalRevenue = 0.0;
  final Map<String, Color> _dynamicPaymentColors = {};
  final Random _random = Random();

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<PaymentTypeRevenueModel> get paymentTypeRevenue => _paymentTypeRevenue;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  double get totalRevenue => _totalRevenue;

  void resetMessages() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> getPaymentTypeRevenueWithDates({
    required DateTime startDate,
    required DateTime endDate,
    required String branchId,
    required BuildContext context,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      final currentUrl = Uri.parse(
        "${BaseUrl.apiUrl}Dashboard/GetRevenueByPaymentType?"
        "startDate=${_formatDateForApi(startDate)}&"
        "endDate=${_formatDateForApi(endDate)}&"
        "BranchId=$branchId",
      );

      print('Payment URL: $currentUrl');
      print('Start Date: ${_formatDateForApi(startDate)}');
      print('End Date: ${_formatDateForApi(endDate)}');

      final response = await http.post(
        currentUrl,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      print('Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('Response body: ${response.body}');
        final body = json.decode(response.body);
        final parsedResponse = PaymentTypeRevenueResponse.fromJson(body);
        _paymentTypeRevenue = parsedResponse.items;
        _totalRevenue = parsedResponse.total;
        _startDate = startDate;
        _endDate = endDate;

        notifyListeners();
        return true;
      } else {
        _errorMessage =
            'Failed to load payment type revenue data. Status code: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      print('Exception in getPaymentTypeRevenueWithDates: $_errorMessage');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Map<String, DateTime> _getDateRangeForFilter(String filter) {
    final now = DateTime.now();
    switch (filter) {
      case 'Today':
        final start = DateTime(now.year, now.month, now.day);
        final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
        return {'start': start, 'end': end};

      case 'Last 7 days':
        final start = now.subtract(const Duration(days: 7));
        return {'start': start, 'end': now};

      case 'Last 30 days':
        final start = now.subtract(const Duration(days: 30));
        return {'start': start, 'end': now};

      case 'Month-to-Date(MTD)':
        final start = DateTime(now.year, now.month, 1);
        return {'start': start, 'end': now};

      default:
        return {'start': now, 'end': now};
    }
  }

  DateTime _getComparisonDate(String comparison, DateTime baseDate) {
    switch (comparison) {
      case 'vs Yesterday':
        return baseDate.subtract(const Duration(days: 1));

      case 'vs same day last week':
        return baseDate.subtract(const Duration(days: 7));

      case 'vs same day last year':
        return DateTime(baseDate.year - 1, baseDate.month, baseDate.day);

      default:
        return baseDate.subtract(const Duration(days: 1));
    }
  }

  String _formatDateForApi(DateTime date) {
    return '${date.year}-${_twoDigits(date.month)}-${_twoDigits(date.day)}'
        'T${_twoDigits(date.hour)}:${_twoDigits(date.minute)}:${_twoDigits(date.second)}.000';
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');

  Future<bool> getPaymentTypeRevenue({
    required BuildContext context,
    required String filter,
    required String comparison,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
        context,
        listen: false,
      );
      final branchId = selectedBranchProvider.selectedBranchId ?? "0";

      final currentRange = _getDateRangeForFilter(filter);
      final currentStart = currentRange['start']!;
      final currentEnd = currentRange['end']!;

      final comparisonStart = _getComparisonDate(comparison, currentStart);
      final comparisonEnd = _getComparisonDate(comparison, currentEnd);

      final currentUrl = Uri.parse(
        "${BaseUrl.apiUrl}Dashboard/GetRevenueByPaymentType?"
        "startDate=${_formatDateForApi(currentStart)}&"
        "endDate=${_formatDateForApi(currentEnd)}&"
        "BranchId=$branchId",
      );

      print('Current Payment URL: $currentUrl');
      print('Current Start Date: ${_formatDateForApi(currentStart)}');
      print('Current End Date: ${_formatDateForApi(currentEnd)}');

      final comparisonUrl = Uri.parse(
        "${BaseUrl.apiUrl}Dashboard/GetRevenueByPaymentType?"
        "startDate=${_formatDateForApi(comparisonStart)}&"
        "endDate=${_formatDateForApi(comparisonEnd)}&"
        "BranchId=$branchId",
      );

      print('Comparison Payment URL: $comparisonUrl');
      print('Comparison Start Date: ${_formatDateForApi(comparisonStart)}');
      print('Comparison End Date: ${_formatDateForApi(comparisonEnd)}');
      final responses = await Future.wait([
        http.post(
          currentUrl,
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $accessToken",
          },
        ),
        http.post(
          comparisonUrl,
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $accessToken",
          },
        ),
      ]);

      final currentResponse = responses[0];
      final comparisonResponse = responses[1];

      print('Current response status: ${currentResponse.statusCode}');
      print('Comparison response status: ${comparisonResponse.statusCode}');

      if (currentResponse.statusCode == 200) {
        print('Current response body: ${currentResponse.body}');
      } else {
        print('Current error response: ${currentResponse.body}');
      }

      if (comparisonResponse.statusCode == 200) {
        print('Comparison response body: ${comparisonResponse.body}');
      } else {
        print('Comparison error response: ${comparisonResponse.body}');
      }

      if (currentResponse.statusCode == 200 &&
          comparisonResponse.statusCode == 200) {
        final currentBody = json.decode(currentResponse.body);
        final comparisonBody = json.decode(comparisonResponse.body);

        final currentParsed = PaymentTypeRevenueResponse.fromJson(currentBody);

        _paymentTypeRevenue = currentParsed.items;
        _totalRevenue = currentParsed.total;
        _startDate = currentStart;
        _endDate = currentEnd;

        notifyListeners();
        return true;
      } else {
        _errorMessage =
            'Failed to load payment type revenue data. Status codes: ${currentResponse.statusCode}, ${comparisonResponse.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      print('Exception in getPaymentTypeRevenue: $_errorMessage');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Map<String, double> getPaymentTypeAmounts() {
    final Map<String, double> amounts = {};

    amounts['cash'] = 0.0;
    amounts['card'] = 0.0;
    amounts['upi'] = 0.0;

    for (final payment in _paymentTypeRevenue) {
      final type = payment.paymentType.toLowerCase();
      amounts[type] = payment.revenue;

      amounts[payment.paymentType] = payment.revenue;
    }

    print('Payment Type Amounts: $amounts');
    return amounts;
  }

  Map<String, double> getPaymentTypePercentages() {
    final total = _totalRevenue;
    final Map<String, double> percentages = {};

    for (final payment in _paymentTypeRevenue) {
      percentages[payment.paymentType] = total > 0
          ? (payment.revenue / total) * 100
          : 0.0;
    }

    print('Payment Type Percentages: $percentages');
    return percentages;
  }

  List<String> getPaymentTypes() {
    return _paymentTypeRevenue.map((e) => e.paymentType).toList();
  }

  Color getPaymentTypeColor(String paymentType) {
    final normalizedType = paymentType.toLowerCase().trim();

    switch (normalizedType) {
      case 'cash':
        return const Color(0xFF75985E);
      case 'card':
        return const Color(0xFFFF8A58);
      case 'upi':
      case 'gpay':
      case 'google pay':
        return const Color(0xFFFFD4B4);
      case 'pos':
        return const Color(0xFF03A9F4);
      case 'ota':
        return const Color(0xFFFF9800);
      case 'indianbank':
      case 'pos - indian bank':
        return const Color(0xFF4A76FD);
      case 'paytm':
        return const Color(0xFFD85A5A);
      case 'prepaid':
      case 'prepaidwithota':
        return const Color(0xFF903AE1);
      case 'online':
        return const Color(0xFF00BCD4);
      case 'razorpay':
        return const Color(0xFF546E7A);
      default:
        return _getOrCreateDynamicColor(normalizedType);
    }
  }

  Color _getOrCreateDynamicColor(String paymentType) {
    if (!_dynamicPaymentColors.containsKey(paymentType)) {
      final hue = _random.nextDouble() * 360;
      final saturation = 0.7 + (_random.nextDouble() * 0.3);
      final value = 0.8 + (_random.nextDouble() * 0.2);

      _dynamicPaymentColors[paymentType] = HSVColor.fromAHSV(
        1.0,
        hue,
        saturation,
        value,
      ).toColor();
    }
    return _dynamicPaymentColors[paymentType]!;
  }

  void clearDynamicColors() {
    _dynamicPaymentColors.clear();
  }
}
