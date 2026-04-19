import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/branch/branch_list_request_model.dart';
import '../../models/branch/branch_list_response_model.dart';
import '../login/refresh_token_provider.dart';


class BranchListProvider with ChangeNotifier {
  List<BranchItem> _activeBranches = [];
  List<BranchItem> _inactiveBranches = [];
  List<BranchItem> _allStatusBranches = [];

  Pagination? _activePagination;
  Pagination? _inactivePagination;
  Pagination? _allStatusPagination;

  int _activePage = 1;
  int _inactivePage = 1;
  int _allStatusPage = 1;

  bool _isActiveLoading = false;
  bool _isInactiveLoading = false;
  bool _isAllStatusLoading = false;

  String? _errorMessage;

  String? _activeOrderBy, _activeOrder;
  String? _inactiveOrderBy, _inactiveOrder;
  String? _allStatusOrderBy, _allStatusOrder;

  List<BranchItem> get activeBranches => _activeBranches;
  List<BranchItem> get inactiveBranches => _inactiveBranches;
  List<BranchItem> get allStatusBranches => _allStatusBranches;

  bool get isActiveLoading => _isActiveLoading;
  bool get isInactiveLoading => _isInactiveLoading;
  bool get isAllStatusLoading => _isAllStatusLoading;
  String? get errorMessage => _errorMessage;

  bool get hasMoreActive =>
      _activePagination != null && _activePage <= (_activePagination?.totalPages ?? 0);
  bool get hasMoreInactive =>
      _inactivePagination != null && _inactivePage <= (_inactivePagination?.totalPages ?? 0);
  bool get hasMoreAllStatus =>
      _allStatusPagination != null && _allStatusPage <= (_allStatusPagination?.totalPages ?? 0);

  void setActiveSorting({required String orderBy, required String order}) {
    _activeOrderBy = orderBy;
    _activeOrder = order;
    notifyListeners();
  }

  void setInactiveSorting({required String orderBy, required String order}) {
    _inactiveOrderBy = orderBy;
    _inactiveOrder = order;
    notifyListeners();
  }

  void setAllStatusSorting({required String orderBy, required String order}) {
    _allStatusOrderBy = orderBy;
    _allStatusOrder = order;
    notifyListeners();
  }

  Future<bool> fetchBranchList({
    required String statusType,
    bool loadMore = false,
    int? countryId,
    int? stateId,
    int? cityId,
    int? organizationId,
    String? searchTerm,
    String? fromDate,
    String? toDate,
  }) async {

    final tokenService = TokenService();
    final isTokenValid = await tokenService.ensureValidAccessToken();
    if (!isTokenValid) {
      _errorMessage = "Invalid or expired token.";
      notifyListeners();
      return false;
    }

    final accessToken = await tokenService.storage.read(key: 'access_token');

    if ((statusType == "active" && _isActiveLoading) ||
        (statusType == "inactive" && _isInactiveLoading) ||
        (statusType == "all" && _isAllStatusLoading)) {
      return false;
    }

    if (!loadMore) {
      switch (statusType.toLowerCase()) {
        case "active":
          _activeBranches.clear();
          _activePage = 1;
          _activePagination = null;
          break;
        case "inactive":
          _inactiveBranches.clear();
          _inactivePage = 1;
          _inactivePagination = null;
          break;
        case "all":
          _allStatusBranches.clear();
          _allStatusPage = 1;
          _allStatusPagination = null;
          break;
      }
    }

    switch (statusType) {
      case "active":
        _isActiveLoading = true;
        break;
      case "inactive":
        _isInactiveLoading = true;
        break;
      case "all":
        _isAllStatusLoading = true;
        break;
    }

    _errorMessage = null;
    notifyListeners();

    try {
      final request = BranchRequest(
        page: statusType == "active"
            ? _activePage
            : statusType == "inactive"
            ? _inactivePage
            : _allStatusPage,
        limit: 70,
        branchFilter: BranchFilter(
          status: statusType == "all"
              ? null
              : (statusType == "active" ? true : false),
          cityId: cityId,
          stateId: stateId,
          countryId: countryId,
          organizationId: organizationId,
          searchTerm: searchTerm,
          fromDate: fromDate,
          toDate: toDate,
          orderBy: statusType == "active"
              ? _activeOrderBy
              : statusType == "inactive"
              ? _inactiveOrderBy
              : _allStatusOrderBy,
          order: statusType == "active"
              ? _activeOrder
              : statusType == "inactive"
              ? _inactiveOrder
              : _allStatusOrder,
          getAll: false,
        ),
      );
print('The filter json is ${request.toJson()}');
      final url = Uri.parse("${BaseUrl.apiUrl}Branch/GetAllBranchesWithPagination");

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
        final data = responseBody['data'];
        final result = BranchResponse.fromJson(data);

        List<BranchItem> fetched = result.branches;

        if (statusType == "active") {
          _activeBranches.addAll(fetched.where((b) => b.branchIsActive == true));
          _activePagination = result.pagination;
          _activePage++;
        } else if (statusType == "inactive") {
          _inactiveBranches.addAll(fetched.where((b) => b.branchIsActive == false));
          _inactivePagination = result.pagination;
          _inactivePage++;
        } else {
          _allStatusBranches.addAll(fetched);
          _allStatusPagination = result.pagination;
          _allStatusPage++;
        }

        notifyListeners();
        return true;
      } else {
        _errorMessage = responseBody['message'] ?? "Failed to fetch branches.";
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
      return false;
    } finally {
      _isActiveLoading = false;
      _isInactiveLoading = false;
      _isAllStatusLoading = false;
      notifyListeners();
    }
  }
}
