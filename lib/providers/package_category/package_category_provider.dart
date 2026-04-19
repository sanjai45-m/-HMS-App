import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/package_category/package_category_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class PackageCategoryProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<PackageCategory> _packageCategories = [];
  Pagination? _pagination;
  int _currentPage = 1;
  int _limit = 10;
  String _searchQuery = '';
  bool? _statusFilter;
  int? _serviceCategoryId;
  int? _branchId;
  String? _fromDate;
  String? _toDate;

  String? _orderBy;
  String? _order;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<PackageCategory> get packageCategories => _packageCategories;
  Pagination? get pagination => _pagination;
  int get currentPage => _currentPage;
  int get limit => _limit;
  String? get orderBy => _orderBy;
  String? get order => _order;

  List<PackageCategoryModel> get packageCategoryModels {
    List<PackageCategoryModel> models = _packageCategories.map((pkgCategory) => pkgCategory.toPackageCategoryModel()).toList();

    // Only apply local sorting if NOT using backend sorting
    if (_orderBy == null || _order == null) {
      // Default sorting: newest first by createdDate
      models.sort((a, b) => b.createdDate.compareTo(a.createdDate));
    } else {
      // Apply local sorting only as fallback (backend should handle it)
      models.sort((a, b) {
        int comparison = 0;

        switch (_orderBy) {
          case 'packageCategoryName':
          case 'name':
          case 'packagecategoryname':
            comparison = a.name.toLowerCase().compareTo(b.name.toLowerCase());
            break;
          case 'createdDate':
          // Proper date comparison
            comparison = a.createdDate.compareTo(b.createdDate);
            break;
          default:
            comparison = 0;
        }
        return _order == 'desc' ? -comparison : comparison;
      });
    }

    return models;
  }

  void setSort(String orderBy, String order) {
    switch (orderBy) {
      case 'packageCategoryName':
        _orderBy = 'name';
        break;
      case 'createdDate':
        _orderBy = 'createdDate';
        break;
      default:
        _orderBy = orderBy;
    }
    _order = order;
    notifyListeners();
  }

  void clearSort() {
    _orderBy = null;
    _order = null;
    notifyListeners();
  }

  Future<bool> fetchPackageCategories({
    int? page,
    int? limit,
    String? search,
    bool? status,
    int? serviceCategoryId,
    int? branchId,
    String? fromDate,
    String? toDate,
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
      if (page != null) _currentPage = page;
      if (limit != null) _limit = limit;
      if (search != null) _searchQuery = search;
      if (status != null) _statusFilter = status;
      if (serviceCategoryId != null) _serviceCategoryId = serviceCategoryId;
      if (branchId != null) _branchId = finalBranchId;
      if (fromDate != null) _fromDate = fromDate;
      if (toDate != null) _toDate = toDate;

      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}PackageCategory/GetAllPackageCategoryWithPagination");

      final request = PackageCategoryRequest(
        pagination: PaginationRequest(
          page: _currentPage,
          limit: getAll ? 10 : _limit,
        ),
        filter: FilterRequest(
          serviceCategoryId: _serviceCategoryId,
          branchId: _branchId,
          status: _statusFilter,
          searchTerm: _searchQuery.isNotEmpty ? _searchQuery : null,
          fromDate: _fromDate,
          toDate: _toDate,
          orderBy: _orderBy,
          order: _order,
          getAll: getAll,
        ),
      );

      print('API Request: ${json.encode(request.toJson())}');
      print('Sorting parameters - orderBy: $_orderBy, order: $_order');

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
        final packageCategoryResponse = PackageCategoryResponse.fromJson(body);

        if (packageCategoryResponse.data != null) {
          _packageCategories = packageCategoryResponse.data!.packageCategory;
          _pagination = packageCategoryResponse.data!.pagination;

          // Debug: Print first few items to verify sorting
          if (_packageCategories.isNotEmpty) {
            print('First item after fetch: ${_packageCategories.first.packageCategoryName} - Created: ${_packageCategories.first.createdDate}');
            if (_packageCategories.length > 1) {
              print('Second item after fetch: ${_packageCategories[1].packageCategoryName} - Created: ${_packageCategories[1].createdDate}');
            }
          }
        } else {
          _packageCategories = [];
          _pagination = null;
        }
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch package categories.";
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

  Future<bool> filterByStatus(String statusFilter) async {
    switch (statusFilter) {
      case "Active":
        _statusFilter = true;
        break;
      case "Inactive":
        _statusFilter = false;
        break;
      case "All Status":
      default:
        _statusFilter = null;
        break;
    }
    return await fetchPackageCategories(page: 1);
  }

  Future<bool> fetchAllPackageCategories() async {
    return await fetchPackageCategories(getAll: true);
  }

  Future<bool> loadNextPage() async {
    if (_pagination == null || _currentPage >= _pagination!.totalPages) {
      return false;
    }

    return await fetchPackageCategories(page: _currentPage + 1);
  }

  Future<bool> searchPackageCategories(String query) async {
    _searchQuery = query;
    return await fetchPackageCategories(page: 1, search: _searchQuery);
  }

  Future<bool> refreshPackageCategories() async {
    _searchQuery = '';
    _statusFilter = null;
    _orderBy = null;
    _order = null;
    return await fetchPackageCategories(page: 1);
  }

  Future<bool> applySorting(String orderBy, String order) async {
    _statusFilter = null;
    _searchQuery = ''; // Clear search when applying sorting

    setSort(orderBy, order);

    return await fetchPackageCategories(page: 1);
  }

  void clearSorting() {
    _orderBy = null;
    _order = null;
    notifyListeners();
  }

  void clearData() {
    _packageCategories = [];
    _pagination = null;
    _errorMessage = null;
    _currentPage = 1;
    _orderBy = null;
    _order = null;
    _statusFilter = null;
    _searchQuery = '';
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  PackageCategory? getPackageCategoryById(int id) {
    try {
      return _packageCategories.firstWhere((category) => category.packageCategoryId == id);
    } catch (e) {
      return null;
    }
  }
}