import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../../core/utils/constant.dart';
import '../../../core/utils/error_utils.dart';
import '../../models/dashboard/get_top_selling_Items_model.dart';
import '../login/refresh_token_provider.dart';

class GetTopSellingProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  TopSellingResponse? _topSellingData;
  String? _selectedFrequency;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  TopSellingResponse? get topSellingData => _topSellingData;
  String? get selectedFrequency => _selectedFrequency;

  /// Fetch top selling items for a specific frequency
  /// Frequency can be: 'daily', 'weekly', 'monthly', 'yearly'
  /// Optional `value` can be passed to API as additional filter/param.
  Future<bool> fetchTopSelling(String frequency, {int? value}) async {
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
      _selectedFrequency = frequency;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Dashboard/GetTopSellingItems?frequency=$frequency");

      final Map<String, dynamic> requestBody = {
        'frequency': frequency,
        // include value if provided
        if (value != null) 'value': value,
      };

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(requestBody),
      );

      // defensive decode (handle empty body or non-json)
      final decodedBody = response.body.isNotEmpty
          ? json.decode(response.body)
          : <String, dynamic>{};

      if (response.statusCode == 200) {
        // API style may return { "data": { ... } } or { "items": [...] }
        Map<String, dynamic>? dataMap;
        if (decodedBody is Map<String, dynamic>) {
          if (decodedBody['data'] is Map<String, dynamic>) {
            dataMap = decodedBody['data'] as Map<String, dynamic>;
          } else if (decodedBody['data'] is List) {
            // If API returns data as list, wrap it into expected shape
            dataMap = {'items': decodedBody['data']};
          } else if (decodedBody.containsKey('items')) {
            dataMap = decodedBody;
          } else {
            dataMap = decodedBody;
          }
        }

        if (dataMap != null) {
          try {
            _topSellingData = TopSellingResponse.fromJson(dataMap);
          } catch (e) {
            // fallback: try to parse items list manually
            final itemsRaw = dataMap['items'] as List<dynamic>?;
            if (itemsRaw != null) {
              _topSellingData = TopSellingResponse(
                totalRevenue: _parseDouble(dataMap['totalRevenue']),
                items: itemsRaw
                    .map((e) => TopSellingItem.fromJson(e as Map<String, dynamic>))
                    .toList(),
              );
            } else {
              _topSellingData = null;
            }
          }
        } else {
          _topSellingData = null;
        }
        return true;
      } else {
        _errorMessage = (decodedBody is Map && decodedBody['message'] != null)
            ? decodedBody['message'].toString()
            : "Failed to fetch top selling items.";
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

  /// Clear all data
  void clearData() {
    _topSellingData = null;
    _errorMessage = null;
    _selectedFrequency = null;
    notifyListeners();
  }

  /// Get top selling items list
  List<TopSellingItem> get topSellingItems {
    return _topSellingData?.items ?? [];
  }

  /// Get total revenue
  double get totalRevenue {
    return _topSellingData?.totalRevenue ?? 0.0;
  }

  /// Get item count
  int get itemCount {
    return _topSellingData?.items.length ?? 0;
  }

  /// Get top item (highest revenue)
  TopSellingItem? get topItem {
    if (_topSellingData?.items.isEmpty ?? true) return null;

    return _topSellingData!.items.reduce((a, b) => a.revenue > b.revenue ? a : b);
  }

  /// Check if data exists for a specific frequency
  bool hasDataForFrequency(String frequency) {
    return _selectedFrequency == frequency && _topSellingData != null;
  }

  /// Get revenue percentage for a specific item
  double getRevenuePercentage(int index) {
    if (_topSellingData == null ||
        _topSellingData!.items.isEmpty ||
        index >= _topSellingData!.items.length) {
      return 0.0;
    }

    final item = _topSellingData!.items[index];
    return item.percentage;
  }

  /// Get item by index
  TopSellingItem? getItemAt(int index) {
    if (_topSellingData == null || index >= _topSellingData!.items.length) {
      return null;
    }
    return _topSellingData!.items[index];
  }

  // helper to safely parse numeric values from JSON (int or double or string)
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }
}
