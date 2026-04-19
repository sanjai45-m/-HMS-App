import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/ota_payment_track/ota_payment_track_list_model.dart';
import '../login/refresh_token_provider.dart';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

import '../../models/expense/expense_list_model.dart';

class OtaPaymentsListProvider with ChangeNotifier {
  final List<OtaPaymentModel> _payments = [];
  Pagination? _pagination;

  bool _isLoading = false;
  String? _errorMessage;
  int _currentPage = 1;
  final int _limit = 25;

  OtaPaymentsFilter _filter = OtaPaymentsFilter(getAll: false);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<OtaPaymentModel> get payments => _payments;

  int get currentPage => _currentPage;
  int get totalPagesCount => _pagination?.totalPages ?? 1;

  bool get hasMore =>
      _pagination != null && _payments.length < _pagination!.total;
  final List<String> _availableStatuses = [
    "All Status",
    "Active",
    "Inactive",
  ];

  List<String> get availableStatuses => _availableStatuses;

  void updateStatusFilter(String statusLabel) {
    bool? status;

    if (statusLabel == "Active") {
      status = true;
    } else if (statusLabel == "Inactive") {
      status = false;
    } else {
      status = null;
    }

    _filter = OtaPaymentsFilter(
      accountId: _filter.accountId,
      source: _filter.source,
      paymentType: _filter.paymentType,
      status: status,
      fromDate: _filter.fromDate,
      toDate: _filter.toDate,
      searchTerm: _filter.searchTerm,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: false,
    );

    _payments.clear();
    _currentPage = 1;
    _pagination = null;
  }

  void updateDateRange({
    DateTime? from,
    DateTime? to,
  }) {
    _filter = OtaPaymentsFilter(
      accountId: _filter.accountId,
      source: _filter.source,
      paymentType: _filter.paymentType,
      status: _filter.status,
      fromDate: from?.toIso8601String(),
      toDate: to?.toIso8601String(),
      searchTerm: _filter.searchTerm,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: false,
    );

    _payments.clear();
    _currentPage = 1;
    _pagination = null;
  }


  void updateSearchQuery(String? query) {
    _filter = OtaPaymentsFilter(
      accountId: _filter.accountId,
      source: _filter.source,
      paymentType: _filter.paymentType,
      status: _filter.status,
      fromDate: _filter.fromDate,
      toDate: _filter.toDate,
      searchTerm: query,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: false,
    );
  }

  void updateSorting(String? orderBy, String? order) {
    _filter = OtaPaymentsFilter(
      accountId: _filter.accountId,
      source: _filter.source,
      paymentType: _filter.paymentType,
      status: _filter.status,
      fromDate: _filter.fromDate,
      toDate: _filter.toDate,
      searchTerm: _filter.searchTerm,
      orderBy:  orderBy,
      order:  order,
      getAll: false,
    );
  }

  Future<bool> fetchOtaPayments({bool loadMore = false}) async {
    if (_isLoading) return false;

    if (!loadMore) {
      _payments.clear();
      _currentPage = 1;
      _pagination = null;
    }

    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken =
      await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final request = OtaPaymentsRequest(
        filter: _filter,
        page: _currentPage,
        limit: _limit,
      );

      final url = Uri.parse(
        "${BaseUrl.apiUrl}OTAPaymentTrack/GetAllOTAPaymentTrackerWithPagination",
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
        final result = OtaPaymentsResponse.fromJson(body);

        _pagination = result.pagination;

        if (result.otaPayments.isNotEmpty) {
          _payments.addAll(result.otaPayments);
          _currentPage++;
        }
        return true;
      } else {
        _errorMessage =
            body['message'] ?? "Failed to fetch OTA payments.";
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

  Future<void> exportToExcel(BuildContext context) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        ToastService.showError(context, "Session expired. Please log in again.");
        return;
      }

      final accessToken =
      await tokenService.storage.read(key: 'access_token');

      final url = Uri.parse(
        "${BaseUrl.apiUrl}OTAPaymentTrack/GetAllOTAPaymentTrackerWithPagination",
      );

      final request = OtaPaymentsRequest(
        filter: OtaPaymentsFilter(
          accountId: _filter.accountId,
          source: _filter.source,
          paymentType: _filter.paymentType,
          status: _filter.status,
          fromDate: _filter.fromDate,
          toDate: _filter.toDate,
          searchTerm: _filter.searchTerm,
          orderBy: _filter.orderBy,
          order: _filter.order,
          getAll: false,
        ),
        page: 1,
        limit: 100000,
      );

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );

      if (response.statusCode != 200) {
        ToastService.showError(context, "Failed to fetch OTA payments.");
        return;
      }

      final body = json.decode(response.body);
      final result = OtaPaymentsResponse.fromJson(body);

      if (result.otaPayments.isEmpty) {
        ToastService.showError(context, "No OTA payments to export.");
        return;
      }

      final excel = Excel.createExcel();

      final String defaultSheet = excel.getDefaultSheet()!;
      excel.rename(defaultSheet, 'OTA Payments');

      final Sheet sheet = excel['OTA Payments'];


      final headers = [
        'Payment Date',
        'Source',
        'Account No',
        'Amount',
        'Payment Type',
        'Status',
        'Remarks',
      ];

      sheet.appendRow(
        headers.map((e) => TextCellValue(e)).toList(),
      );

      for (final payment in result.otaPayments) {
        sheet.appendRow([
          TextCellValue(
            DateFormat('dd MMM yyyy').format(payment.paymentDate),
          ),
          TextCellValue(payment.source),
          TextCellValue(payment.bankAccountNo.toString()),
          DoubleCellValue(payment.amount),
          TextCellValue(payment.paymentType),
          TextCellValue(payment.status == true ? 'Active' : 'Inactive'),
          TextCellValue(payment.remarks ?? ''),
        ]);
      }

      for (var i = 0; i < headers.length; i++) {
        sheet.setColumnAutoFit(i);
      }

      final bytes = excel.save();
      if (bytes == null) {
        ToastService.showError(context, "Failed to create Excel file.");
        return;
      }

      final fileName =
          'OTA_Payments_${DateTime.now().millisecondsSinceEpoch}.xlsx';

      if (Platform.isAndroid) {
        const channel = MethodChannel('app.channel.documents');
        final result = await channel.invokeMethod('saveFileToDownloads', {
          'fileName': fileName,
          'bytes': bytes,
        });

        if (result is String && result.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Exported successfully as $fileName')),
          );
        }
      } else if (Platform.isIOS) {
        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/$fileName');
        await file.writeAsBytes(bytes);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exported successfully as $fileName')),
        );
      }
    } catch (e) {
      ToastService.showError(context, "Export failed: ${e.toString()}");
    }
  }


  void clearData() {
    _payments.clear();
    _pagination = null;
    _currentPage = 1;
    _errorMessage = null;
    _filter = OtaPaymentsFilter(getAll: true);
    notifyListeners();
  }
}

