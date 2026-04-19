import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/expense/expense_list_model.dart';
import '../login/refresh_token_provider.dart';

class ExpenseProvider with ChangeNotifier {
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  List<Expense> _expenses = [];
  PaginationInfo? _pagination;
  ExpenseFilter _currentFilter = ExpenseFilter();
  PaginationRequest _currentPagination = PaginationRequest();
  double _totalExpenseAmount = 0;
  double _totalPaidAmount = 0;
  double _totalPendingAmount = 0;

  double get totalExpenseAmount => _totalExpenseAmount;
  double get totalPaidAmount => _totalPaidAmount;
  double get totalPendingAmount => _totalPendingAmount;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;

  String? get errorMessage => _errorMessage;
  List<Expense> get expenses => _expenses;
  PaginationInfo? get pagination => _pagination;

  ExpenseFilter get currentFilter => _currentFilter;
  PaginationRequest get currentPagination => _currentPagination;

  String get orderBy => _currentFilter.orderBy ?? 'date';
  String get order => _currentFilter.order ?? 'desc';

  Future<bool> applySorting(String orderBy, String order) async {
    _expenses = [];
    _pagination = null;
    notifyListeners();

    return await fetchExpenses(
      filter: ExpenseFilter(
        orderBy: orderBy,
        order: order,
        search: _currentFilter.search,
        getAll: _currentFilter.getAll,
        fromDate: _currentFilter.fromDate,
        toDate: _currentFilter.toDate,
        expenseCategoryIds: _currentFilter.expenseCategoryIds,
        getPending: _currentFilter.getPending,
        getPaid: _currentFilter.getPaid,
        getPartial: _currentFilter.getPartial,
      ),
      pagination: PaginationRequest(page: 1, limit: _currentPagination.limit),
    );
  }

  Future<bool> clearAllFilters() async {
    _expenses = [];
    _pagination = null;
    notifyListeners();

    return await fetchExpenses(
      filter: ExpenseFilter(
        search: _currentFilter.search,
        getAll: _currentFilter.getAll,
        orderBy: null,
        order: null,
        fromDate: null,
        toDate: null,
        expenseCategoryIds: null,
        getPending: false,
        getPaid: false,
        getPartial: false,
      ),
      pagination: PaginationRequest(page: 1, limit: _currentPagination.limit),
    );
  }

