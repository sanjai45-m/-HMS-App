import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/department/getall_department_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class GetAllDepartmentsProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<Department> _departments = [];
  PaginationResponse? _pagination;

  int _currentPage = 1;
  int _limit = 10;
  String _searchQuery = '';
  bool? _statusFilter;
  int? _departmentFilter;
  int? _branchFilter;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Department> get departments => _departments;
  PaginationResponse? get pagination => _pagination;
  int get currentPage => _currentPage;
  int get limit => _limit;
  String get searchQuery => _searchQuery;

  String? _orderBy;
  String? _order;

  String? get orderBy => _orderBy;
  String? get order => _order;
  int? _branchId;

  int? get branchId => _branchId;

  void setBranchId(int? id) {
    _branchId = id;
    _currentPage = 1;
    notifyListeners();
  }

  void setSort(String orderBy, String order) {
    _orderBy = orderBy;
    _order = order;
    notifyListeners();
  }

  void clearSort() {
    _orderBy = null;
    _order = null;
    notifyListeners();
  }


  // Add this method to the GetAllDepartmentsProvider class
  Future<List<Department>> fetchAllDepartmentsForDropdown() async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        return [];
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');
      final url = Uri.parse("${BaseUrl.apiUrl}Department/GetAllDepartmentWithPagination");

      final request = DepartmentRequest(
        pagination: PaginationRequest(
          page: 1,
          limit: 1000,
        ),
        filter: DepartmentFilter(
          getAll: true,
        ),
      );

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final departmentResponse = DepartmentResponse.fromJson(body);
        return departmentResponse.data.departments;
      }
      return [];
    } catch (e) {
      return [];
    }
  }


  Future<bool> fetchDepartments({
    int? page,
    int? limit,
    String? search,
    bool? status,
    int? departmentId,
    int? branchId,
    String? fromDate,
    String? toDate,
    String? selectedorderBy,
    String? selectedorder,
    bool getAll = false,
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

      _isLoading = true;
      _errorMessage = null;

      if (page != null) _currentPage = page;
      if (limit != null) _limit = limit;
      if (search != null) _searchQuery = search;
      if (status != null) _statusFilter = status;
      if (departmentId != null) _departmentFilter = departmentId;
      if (branchId != null) _branchFilter = branchId;

      int? finalBranchId = _branchFilter ?? _branchId;
      if (context != null) {
        try {
          final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
            context,
            listen: false,
          );
          if (selectedBranchProvider.hasSelectedBranch) {
            final parsed = int.tryParse(selectedBranchProvider.selectedBranchId ?? '');
            if (parsed != null) {
              finalBranchId = parsed;
            }
          }
        } catch (e) {}
      }
      _branchFilter = finalBranchId;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Department/GetAllDepartmentWithPagination");

      final request = DepartmentRequest(
        pagination: PaginationRequest(
          page: _currentPage,
          limit: getAll ? 1000 : _limit,
        ),
        filter: DepartmentFilter(
          departmentId: _departmentFilter,
          branchId: _branchFilter,
          status: _statusFilter,
          searchTerm: _searchQuery.isNotEmpty ? _searchQuery : null,
          fromDate: fromDate,
          toDate: toDate,
          orderBy: _orderBy ?? selectedorderBy ,
          order: _order ?? selectedorder,
          getAll: getAll,
        ),
      );

      print('The department filter is ${request.toJson()}');
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final departmentResponse = DepartmentResponse.fromJson(body);

        _departments = departmentResponse.data.departments;
        _pagination = departmentResponse.data.paginationResponse;

        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch departments.";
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

  Future<bool> fetchAllDepartments() async {
    return await fetchDepartments(getAll: true);
  }

  Future<bool> loadNextPage({BuildContext? context}) async {
    if (_pagination == null || _currentPage >= _pagination!.totalPages) {
      return false;
    }
    return await fetchDepartments(page: _currentPage + 1, context: context);
  }

  Future<bool> searchDepartments(String query, {BuildContext? context}) async {
    _searchQuery = query;
    return await fetchDepartments(page: 1, context: context);
  }

  Future<bool> refreshDepartments({BuildContext? context}) async {
    return await fetchDepartments(page: 1, context: context);
  }

  Future<bool> applyStatusFilter(bool? status, {BuildContext? context}) async {
    _statusFilter = status;
    return await fetchDepartments(page: 1, context: context);
  }

  Future<bool> applyDepartmentFilter(int? departmentId, {BuildContext? context}) async {
    _departmentFilter = departmentId;
    return await fetchDepartments(page: 1, context: context);
  }

  Future<bool> applyBranchFilter(int? branchId, {BuildContext? context}) async {
    _branchFilter = branchId;
    return await fetchDepartments(page: 1, context: context);
  }

  Future<bool> applyDateFilter(String? fromDate, String? toDate) async {
    return await fetchDepartments(fromDate: fromDate, toDate: toDate, page: 1);
  }

  Future<bool> applySorting(String orderBy, String order) async {
    _orderBy = orderBy;
    _order = order;
    return await fetchDepartments(page: 1);
  }

  Future<bool> clearFilters() async {
    _searchQuery = '';
    _departmentFilter = null;
    _branchFilter = null;
    _statusFilter = null;
    _orderBy = null;
    _order = null;
    return await fetchDepartments(page: 1);
  }

  void clearData() {
    _departments = [];
    _pagination = null;
    _errorMessage = null;
    _currentPage = 1;
    _searchQuery = '';
    _departmentFilter = null;
    _branchFilter = null;
    _statusFilter = null;
    _orderBy = null;
    _order = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Map<String, List<Department>> getDepartmentsGroupedByDate() {
    final Map<String, List<Department>> grouped = {};

    final sortedDepartments = List<Department>.from(_departments);


    for (final department in sortedDepartments) {
      String dateKey = "";
      String? rawDate = department.updatedDate !=null? department.updatedDate : department.createdDate;
      if (rawDate != null && rawDate.isNotEmpty) {
        try {
          final date = DateTime.parse(rawDate);
          dateKey = "${date.day} ${_getMonthName(date.month)} ${date.year}";
        } catch (e) {
          dateKey = department.createdDate!;
        }
      }

      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(department);
    }

    final sortedKeys = grouped.keys.toList();
    final sortedMap = <String, List<Department>>{};
    for (final key in sortedKeys) {
      sortedMap[key] = grouped[key]!;
    }

    return sortedMap;
  }

  String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }

  DateTime _parseDateKey(String dateKey) {
    final parts = dateKey.split(' ');
    if (parts.length == 3) {
      const monthNames = {
        'Jan': 1, 'Feb': 2, 'Mar': 3, 'Apr': 4, 'May': 5, 'Jun': 6,
        'Jul': 7, 'Aug': 8, 'Sep': 9, 'Oct': 10, 'Nov': 11, 'Dec': 12
      };
      final day = int.tryParse(parts[0]) ?? 1;
      final month = monthNames[parts[1]] ?? 1;
      final year = int.tryParse(parts[2]) ?? DateTime.now().year;
      return DateTime(year, month, day);
    }
    return DateTime.now();
  }
}