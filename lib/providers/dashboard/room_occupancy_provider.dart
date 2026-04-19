import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../../core/utils/constant.dart';
import '../../../core/utils/error_utils.dart';
import '../../models/dashboard/room_occupancy_model.dart';
import '../login/refresh_token_provider.dart';

class GetRoomOccupancyProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  RoomOccupancyResponse? _roomOccupancyResponse;
  DateTime? _lastFetchedAt;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  RoomOccupancyResponse? get roomOccupancyResponse => _roomOccupancyResponse;
  DateTime? get lastFetchedAt => _lastFetchedAt;

  /// Fetch room occupancy data from server.
  Future<bool> fetchRoomOccupancy() async {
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
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Dashboard/GetPropertyDetails");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final Map<String, dynamic> dataMap = (body is Map<String, dynamic> && body['data'] != null)
            ? (body['data'] as Map<String, dynamic>)
            : (body is Map<String, dynamic> ? body : {});

        final jsonForModel = dataMap.isNotEmpty ? dataMap : (body as Map<String, dynamic>);

        _roomOccupancyResponse = RoomOccupancyResponse.fromJson(jsonForModel);
        _lastFetchedAt = DateTime.now();
        return true;
      } else {
        _errorMessage = (body is Map<String, dynamic>) ? (body['message'] ?? "Failed to fetch room occupancy.") : "Failed to fetch room occupancy.";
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

  /// Clear cached data
  void clearData() {
    _roomOccupancyResponse = null;
    _errorMessage = null;
    _lastFetchedAt = null;
    notifyListeners();
  }

  /// Whether we currently have valid data loaded
  bool hasData() {
    return _roomOccupancyResponse != null;
  }

  /// Total rooms summed from roomTypeStatusCountDtos
  int get totalRooms {
    if (_roomOccupancyResponse == null) return 0;
    return _roomOccupancyResponse!.roomTypeStatusCountDtos.fold(0, (sum, item) => sum + item.count);
  }

  /// Returns count for a given roomStatus (e.g. "Clean ")
  int getCountByStatus(String status) {
    if (_roomOccupancyResponse == null) return 0;
    return _roomOccupancyResponse!.roomOccupancyDistributions
        .where((d) => d.roomStatus.trim().toLowerCase() == status.trim().toLowerCase())
        .fold(0, (sum, d) => sum + d.count);
  }

  /// Returns percentage for a given roomStatus (falls back to computed value if percentage missing)
  double getPercentageByStatus(String status) {
    if (_roomOccupancyResponse == null) return 0.0;
    final match = _roomOccupancyResponse!.roomOccupancyDistributions.firstWhere(
          (d) => d.roomStatus.trim().toLowerCase() == status.trim().toLowerCase(),
      orElse: () => RoomOccupancyDistribution(roomStatus: status, count: 0, percentage: 0.0),
    );
    if (match.percentage > 0) return match.percentage;
    final total = totalRooms;
    if (total == 0) return 0.0;
    return (getCountByStatus(status) / total) * 100;
  }

  /// Get count for a specific room type name (e.g. "Deluxe Room")
  int getCountByRoomTypeName(String roomTypeName) {
    if (_roomOccupancyResponse == null) return 0;
    final match = _roomOccupancyResponse!.roomTypeStatusCountDtos.firstWhere(
          (t) => t.roomTypeName.trim().toLowerCase() == roomTypeName.trim().toLowerCase(),
      orElse: () => RoomTypeStatusCountDto(roomTypeName: roomTypeName, roomStatus: '', count: 0),
    );
    return match.count;
  }

  /// Get all distinct room statuses (trimmed)
  List<String> get roomStatuses {
    if (_roomOccupancyResponse == null) return [];
    return _roomOccupancyResponse!.roomOccupancyDistributions
        .map((d) => d.roomStatus.trim())
        .toSet()
        .toList();
  }

  /// Convenience: get list of room types with their counts
  List<RoomTypeStatusCountDto> get roomTypeCounts {
    return _roomOccupancyResponse?.roomTypeStatusCountDtos ?? [];
  }

  // ========== NEW METHODS FOR ROOM TYPE BREAKDOWN CHART ==========

  /// Get room type breakdown data for the chart
  List<Map<String, dynamic>> getRoomTypeBreakdownData() {
    if (_roomOccupancyResponse == null) return [];

    // Group roomTypeStatusCountDtos by roomTypeName
    final Map<String, List<RoomTypeStatusCountDto>> groupedByRoomType = {};

    for (final dto in _roomOccupancyResponse!.roomTypeStatusCountDtos) {
      if (!groupedByRoomType.containsKey(dto.roomTypeName)) {
        groupedByRoomType[dto.roomTypeName] = [];
      }
      groupedByRoomType[dto.roomTypeName]!.add(dto);
    }

    final List<Map<String, dynamic>> result = [];

    for (final roomType in groupedByRoomType.keys) {
      final Map<String, dynamic> roomTypeData = {'type': roomType};

      // Sum counts for each status in this room type
      final statusCounts = <String, int>{};
      for (final dto in groupedByRoomType[roomType]!) {
        final statusKey = _normalizeStatusKey(dto.roomStatus);
        statusCounts[statusKey] = (statusCounts[statusKey] ?? 0) + dto.count;
      }

      // Add to roomTypeData
      for (final status in statusCounts.keys) {
        roomTypeData[status] = statusCounts[status]!.toDouble();
      }

      result.add(roomTypeData);
    }

    return result;
  }

  /// Get the maximum value for Y-axis scaling
  double getMaxYValue() {
    final data = getRoomTypeBreakdownData();
    if (data.isEmpty) return 100.0;

    double maxValue = 0.0;
    for (final item in data) {
      for (final key in item.keys) {
        if (key != 'type' && item[key] is double) {
          maxValue = maxValue > item[key] ? maxValue : item[key];
        }
      }
    }

    // Add some padding to the max value and round up to nearest 10
    return (maxValue * 1.1).ceilToDouble();
  }

  /// Get available statuses for legend from roomTypeStatusCountDtos
  List<String> getAvailableStatuses() {
    if (_roomOccupancyResponse == null) return [];

    return _roomOccupancyResponse!.roomTypeStatusCountDtos
        .map((dto) => dto.roomStatus.trim())
        .toSet()
        .toList();
  }

  /// Get total count for a specific room type and status
  int getRoomTypeStatusCount(String roomTypeName, String roomStatus) {
    if (_roomOccupancyResponse == null) return 0;

    return _roomOccupancyResponse!.roomTypeStatusCountDtos
        .where((dto) =>
    dto.roomTypeName.trim().toLowerCase() == roomTypeName.trim().toLowerCase() &&
        dto.roomStatus.trim().toLowerCase() == roomStatus.trim().toLowerCase())
        .fold(0, (sum, dto) => sum + dto.count);
  }

  /// Get all distinct room type names
  List<String> get roomTypeNames {
    if (_roomOccupancyResponse == null) return [];

    return _roomOccupancyResponse!.roomTypeStatusCountDtos
        .map((dto) => dto.roomTypeName.trim())
        .toSet()
        .toList();
  }

  /// Helper method to normalize status keys for consistent mapping
  String _normalizeStatusKey(String status) {
    return status.trim().toLowerCase().replaceAll(' ', '_').replaceAll('&', 'and');
  }

  /// Calculate appropriate interval for Y-axis grid lines
  double _calculateInterval(double maxY) {
    if (maxY <= 10) return 2;
    if (maxY <= 20) return 5;
    if (maxY <= 50) return 10;
    if (maxY <= 100) return 20;
    if (maxY <= 200) return 50;
    return 100;
  }

  /// Refresh data
  Future<void> refreshData() async {
    await fetchRoomOccupancy();
  }

  /// Check if data is stale (older than 5 minutes)
  bool get isDataStale {
    if (_lastFetchedAt == null) return true;
    return DateTime.now().difference(_lastFetchedAt!).inMinutes > 5;
  }

  /// Force refresh if data is stale
  Future<void> fetchIfStale() async {
    if (!hasData() || isDataStale) {
      await fetchRoomOccupancy();
    }
  }
}