  void clearExpensesOnly() {
    _expenses = [];
    _pagination = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> fetchExpenses({
    ExpenseFilter? filter,
    PaginationRequest? pagination,
    bool loadMore = true,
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

      final url = Uri.parse("${BaseUrl.apiUrl}Expense/GetAllExpenses");

      final request = ExpenseFilterRequest(
        filter: _currentFilter,
        pagination: _currentPagination,
      );
      print(request.toJson());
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
        final expenseResponse = ExpenseListResponse.fromJson(body);
        print(response.body);
        if (loadMore) {
          _expenses.addAll(expenseResponse.data.expenses);
        } else {
          _expenses = expenseResponse.data.expenses;
        }

        _totalExpenseAmount = expenseResponse.data.totalExpenseAmount;
        _totalPaidAmount = expenseResponse.data.totalPaidAmount;
        _totalPendingAmount = expenseResponse.data.totalPendingAmount;

        _pagination = expenseResponse.data.pagination;
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch expenses.";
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

  Future<bool> refreshWithCurrentFilters() async {
    _expenses = [];
    _pagination = null;

    return await fetchExpenses(
      filter: ExpenseFilter(
        orderBy: _currentFilter.orderBy,
        order: _currentFilter.order,
        search: _currentFilter.search,
        getAll: _currentFilter.getAll,
        fromDate: _currentFilter.fromDate,
        toDate: _currentFilter.toDate,
        expenseCategoryIds: _currentFilter.expenseCategoryIds,
        getPending: _currentFilter.getPending,
        getPaid: _currentFilter.getPaid,
        getPartial: _currentFilter.getPartial,
      ),
      pagination: PaginationRequest(page: 1, limit: _currentPagination.limit),
    );
  }

  Map<String, String?> get currentSort {
    return {'orderBy': _currentFilter.orderBy, 'order': _currentFilter.order};
  }

  Future<bool> loadMoreExpenses() async {
    if (_isLoadingMore || _pagination == null) return false;

    final currentPage = _pagination!.page;
    final totalPages = _pagination!.totalPages;

    if (currentPage >= totalPages) return false;

    return await fetchExpenses(
      filter: _currentFilter,
      pagination: PaginationRequest(
        page: currentPage + 1,
        limit: _currentPagination.limit,
      ),
      loadMore: true,
    );
  }

  Future<bool> sortExpenses(String orderBy, String order) async {
    return await applySorting(orderBy, order);
  }

  Future<void> exportToExcel(BuildContext context) async {
    try {
      List<Expense> allExpensesForExport = [];

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();
      if (!isTokenValid) {
        ToastService.showError(
          context,
          "Session expired. Please log in again.",
        );
        return;
      }
      final accessToken = await tokenService.storage.read(key: 'access_token');

      final url = Uri.parse("${BaseUrl.apiUrl}Expense/GetAllExpenses");

      final request = ExpenseFilterRequest(
        filter: ExpenseFilter(
          getAll: false,
          search: _currentFilter.search,
          fromDate: _currentFilter.fromDate,
          toDate: _currentFilter.toDate,
          orderBy: _currentFilter.orderBy,
          order: _currentFilter.order,
          expenseCategoryIds: _currentFilter.expenseCategoryIds,
          getPending: _currentFilter.getPending,
          getPaid: _currentFilter.getPaid,
          getPartial: _currentFilter.getPartial,
        ),
        pagination: PaginationRequest(page: 1, limit: 100000),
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
        final expenseResponse = ExpenseListResponse.fromJson(body);
        allExpensesForExport = expenseResponse.data.expenses;
      } else {
        ToastService.showError(context, "Failed to fetch data for export.");
        return;
      }

      if (allExpensesForExport.isEmpty) {
        ToastService.showError(context, "There are no expenses to export.");
        return;
      }

      final excel = Excel.createExcel();
      final defaultSheet = excel.getDefaultSheet()!;
      excel.rename(defaultSheet, 'Expenses');
      final sheet = excel['Expenses'];

      final List<String> headers = [
        'Date',
        'Category',
        'Total Amount',
        'Paid',
        'Pending',
        'Payment Method',
        'Payment Status',
        'Notes',
      ];
      sheet.appendRow(headers.map((header) => TextCellValue(header)).toList());

      for (final expense in allExpensesForExport) {
        String paymentStatus;
        if (expense.pendingAmount == 0) {
          paymentStatus = 'Paid';
        } else if (expense.pendingAmount == expense.amount) {
          paymentStatus = 'Not Paid';
        } else {
          paymentStatus = 'Partial';
        }
        final List<CellValue> row = [
          TextCellValue(expense.formattedDate),
          TextCellValue(expense.expenseCategoryName),
          DoubleCellValue(expense.amount),
          DoubleCellValue(expense.totalPaid ?? 0.0),
          DoubleCellValue(expense.pendingAmount ?? 0.0),
          TextCellValue(expense.paymentMethod ?? '-'),
          TextCellValue(paymentStatus),
          TextCellValue(expense.notes ?? ''),
        ];
        sheet.appendRow(row);
      }

      for (var i = 0; i < headers.length; i++) {
        sheet.setColumnAutoFit(i);
      }

      final fileBytes = excel.save();
      if (fileBytes == null) {
        ToastService.showError(context, "Failed to create Excel file.");
        return;
      }

      final fileName =
          'Expenses_Export_${DateTime.now().millisecondsSinceEpoch}.xlsx';
      if (Platform.isAndroid) {
        await _saveFileAndroid(context, fileBytes, fileName);
      } else if (Platform.isIOS) {
        await _saveFileIOS(context, fileBytes, fileName);
      }
    } catch (e) {
      debugPrint('Export error: $e');
      ToastService.showError(context, "Error exporting file: ${e.toString()}");
    }
  }

  Future<void> _saveFileAndroid(
    BuildContext context,
    List<int> bytes,
    String fileName,
  ) async {
    try {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      final sdkInt = androidInfo.version.sdkInt;

      const docsChannel = MethodChannel('app.channel.documents');

      final result = await docsChannel.invokeMethod('saveFileToDownloads', {
        'fileName': fileName,
        'bytes': bytes,
      });

      if (result is String && result.isNotEmpty) {
        _showSuccessSnackbar(context, result, fileName);
      } else {
        ToastService.showError(context, 'Failed to save file');
      }
    } catch (e) {
      debugPrint('Android save error: $e');
      ToastService.showError(context, "Failed to save file: ${e.toString()}");
    }
  }

  Future<void> _saveFileIOS(
    BuildContext context,
    List<int> bytes,
    String fileName,
  ) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final filePath = '${dir.path}/$fileName';

      await File(filePath).writeAsBytes(bytes);

      _showSuccessSnackbar(context, filePath, fileName);
    } catch (e) {
      debugPrint('iOS save error: $e');
      ToastService.showError(context, "Failed to save file: ${e.toString()}");
    }
  }

  void _showSuccessSnackbar(
    BuildContext context,
    String filePath,
    String fileName,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Exported successfully as $fileName'),
        duration: const Duration(seconds: 5),
        // action: SnackBarAction(
        //   label: 'OPEN',
        //   onPressed: () {
        //     OpenFile.open(filePath);
        //   },
        // ),
      ),
    );
  }

  void clearData() {
    _expenses = [];
    _pagination = null;
    _errorMessage = null;

    _currentFilter = ExpenseFilter();
    _currentPagination = PaginationRequest();
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Map<String, List<Expense>> get groupedExpenses {
    final grouped = <String, List<Expense>>{};

    for (final expense in _expenses) {
      final d = expense.date;
      final normalized = DateTime(d.year, d.month, d.day);
      final dateKey = DateFormat('dd MMM yyyy').format(normalized);

      grouped.putIfAbsent(dateKey, () => []);
      grouped[dateKey]!.add(expense);
    }

    for (final entry in grouped.entries) {
      if (_currentFilter.orderBy == 'amount') {
        entry.value.sort((a, b) {
          return _currentFilter.order == 'desc'
              ? b.amount.compareTo(a.amount)
              : a.amount.compareTo(b.amount);
        });
      }

      if (_currentFilter.orderBy == 'expenseCategoryName') {
        entry.value.sort((a, b) {
          return _currentFilter.order == 'desc'
              ? b.expenseCategoryName.compareTo(a.expenseCategoryName)
              : a.expenseCategoryName.compareTo(b.expenseCategoryName);
        });
      }
    }

    final sortedKeys = grouped.keys.toList()
      ..sort((a, b) {
        final da = DateFormat('dd MMM yyyy').parse(a);
        final db = DateFormat('dd MMM yyyy').parse(b);
        return db.compareTo(da);
      });

    return {for (final k in sortedKeys) k: grouped[k]!};
  }
}
