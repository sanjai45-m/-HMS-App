import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/employeetype/employee_type_list_model.dart';
import '../../models/employeetype/employee_type_request_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';


class EmployeeTypeProvider with ChangeNotifier {

  List<EmployeeTypeItem> _activeEmployeeTypes = [];
  List<EmployeeTypeItem> _inactiveEmployeeTypes = [];
  List<EmployeeTypeItem> _allStatusEmployeeTypes = [];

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

  List<EmployeeTypeItem> get activeEmployeeTypes => _activeEmployeeTypes;
  List<EmployeeTypeItem> get inactiveEmployeeTypes => _inactiveEmployeeTypes;
  List<EmployeeTypeItem> get allStatusEmployeeTypes => _allStatusEmployeeTypes;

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

  Future<bool> fetchEmployeeTypes({
    required String statusType,
    bool loadMore = false,
    int? branchId,
    String? searchTerm,
    String? fromDate,
    String? toDate,
    BuildContext? context
  }) async {
    final tokenService = TokenService();
    final isTokenValid = await tokenService.ensureValidAccessToken();
    if (!isTokenValid) {
      _errorMessage = "Invalid or expired token.";
      notifyListeners();
      return false;
    }

    final accessToken = await tokenService.storage.read(key: 'access_token');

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
    if ((statusType == "active" && _isActiveLoading) ||
        (statusType == "inactive" && _isInactiveLoading) ||
        (statusType == "all" && _isAllStatusLoading)) {
      return false;
    }

    if (!loadMore) {
      switch (statusType.toLowerCase().trim().replaceAll(',', '')) {
        case "active":
          _activeEmployeeTypes.clear();
          _activePage = 1;
          _activePagination = null;
          break;
        case "inactive":
          _inactiveEmployeeTypes.clear();
          _inactivePage = 1;
          _inactivePagination = null;
          break;
        case "all":
          _allStatusEmployeeTypes.clear();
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
      final request = EmployeeTypeRequest(
        page: statusType == "active"
            ? _activePage
            : statusType == "inactive"
            ? _inactivePage
            : _allStatusPage,
        limit: 70,
        filter: EmployeeTypeFilter(
          branchId: finalBranchId,
          status: statusType == "all"
              ? null
              : (statusType == "active" ? true : false),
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

      final url = Uri.parse("${BaseUrl.apiUrl}EmployeeType/GetAllEmployeeTypeWithPagination");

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
        final result = EmployeeTypeResponse.fromJson(data);

        List<EmployeeTypeItem> fetched = result.employees;

        if (statusType == "active") {
          _activeEmployeeTypes.addAll(fetched.where((e) => e.status == true));
          _activePagination = result.pagination;
          _activePage++;
        } else if (statusType == "inactive") {
          _inactiveEmployeeTypes.addAll(fetched.where((e) => e.status == false));
          _inactivePagination = result.pagination;
          _inactivePage++;
        } else {
          _allStatusEmployeeTypes.addAll(fetched);
          _allStatusPagination = result.pagination;
          _allStatusPage++;
        }

        notifyListeners();
        return true;
      } else {
        _errorMessage = responseBody['message'] ?? "Failed to fetch employee types.";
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

