import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/travel_agent/travel_agent_request_model.dart';
import '../../models/travel_agent/travel_agent_response_model.dart';
import '../login/refresh_token_provider.dart';

class TravelAgentProvider with ChangeNotifier {
  List<TravelAgentItem> _activeAgents = [];
  List<TravelAgentItem> _inactiveAgents = [];
  List<TravelAgentItem> _allStatusAgents = [];

  Pagination? _activePagination;
  Pagination? _inactivePagination;
  Pagination? _allStatusPagination;

  int _activePage = 1;
  int _inactivePage = 1;
  int _allStatusPage = 1;

  bool _isActiveLoading = false;
  bool _isInactiveLoading = false;
  bool _isAllStatusLoading = false;
  final Set<String> _cachedAgentTypes = {};
  String? _errorMessage;

  String? _activeOrderBy, _activeOrder;
  String? _inactiveOrderBy, _inactiveOrder;
  String? _allStatusOrderBy, _allStatusOrder;
  List<String> get allAgentTypes => _cachedAgentTypes.toList();
  String? _selectedAgentType;
  String? _searchTerm;
  String? get activeOrderBy => _activeOrderBy;
  String? get activeOrder => _activeOrder;

  String? get inactiveOrderBy => _inactiveOrderBy;
  String? get inactiveOrder => _inactiveOrder;

  String? get allStatusOrderBy => _allStatusOrderBy;
  String? get allStatusOrder => _allStatusOrder;
  List<TravelAgentItem> get activeAgents => _activeAgents;
  List<TravelAgentItem> get inactiveAgents => _inactiveAgents;
  List<TravelAgentItem> get allStatusAgents => _allStatusAgents;

  bool get isActiveLoading => _isActiveLoading;
  bool get isInactiveLoading => _isInactiveLoading;
  bool get isAllStatusLoading => _isAllStatusLoading;
  String? get errorMessage => _errorMessage;

  String? get selectedAgentType => _selectedAgentType;
  String? get searchTerm => _searchTerm;

  bool get hasMoreActive =>
      _activePagination != null &&
      _activePage <= (_activePagination?.totalPages ?? 0);
  bool get hasMoreInactive =>
      _inactivePagination != null &&
      _inactivePage <= (_inactivePagination?.totalPages ?? 0);
  bool get hasMoreAllStatus =>
      _allStatusPagination != null &&
      _allStatusPage <= (_allStatusPagination?.totalPages ?? 0);

  void setActiveSorting({required String orderBy, required String order}) {
    if (_activeOrderBy != orderBy || _activeOrder != order) {
      _activeOrderBy = orderBy;
      _activeOrder = order;
      _activeAgents.clear();
      _activePage = 1;
      _activePagination = null;
      notifyListeners();
    }
  }

  void setInactiveSorting({required String orderBy, required String order}) {
    if (_inactiveOrderBy != orderBy || _inactiveOrder != order) {
      _inactiveOrderBy = orderBy;
      _inactiveOrder = order;
      _inactiveAgents.clear();
      _inactivePage = 1;
      _inactivePagination = null;
      notifyListeners();
    }
  }

  void setAllStatusSorting({required String orderBy, required String order}) {
    if (_allStatusOrderBy != orderBy || _allStatusOrder != order) {
      _allStatusOrderBy = orderBy;
      _allStatusOrder = order;
      _allStatusAgents.clear();
      _allStatusPage = 1;
      _allStatusPagination = null;
      notifyListeners();
    }
  }

  List<TravelAgentItem> getAllAgents() {
    final allAgents = <TravelAgentItem>[];
    allAgents.addAll(_activeAgents);
    allAgents.addAll(_inactiveAgents);
    allAgents.addAll(_allStatusAgents);

    final uniqueAgents = <int, TravelAgentItem>{};
    for (final agent in allAgents) {
      if (!uniqueAgents.containsKey(agent.id)) {
        uniqueAgents[agent.id] = agent;
      }
    }

    return uniqueAgents.values.toList();
  }

  void setAgentTypeFilter(String? agentType) {
    _selectedAgentType = agentType;
    notifyListeners();
  }

  void setSearchTerm(String? searchTerm) {
    _searchTerm = searchTerm;
    notifyListeners();
  }

  void clearFilters() {
    _selectedAgentType = null;
    _searchTerm = null;
    notifyListeners();
  }

