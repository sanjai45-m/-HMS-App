import 'dart:convert';
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/daily_issue/daily_issue_filter.dart';
import '../../models/daily_issue/daily_issue_log_response.dart' hide Pagination;
import '../../models/driver_login/get_all_filter_model.dart';
import '../../models/driver_login/get_all_response_model.dart' hide Pagination;
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class GetAllDriverLogin extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  bool _isSuccess = false;
  List<DriverLog> _driverlogdata = [];
  int _totalParked = 0;
  int _totalReturned = 0;

  List<DriverLog> get driverlogdata => _driverlogdata;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  bool get isSuccess => _isSuccess;

  int get totalParked => _totalParked;

  int get totalReturned => _totalReturned;

  Future<bool> fetchdriverlog({BuildContext? context}) async {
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
      _isSuccess = false;
      notifyListeners();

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
      final url = Uri.parse("${BaseUrl.apiUrl}DriverLogin/GetAllDriverLogLog");

      final request = DriverLogRequestFIlter(
        filter: DriverlogFIlter(
          order: null,
          orderBy: null,
          driverLogStatus: null,
          search: null,
          getAll: true,
          fromDate: null,
          toDate: null,
        ),
        pagination: DriverLogPaginaltion(
          page: 1,
          limit: 10,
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
log('Api response ${response.body}');
      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _isSuccess = true;
        final apiResponse = DriverLogsResponse.fromJson(body);
        print('API Response parsed successfully');
        print('Total parked: ${apiResponse.data.driverLogLog.totalParked}');
        print('Total returned: ${apiResponse.data.driverLogLog.totalReturned}');
        print('Driver logs count: ${apiResponse.data.driverLogLog.driverLogs.length}');

        for (var log in apiResponse.data.driverLogLog.driverLogs) {
          print('Vehicle: ${log.vehicleNumber}, Status: ${log.driverLogStatus}');
        }

        _totalParked = apiResponse.data.driverLogLog.totalParked;
        _totalReturned = apiResponse.data.driverLogLog.totalReturned;
        _driverlogdata = apiResponse.data.driverLogLog.driverLogs;

        print('Driver log data set. Count: ${_driverlogdata.length}');
        notifyListeners();
        return true;
      }
      else{
        _errorMessage = ErrorUtils.extractErrorMessage(body);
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
  void resetState() {
    _isLoading = false;
    _errorMessage = null;
    _isSuccess = false;
    _driverlogdata = [];
    notifyListeners();
  }
}
