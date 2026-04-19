// providers/room/room_provider.dart

import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/room/room_request_model.dart';
import '../../models/room/room_response_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class RoomProvider with ChangeNotifier {
  List<RoomModel> _roomList = [];
  RoomPagination? _pagination;

  int _page = 1;
  bool _isLoading = false;

  String? _orderBy;
  String? _order;
  String? _searchTerm;
  int? _selectedRoomTypeId;
  bool? _selectedStatus;

  String? _errorMessage;

  List<String> _availableRoomTypes = ["All Types"];
  List<String> get availableRoomTypes => _availableRoomTypes;

  Map<String, int> _roomTypeNameToIdMap = {};
  Map<String, int> get roomTypeNameToIdMap => _roomTypeNameToIdMap;

  List<RoomModel> get roomList => _roomList;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get orderBy => _orderBy;
  String? get order => _order;
  String? get searchTerm => _searchTerm;

  bool get hasMore => _pagination != null && _page <= (_pagination?.totalPages ?? 0);

  void setSorting({required String orderBy, required String order}) {
    _orderBy = orderBy;
    _order = order;
    notifyListeners();
  }

  void setSearchTerm(String term) {
    _searchTerm = term.isNotEmpty ? term : null;
    notifyListeners();
  }

  void setRoomTypeFilter(int? roomTypeId) {
    _selectedRoomTypeId = roomTypeId;
    notifyListeners();
  }
  void setStatusFilter(bool? status) {
    _selectedStatus = status;
    notifyListeners();
  }


  void reset() {
    _roomList.clear();
    _pagination = null;
    _page = 1;
    _orderBy = null;
    _order = null;
    _searchTerm = null;
    _selectedRoomTypeId = null;
    _selectedStatus = null;
    _errorMessage = null;
    notifyListeners();
  }

  void _extractRoomTypes() {
    final Set<String> uniqueTypes = <String>{};
    uniqueTypes.add("All Types");

    final Map<String, int> typeMap = {"All Types": 0};

    for (final room in _roomList) {
      final typeName = room.roomTypeDetails.roomTypeName.trim();
      final typeId = room.roomTypeDetails.roomTypeId;

      if (typeName.isNotEmpty) {
        uniqueTypes.add(typeName);
        if (!typeMap.containsKey(typeName)) {
          typeMap[typeName] = typeId;
        }
      }
    }
    _availableRoomTypes = uniqueTypes.toList();
    _roomTypeNameToIdMap = typeMap;
  }

  Future<bool> fetchRooms({bool loadMore = false, bool? getAll = false, BuildContext? context,}) async {
    if (_isLoading) return false;

    if (!loadMore) {
      _roomList.clear();
      _page = 1;
      _pagination = null;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();
      if (!isTokenValid) {
        _errorMessage = "Invalid or expired token.";
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');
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
      final request = RoomRequestModel(
        pagination: Pagination(page: _page, limit: 10),
        filter: RoomFilter(
          roomId: null,
          branchId: finalBranchId,
          roomTypeId: _selectedRoomTypeId,
          status: _selectedStatus,
          searchTerm: _searchTerm,
          fromDate: null,
          toDate: null,
          orderBy: _orderBy,
          order: _order,
          getAll: getAll,
        ),
      );

      final url = Uri.parse(
        "${BaseUrl.apiUrl}Room/GetAllRoomsWithDetailsWithPagination",
      );

      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
        body: json.encode(request.toJson()),
      );

      final responseBody = json.decode(response.body);
      if (response.statusCode == 200) {
        final roomResponse = RoomResponse.fromJson(responseBody);

        _pagination = roomResponse.pagination;
        _roomList.addAll(roomResponse.rooms);
        _page++;

        _extractRoomTypes();
        notifyListeners();
        return true;
      } else {
        _errorMessage = responseBody['message'] ?? "Failed to fetch rooms.";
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

  Future<bool> refreshRooms() async {
    reset();
    return await fetchRooms();
  }

  RoomModel? getRoomById(int roomId) {
    try {
      return _roomList.firstWhere((room) => room.roomId == roomId);
    } catch (e) {
      return null;
    }
  }

  int? getRoomTypeIdByName(String typeName) {
    return _roomTypeNameToIdMap[typeName];
  }

  String? getRoomTypeNameById(int typeId) {
    return _roomTypeNameToIdMap.entries.firstWhere(
          (entry) => entry.value == typeId,
          orElse: () => MapEntry("Unknown", 0),
        ).key;
  }

  List<RoomModel> getRoomsByStatus(bool status) {
    return _roomList.where((room) => room.roomStatus == status).toList();
  }

  List<RoomModel> getRoomsByType(int roomTypeId) {
    return _roomList
        .where((room) => room.roomTypeDetails.roomTypeId == roomTypeId).toList();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