  Future<bool> fetchTravelAgents({
    required String statusType,
    bool loadMore = false,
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
      switch (statusType) {
        case "active":
          _activePage = 1;
          _activePagination = null;
          break;
        case "inactive":
          _inactivePage = 1;
          _inactivePagination = null;
          break;
        case "all":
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

    try {
      int currentPage;
      String? orderBy;
      String? order;

      switch (statusType) {
        case "active":
          currentPage = _activePage;
          orderBy = _activeOrderBy;
          order = _activeOrder;
          break;
        case "inactive":
          currentPage = _inactivePage;
          orderBy = _inactiveOrderBy;
          order = _inactiveOrder;
          break;
        case "all":
          currentPage = _allStatusPage;
          orderBy = _allStatusOrderBy;
          order = _allStatusOrder;
          break;
        default:
          currentPage = 1;
      }
      final request = TravelAgentRequest(
        pagination: PaginationRequest(page: currentPage, limit: 10),

        filter: TravelAgentFilter(
          status: statusType == "all" ? null : (statusType == "active"),
          agentType: _selectedAgentType == "By Type"
              ? null
              : _selectedAgentType,
          searchTerm: searchTerm ?? _searchTerm,
          fromDate: fromDate,
          toDate: toDate,
          orderBy: orderBy,
          order: order,
          getAll: false,
        ),
      );

      final url = Uri.parse("${BaseUrl.apiUrl}TAgent/GetAllTAgents");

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
        final result = TravelAgentResponse.fromJson(responseBody);
        if (result.data.isNotEmpty) {
          for (var agent in result.data) {
            if (agent.agentType.isNotEmpty) {
              _cachedAgentTypes.add(agent.agentType);
            }
          }
        }
        switch (statusType) {
          case "active":
            if (loadMore) {
              _activeAgents.addAll(result.data);
            } else {
              _activeAgents = result.data;
            }
            _activePagination = result.pagination;
            _activePage = currentPage + 1;
            break;
          case "inactive":
            if (loadMore) {
              _inactiveAgents.addAll(result.data);
            } else {
              _inactiveAgents = result.data;
            }
            _inactivePagination = result.pagination;
            _inactivePage = currentPage + 1;
            break;
          case "all":
            if (loadMore) {
              _allStatusAgents.addAll(result.data);
            } else {
              _allStatusAgents = result.data;
            }
            _allStatusPagination = result.pagination;
            _allStatusPage = currentPage + 1;
            break;
        }

        notifyListeners();
        return true;
      } else {
        _errorMessage =
            responseBody['message'] ?? "Failed to fetch travel agents.";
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

  Future<void> refreshAllData() async {
    await Future.wait([
      fetchTravelAgents(statusType: "active"),
      fetchTravelAgents(statusType: "inactive"),
      fetchTravelAgents(statusType: "all"),
    ]);
  }

  List<TravelAgentItem> getDisplayAgents(String currentStatusFilter) {
    switch (currentStatusFilter) {
      case "Active":
        return _activeAgents;
      case "Inactive":
        return _inactiveAgents;
      default:
        return _allStatusAgents;
    }
  }

  bool isLoadingForFilter(String currentStatusFilter) {
    switch (currentStatusFilter) {
      case "Active":
        return _isActiveLoading;
      case "Inactive":
        return _isInactiveLoading;
      default:
        return _isAllStatusLoading;
    }
  }

  bool hasMoreForFilter(String currentStatusFilter) {
    switch (currentStatusFilter) {
      case "Active":
        return hasMoreActive;
      case "Inactive":
        return hasMoreInactive;
      default:
        return hasMoreAllStatus;
    }
  }

  Future<void> loadMoreForFilter(String currentStatusFilter) async {
    if (isLoadingForFilter(currentStatusFilter) ||
        !hasMoreForFilter(currentStatusFilter)) {
      return;
    }

    await fetchTravelAgents(
      statusType: _getStatusTypeFromFilter(currentStatusFilter),
      loadMore: true,
    );
  }

  void clearStatusFilter() {
    _activeAgents.clear();
    _inactiveAgents.clear();
    _activePage = 1;
    _inactivePage = 1;
    _activePagination = null;
    _inactivePagination = null;
    notifyListeners();
  }

  String _getStatusTypeFromFilter(String filter) {
    switch (filter) {
      case "Active":
        return "active";
      case "Inactive":
        return "inactive";
      case "By Status":
        return "all";
      default:
        return "all";
    }
  }

  void resetData() {
    _activeAgents.clear();
    _inactiveAgents.clear();
    _allStatusAgents.clear();

    _activePage = 1;
    _inactivePage = 1;
    _allStatusPage = 1;

    _activePagination = null;
    _inactivePagination = null;
    _allStatusPagination = null;

    notifyListeners();
  }
}
