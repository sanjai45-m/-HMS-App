import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/daily_issue/daily_issue_filter.dart';
import '../../models/daily_issue/daily_issue_log_response.dart' hide Pagination;
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';
import 'package:http/http.dart' as http;

class DailyIssueLogListProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  bool _isSuccess = false;

  DailyIssuesLogData? _dailyIssueData;

  int _page = 1;
  final int _limit = 10;
  bool _hasMore = true;
  bool _getAll = false;

  List<DailyIssueLogResponse> _issues = [];

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String? get errorMessage => _errorMessage;

  List<DailyIssueLogResponse> get dailyIssues => _issues;

  int get openIssuesCount => _dailyIssueData?.dailyIssuesLog.openIssues ?? 0;
  int get completedIssuesCount => _dailyIssueData?.dailyIssuesLog.completed ?? 0;

  void setGetAll(bool value) {
    _getAll = value;
  }

  void reset() {
    _page = 1;
    _hasMore = true;
    _issues.clear();
    notifyListeners();
  }

  Future<bool> fetchDailyIssues({bool loadMore = false, BuildContext? context}) async {
    try {
      if (loadMore) {
        if (_isLoadingMore || !_hasMore) return false;
        _isLoadingMore = true;
      } else {
        _isLoading = true;
        _page = 1;
        _hasMore = true;
        _issues.clear();
      }

      _errorMessage = null;
      notifyListeners();

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();
      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      int? finalBranchId;
      if (context != null) {
        final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
          context,
          listen: false,
        );
        if (selectedBranchProvider.hasSelectedBranch) {
          finalBranchId = int.tryParse(selectedBranchProvider.selectedBranchId ?? '');
        }
      }

      final url = Uri.parse("${BaseUrl.apiUrl}DailyIssuesLog/GetAllDailyIssuesLog");

      final request = DailyIssueFilter(
        pagination: Pagination(
          page: _page,
          limit: _getAll ? 100000 : _limit,
        ),
        filter: Filter(getAll: _getAll),
      );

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
        _isSuccess = true;

        final apiResponse = DailyIssuesLogResponse.fromJson(body);
        _dailyIssueData = apiResponse.data;

        final List<DailyIssueLogResponse> newItems =
            apiResponse.data?.dailyIssuesLog.dailyIssueLogResponses ?? [];

        if (loadMore) {
          _issues.addAll(newItems);
        } else {
          _issues = newItems;
        }

        if (!_getAll) {
          if (newItems.length < _limit) {
            _hasMore = false;
          } else {
            _page++;
          }
        } else {
          _hasMore = false;
        }

        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch Daily Issue Log.";
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }
}

