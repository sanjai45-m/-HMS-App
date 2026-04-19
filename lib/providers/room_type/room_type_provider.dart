import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../models/room_type/room_type_request_models.dart';
import '../../models/room_type/room_type_response_models.dart';
import '../../views/room_type/room_type_ui.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class RoomTypeWithPaginationProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<RoomType> _roomTypes = [];
  int _page = 1;
  int _limit = 10;
  int _total = 0;
  int _totalPages = 0;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<RoomType> get roomTypes => _roomTypes;
  int get page => _page;
  int get limit => _limit;
  int get total => _total;
  int get totalPages => _totalPages;

  void setPage(int newPage) => _page = newPage;
  void setLimit(int newLimit) => _limit = newLimit;

  bool _hasMore = true;
  bool get hasMore => _hasMore;

  Future<bool> fetchAllRoomTypes({
    BuildContext? context,
    int? roomTypeId,
    int? branchId,
    bool? status,
    String searchTerm = '',
    String? orderBy,
    String? order,
    bool getAll = false,
    bool loadMore = false,
  }) async {
    print('--- Starting fetchAllRoomTypes ---');
    try {
      if (loadMore && (!_hasMore || _isLoading)) {
        return false;
      }

      if (!loadMore) {
        _page = 1;
        _hasMore = true;
      }

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      if (!loadMore) {
        _errorMessage = null;
      }
      notifyListeners();

      final url = Uri.parse(
        "${BaseUrl.apiUrl}RoomType/GetAllRoomTypeWithPagination",
      );

      int? finalBranchId = branchId;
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

      final request = GetAllRoomTypeRequest(
        pagination: PaginationRequest(
          page: _page,
          limit: _limit,
          searchTerm: searchTerm,
          orderBy: orderBy,
          order: order,
          getAll: getAll,
        ),
        filter: RoomTypeFilter(
          roomTypeId: roomTypeId,
          branchId: finalBranchId,
          status: status,
          searchTerm: searchTerm,
          orderBy: orderBy,
          order: order,
          getAll: getAll,
        ),
      );

      final requestBody = json.encode(request.toJson());
      print('Request Body: $requestBody');

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final responseModel = GetAllRoomTypeResponse.fromJson(body);

        if (loadMore) {
          _roomTypes.addAll(responseModel.roomTypes);
        } else {
          _roomTypes = responseModel.roomTypes;
        }

        _total = responseModel.pagination.total;
        _totalPages = responseModel.pagination.totalPages;

        _hasMore = _page < _totalPages;

        if (responseModel.roomTypes.isNotEmpty) {
          _page++;
        }

        _debugPrintRoomTypeImages();
        return true;
      } else {
        final body = json.decode(response.body);
        _errorMessage =
            body['message'] ??
            "Failed to fetch room types. Status: ${response.statusCode}";
        return false;
      }
    } catch (e, stackTrace) {
      print('Exception in fetchAllRoomTypes: $e');
      print('Stack trace: $stackTrace');
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
      print('--- Finished fetchAllRoomTypes ---');
    }
  }

  Future<void> fetchRoomTypesForFilter(BuildContext context) async {
    await fetchAllRoomTypes(context: context, getAll: true, loadMore: false);
  }

  Future<bool> searchRoomTypes({
    BuildContext? context,
    required String searchTerm,
    bool? status,
    String? orderBy,
    String? order,
  }) async {
    print('--- Starting searchRoomTypes ---');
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

      final url = Uri.parse(
        "${BaseUrl.apiUrl}RoomType/GetAllRoomTypeWithPagination",
      );

      int? finalBranchId;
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

      final request = GetAllRoomTypeRequest(
        pagination: PaginationRequest(
          page: 1,
          limit: _limit,
          searchTerm: searchTerm,
          orderBy: orderBy,
          order: order,
          getAll: false,
        ),
        filter: RoomTypeFilter(
          branchId: finalBranchId,
          status: status,
          searchTerm: searchTerm,
          orderBy: orderBy,
          order: order,
          getAll: false,
        ),
      );

      final requestBody = json.encode(request.toJson());
      print('Request Body: $requestBody');

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final responseModel = GetAllRoomTypeResponse.fromJson(body);

        _roomTypes = responseModel.roomTypes;
        _total = responseModel.pagination.total;
        _totalPages = responseModel.pagination.totalPages;
        _page = 2;
        _hasMore = _page <= _totalPages;

        return true;
      } else {
        final body = json.decode(response.body);
        _errorMessage =
            body['message'] ??
            "Failed to search room types. Status: ${response.statusCode}";
        return false;
      }
    } catch (e, stackTrace) {
      print('Exception in searchRoomTypes: $e');
      print('Stack trace: $stackTrace');
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
      print('--- Finished searchRoomTypes ---');
    }
  }

  void resetPagination() {
    _page = 1;
    _hasMore = true;
    _roomTypes.clear();
    notifyListeners();
  }

  void _debugPrintRoomTypeImages() {
    print('\n📸 === ROOM TYPE IMAGES DEBUG === 📸');
    print('Total room types: ${_roomTypes.length}');

    for (int i = 0; i < _roomTypes.length; i++) {
      final roomType = _roomTypes[i];
      print(
        '\n🏨 Room Type ${i + 1}: ${roomType.roomTypeName} (ID: ${roomType.roomTypeId})',
      );
      print('   Images count: ${roomType.images.length}');

      if (roomType.images.isEmpty) {
        print('   ❌ NO IMAGES FOUND');
      } else {
        for (int j = 0; j < roomType.images.length; j++) {
          final image = roomType.images[j];
          print('   📷 Image ${j + 1}:');
          print('      Path: "${image.imagePath}"');
          print('      Is Primary: ${image.isPrimary}');
          print('      Full URL: ${BaseUrl.imageUrl}/${image.imagePath}');
        }
      }

      if (roomType.roomTypeAmenity.isNotEmpty) {
        print('   🛏️  Amenities with images:');
        for (final amenity in roomType.roomTypeAmenity) {
          if (amenity.imagePath.isNotEmpty) {
            print('      - ${amenity.amenityName}: ${amenity.imagePath}');
          }
        }
      }
    }
    print('=== END IMAGES DEBUG ===\n');
  }

  Future<bool> fetchAllRoomTypesWithContext({
    required BuildContext context,
    int? roomTypeId,
    bool? status,
    String searchTerm = '',
    String? orderBy,
    String? order,
    bool getAll = false,
  }) {
    return fetchAllRoomTypes(
      context: context,
      roomTypeId: roomTypeId,
      status: status,
      searchTerm: searchTerm,
      orderBy: orderBy,
      order: order,
      getAll: getAll,
    );
  }

  void clearData() {
    _roomTypes = [];
    _errorMessage = null;
    _page = 1;
    _total = 0;
    _totalPages = 0;
    notifyListeners();
  }

  RoomTypeModel convertToRoomTypeModel(RoomType roomType) {
    return RoomTypeModel(
      id: roomType.roomTypeId,
      name: roomType.roomTypeName,
      status: roomType.status,
      price: roomType.totalAmount.toStringAsFixed(2),
      adults: roomType.adultCount,
      children: roomType.childCount,
      description: roomType.description,
      date: DateTime.tryParse(roomType.createdDate) ?? DateTime.now(),
      baseprice: roomType.basePrice,
    );
  }
}
