import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/employee/getall_employee_details_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class GetAllEmployeesProvider with ChangeNotifier {
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  List<EmployeeModel> _employees = [];
  PaginationInfo? _pagination;
  EmployeeFilter _currentFilter = EmployeeFilter();
  PaginationRequest _currentPagination = PaginationRequest();

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;
  List<EmployeeModel> get employees => _employees;
  PaginationInfo? get pagination => _pagination;
  EmployeeFilter get currentFilter => _currentFilter;
  PaginationRequest get currentPagination => _currentPagination;

  String get orderBy => _currentFilter.orderBy ?? 'employeeId';
  String get order => _currentFilter.order ?? 'desc';
  int? _branchId;

  int? get branchId => _branchId;

  void setBranchId(int? id) {
    _branchId = id;
    notifyListeners();
  }

  Future<bool> applySorting(String orderBy, String order) async {
    _employees = [];
    _pagination = null;
    notifyListeners();

    return await fetchAllEmployees(
      filter: EmployeeFilter(
        orderBy: orderBy,
        order: order,
        searchTerm: _currentFilter.searchTerm,
        getAll: _currentFilter.getAll,
        fromDate: _currentFilter.fromDate,
        toDate: _currentFilter.toDate,
        status: _currentFilter.status,
        departmentId: _currentFilter.departmentId,
      ),
      pagination: PaginationRequest(
        pageNumber: 1,
        pageSize: _currentPagination.pageSize,
        searchTerm: _currentFilter.searchTerm,
        fromDate: _currentFilter.fromDate,
        toDate: _currentFilter.toDate,
        orderBy: orderBy,
        order: order,
        getAll: _currentFilter.getAll,
      ),
    );
  }

  Future<bool> clearSort() async {
    _employees = [];
    _pagination = null;
    notifyListeners();

    return await fetchAllEmployees(
      filter: EmployeeFilter(
        searchTerm: _currentFilter.searchTerm,
        getAll: _currentFilter.getAll,
        fromDate: _currentFilter.fromDate,
        toDate: _currentFilter.toDate,
        status: _currentFilter.status,
        departmentId: _currentFilter.departmentId,
        orderBy: null,
        order: null,
      ),
      pagination: PaginationRequest(
        pageNumber: 1,
        pageSize: _currentPagination.pageSize,
        searchTerm: _currentFilter.searchTerm,
        fromDate: _currentFilter.fromDate,
        toDate: _currentFilter.toDate,
        getAll: _currentFilter.getAll,
        orderBy: null,
        order: null,
      ),
    );
  }

  Future<bool> fetchAllEmployees({
    EmployeeFilter? filter,
    PaginationRequest? pagination,
    bool loadMore = false,
    BuildContext? context,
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

      if (loadMore) {
        _isLoadingMore = true;
      } else {
        _isLoading = true;
        _errorMessage = null;
      }
      notifyListeners();

      if (filter != null) {
        _currentFilter = filter;
      }
      if (pagination != null) {
        _currentPagination = pagination;
      }

      int? finalBranchId = _currentFilter.branchId ?? _branchId;
      if (context != null) {
        final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
          context,
          listen: false,
        );
        if (selectedBranchProvider.hasSelectedBranch) {
          finalBranchId =
              int.tryParse(selectedBranchProvider.selectedBranchId ?? '');
        }
      }

      _currentFilter = EmployeeFilter(
        status: _currentFilter.status,
        departmentId: _currentFilter.departmentId,
        branchId: finalBranchId,
        searchTerm: _currentFilter.searchTerm,
        fromDate: _currentFilter.fromDate,
        toDate: _currentFilter.toDate,
        orderBy: _currentFilter.orderBy,
        order: _currentFilter.order,
        getAll: _currentFilter.getAll,
      );

      final url = Uri.parse(
          "${BaseUrl.apiUrl}Employee/GetAllEmployeeDetailsWithPagination");
      final requestBody = {
        "pagination": _currentPagination.toJson(),
        "employeefilter": _currentFilter.toJson(),
      };

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(requestBody),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        if (body is Map<String, dynamic> && body.containsKey('data')) {
          final employeeResponse = EmployeeListResponse.fromJson(body);
          _updateEmployeeList(employeeResponse.data, loadMore);
        } else if (body is Map<String, dynamic> &&
            (body.containsKey('employees') || body.containsKey('pagination'))) {
          final employeeData = EmployeeData.fromJson(body);
          _updateEmployeeList(employeeData, loadMore);
        } else if (body is List) {
          final employees = body.map((e) => EmployeeModel.fromJson(e)).toList();
          _employees = loadMore ? [..._employees, ...employees] : employees;
          _pagination = PaginationInfo(
            pageNumber: _currentPagination.pageNumber,
            pageSize: _currentPagination.pageSize,
            totalCount: employees.length,
            totalPages: 1,
            hasPrevious: false,
            hasNext: false,
          );
        } else {
          throw Exception('Unexpected response format');
        }

        return true;
      } else {
        _errorMessage =
            body['message'] ?? "Failed to fetch employees. HTTP ${response.statusCode}";
        if (!loadMore) {
          _employees = [];
          _pagination = null;
        }
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      if (!loadMore) {
        _employees = [];
        _pagination = null;
      }
      return false;
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  void _updateEmployeeList(EmployeeData employeeData, bool loadMore) {
    if (loadMore) {
      _employees.addAll(employeeData.employees);
    } else {
      _employees = employeeData.employees;
    }
    _pagination = employeeData.pagination;
  }

  Future<bool> loadMoreEmployees() async {
    if (_isLoadingMore || _pagination == null || !_pagination!.hasNext)
      return false;

    final currentPage = _pagination!.pageNumber;

    return await fetchAllEmployees(
      pagination: PaginationRequest(
        pageNumber: currentPage + 1,
        pageSize: _currentPagination.pageSize,
        searchTerm: _currentFilter.searchTerm,
        fromDate: _currentFilter.fromDate,
        toDate: _currentFilter.toDate,
        orderBy: _currentFilter.orderBy,
        order: _currentFilter.order,
        getAll: _currentFilter.getAll,
      ),
      loadMore: true,
    );
  }

  Future<bool> searchEmployees(String searchTerm) async {
    return await fetchAllEmployees(
      filter: EmployeeFilter(
        searchTerm: searchTerm,
        getAll: _currentFilter.getAll,
        fromDate: _currentFilter.fromDate,
        toDate: _currentFilter.toDate,
        status: _currentFilter.status,
        departmentId: _currentFilter.departmentId,
        orderBy: _currentFilter.orderBy,
        order: _currentFilter.order,
      ),
      pagination: PaginationRequest(
        pageNumber: 1,
        pageSize: _currentPagination.pageSize,
        searchTerm: searchTerm,
        fromDate: _currentFilter.fromDate,
        toDate: _currentFilter.toDate,
        orderBy: _currentFilter.orderBy,
        order: _currentFilter.order,
        getAll: _currentFilter.getAll,
      ),
    );
  }

  Map<String, String?> get currentSort {
    return {'orderBy': _currentFilter.orderBy, 'order': _currentFilter.order};
  }

  void clearData() {
    _employees = [];
    _pagination = null;
    _errorMessage = null;
    _currentFilter = EmployeeFilter();
    _currentPagination = PaginationRequest();
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}