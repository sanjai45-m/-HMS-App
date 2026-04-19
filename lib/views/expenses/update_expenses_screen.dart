import 'dart:io';

import 'package:camera/camera.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/utils/constant.dart';
import '../../models/expense/expense_list_model.dart';
import '../../models/expense_category/expense_category_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../../providers/expense/expense_provider.dart';
import '../../providers/expense_category/expense_category_provider.dart';
import '../../widgets/expenses/camera_screen.dart';
import '../../widgets/new_label_fields.dart';

class UpdateExpenseScreen extends StatefulWidget {
  final Expense expense;
  const UpdateExpenseScreen({super.key, required this.expense});

  @override
  State<UpdateExpenseScreen> createState() => _UpdateExpenseScreenState();
}

class _UpdateExpenseScreenState extends State<UpdateExpenseScreen> {
  String _selectedPaymentMethod = "";
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _paidAmountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  int? _selectedAccountId;
  int? _existingPaymentId;
  final TextEditingController dateController = TextEditingController();
  final TextEditingController dueDateController = TextEditingController();
  final TextEditingController expenseController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final FocusNode _paidamountfocusnode = FocusNode();
  final FocusNode _notesfocusnode = FocusNode();
  DateTime? selectedDate;
  DateTime? selectedDueDate;
  ExpenseCategory? selectedExpenseCategory;
  final List<File> _selectedFiles = [];
  bool _isLoading = false;
  late List<Document> _existingDocuments;
  final List<int> _docIdsToDelete = [];

  @override
  void initState() {
    super.initState();
    _initializeFormWithExpenseData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadExpenseCategories();
    });
  }

  Future<void> _selectedviewImage(File imageFile, bool isTablet) async {
    final String extension = path.extension(imageFile.path).toLowerCase();
    final bool isPdf = extension == '.pdf';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(10.w),
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.7,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.all(16.w),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: isPdf
                      ? PDFView(
                          filePath: imageFile.path,
                          enableSwipe: true,
                          swipeHorizontal: false,
                          autoSpacing: false,
                          pageFling: false,
                          onError: (error) {
                            print(error.toString());
                          },
                        )
                      : Image.file(
                          imageFile,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Center(child: Text('Unable to load file'));
                          },
                        ),
                ),
              ),
              Positioned(
                top: 8.w,
                right: 8.w,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, color: Colors.white, size: 20.w),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _initializeFormWithExpenseData() {
    final expense = widget.expense;

    _amountController.text = expense.amount.toStringAsFixed(2);
    _paidAmountController.text = expense.totalPaid.toStringAsFixed(2);
    _notesController.text = expense.notes ?? '';

    if (expense.payments.isNotEmpty) {
      final pay = expense.payments.first;
      _existingPaymentId = pay.paymentId;
      _selectedPaymentMethod = pay.paymentType.trim();
      _selectedAccountId = pay.accountId;
    } else {
      _existingPaymentId = null;
      _selectedPaymentMethod = (expense.paymentMethod ?? '').trim();
      _selectedAccountId = expense.accountId;
    }

    selectedDate = expense.date;
    dateController.text =
        "${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}";

    selectedDueDate = expense.dueDate;
    if (selectedDueDate != null) {
      dueDateController.text =
          "${selectedDueDate!.year}-${selectedDueDate!.month.toString().padLeft(2, '0')}-${selectedDueDate!.day.toString().padLeft(2, '0')}";
    }

    _existingDocuments = List.from(expense.documents);
  }

  double _getRemainingPayable() {
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    // final alreadyPaid = widget.expense.totalPaid ?? 0;
    // final remaining = amount - alreadyPaid;
    return amount;
  }

  Future<void> _viewImage(String url, bool isTablet) async {
    final String extension = path.extension(url).toLowerCase();
    final bool isPdf =
        extension == '.pdf' || url.toLowerCase().contains('.pdf');

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(10.w),
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.7,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.all(16.w),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: isPdf
                      ? FutureBuilder<File>(
                          future: _downloadFile(url),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            } else if (snapshot.hasError || !snapshot.hasData) {
                              return const Center(
                                child: Text("Could not load PDF"),
                              );
                            }
                            return PDFView(
                              filePath: snapshot.data!.path,
                              enableSwipe: true,
                              swipeHorizontal: false,
                              autoSpacing: false,
                              pageFling: false,
                            );
                          },
                        )
                      : Image.network(
                          url,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Text(
                                'Unable to load image',
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  color: Colors.grey[600],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
              Positioned(
                top: 8.w,
                right: 8.w,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, color: Colors.white, size: 20.w),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Helper to download network PDF to local storage for PDFView
  Future<File> _downloadFile(String url) async {
    final response = await HttpClient().getUrl(Uri.parse(url));
    final downloaded = await response.close();
    final bytes = await consolidateHttpClientResponseBytes(downloaded);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/temp_preview.pdf');
    await file.writeAsBytes(bytes);
    return file;
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return "$bytes B";
    final kb = bytes / 1024;
    if (kb < 1024) return "${kb.toStringAsFixed(1)} KB";
    final mb = kb / 1024;
    return "${mb.toStringAsFixed(2)} MB";
  }

  Future<void> _loadExpenseCategories() async {
    final provider = Provider.of<ExpenseCategoryProvider>(
      context,
      listen: false,
    );
    await provider.fetchAllExpenseCategories();

    if (mounted) {
      final categories = provider.expenseCategories;
      final expenseCategoryId = widget.expense.expenseCategoryId;

      if (expenseCategoryId != null) {
        final matchingCategory = categories.firstWhere(
          (category) => category.expenseCategoryId == expenseCategoryId,
        );

        setState(() {
          selectedExpenseCategory = matchingCategory;
          expenseController.text = matchingCategory.expenseCategoryName ?? "";
        });
      }
    }
    if (provider.errorMessage != null && mounted) {
      ToastService.showError(
        context,
        "Failed to load expense categories: ${provider.errorMessage}",
      );
    }
  }

  void _removeSelectedFile(int index) {
    setState(() {
      _selectedFiles.removeAt(index);
    });
  }

  void _updateExpense() async {
    if (selectedExpenseCategory == null) {
      ToastService.showError(context, "Please select an expense category.");
      return;
    }

    if (_amountController.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter an amount.");
      return;
    }

    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    final newPaid = double.tryParse(_paidAmountController.text.trim()) ?? 0;
    if (newPaid > 0) {
      if (_selectedPaymentMethod == null || _selectedPaymentMethod.isEmpty) {
        ToastService.showError(context, "Please select a payment method.");
        return;
      }
    }

    if (newPaid > amount) {
      ToastService.showError(context, "Paid amount cannot exceed total amount");
      return;
    }

    if (selectedDate == null) {
      ToastService.showError(context, "Please select a date.");
      return;
    }
    if (_selectedPaymentMethod == 'Card' || _selectedPaymentMethod == 'UPI') {
      if (_selectedAccountId == null) {
        ToastService.showError(context, "Please select an account.");
        return;
      }
    }

    final List<File> documentFiles = List.from(_selectedFiles);

    final expenseProvider = Provider.of<CreateExpenseProvider>(
      context,
      listen: false,
    );

    setState(() {
      _isLoading = true;
    });

    final totalPaid = newPaid;

    final success = await expenseProvider.updateExpense(
      accountId: _selectedPaymentMethod == 'Cash' ? null : _selectedAccountId,
      expenseId: widget.expense.expenseId?.toString() ?? '',
      expenseCategoryId: selectedExpenseCategory!.expenseCategoryId,
      date: selectedDate!,
      dueDate: selectedDueDate,
      paymentMethod: _selectedPaymentMethod.isEmpty
          ? null
          : _selectedPaymentMethod,
      amount: amount,
      notes: _notesController.text.trim(),
      documentFiles: documentFiles,
      docIdsToDelete: _docIdsToDelete,
      paidAmount: totalPaid,
      paymentId: _existingPaymentId,
    );

    setState(() {
      _isLoading = false;
    });

    if (success && mounted) {
      ToastService.showSuccess(context, "Expense updated successfully!");
      Navigator.of(context).pop(true);
    } else if (mounted) {
      ToastService.showError(
        context,
        "Failed to update expense: ${expenseProvider.errorMessage}",
      );
    }
  }

  Widget _sectionTitle(String title) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Text(
      title,
      style: TextStyle(
        fontSize: isTablet ? 8.h : 14.sp,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF383A41),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final provider = context.watch<AccountsListProvider>();
    final allaccounts = provider.accounts;
    final activeAccounts = allaccounts.where((e) => e.status == true).toList();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if ((_selectedPaymentMethod == 'Card' ||
              _selectedPaymentMethod == 'UPI') &&
          _selectedAccountId != null &&
          activeAccounts.any((a) => a.accountId == _selectedAccountId)) {
        setState(() {});
      }
    });

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xffF9F9F9),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: isTablet ? 6.h : 10.h,
              horizontal: 16.w,
            ),
            color: Colors.white,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _updateExpense,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isLoading
                    ? Colors.grey
                    : const Color(0xff75985E),
                minimumSize: Size(double.infinity, 33.h),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: _isLoading
                  ? SizedBox(
                      width: isTablet ? 15.w : 20.w,
                      height: isTablet ? 15.h : 20.h,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      'Update Expense',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ),
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(70.h),
          child: Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/bgexp.png"),
                fit: BoxFit.cover,
              ),
            ),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 10.h),
                  Row(
                    children: [
                      SizedBox(width: 16.w),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Image.asset(
                          'assets/images/white_back_button.png',
                          width: isTablet ? 20.w : 28.w,
                          height: isTablet ? 20.h : 28.h,
                          color: Colors.black,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              "Update Expense",
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: isTablet ? 8.sp : 14.sp,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              "Update the expense details",
                              style: TextStyle(
                                fontWeight: FontWeight.w400,
                                fontSize: isTablet ? 8.sp : 10.sp,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 16.w + 24.w),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 3.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(12.w),
                child: Row(
                  children: [
                    Text(
                      "Update Expense Details",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: isTablet ? 8.sp : 13.sp,
                        color: const Color(0xff383A41),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Padding(
                          padding: EdgeInsets.only(right: 8.w),
                          child: Image.asset(
                            "assets/images/date.png",
                            height: isTablet ? 10.h : 18.h,
                            width: isTablet ? 10.w : 18.w,
                          ),
                        ),
                        Expanded(
                          child: buildHyphenDatePickerField(
                            context: context,
                            label: "Date",
                            value: selectedDate,
                            allowFutureDates: false,
                            controller: dateController,
                            isRequired: true,
                            isTablet: isTablet,
                            onChanged: (picked) {
                              setState(() {
                                selectedDate = picked;
                                dateController.text =
                                    "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Padding(
                          padding: EdgeInsets.only(right: 8.w),
                          child: Image.asset(
                            "assets/images/expensecategory.png",
                            height: isTablet ? 8.sp : 18.h,
                            width: isTablet ? 8.sp : 18.w,
                          ),
                        ),
                        Expanded(
                          child: Consumer<ExpenseCategoryProvider>(
                            builder: (context, expenseProvider, child) {
                              final activeCategories = expenseProvider
                                  .expenseCategories
                                  .where((category) => category.status == true)
                                  .toList();
                              if (activeCategories != null &&
                                  !activeCategories.contains(
                                    selectedExpenseCategory,
                                  )) {
                                selectedExpenseCategory = null;
                              }

                              return buildHyphenNewDropdown<ExpenseCategory>(
                                label: "Expense Category",
                                hint: expenseProvider.isLoading
                                    ? "Loading..."
                                    : "Select Category",
                                value: selectedExpenseCategory,
                                items: activeCategories,
                                onChanged: expenseProvider.isLoading
                                    ? null
                                    : (ExpenseCategory? val) {
                                        setState(() {
                                          selectedExpenseCategory = val;
                                          expenseController.text =
                                              val?.expenseCategoryName ?? "";
                                        });
                                      },
                                getItemLabel: (val) => val.expenseCategoryName,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    _buildAmountField(),
                    _buildPaidAmountField(),
                    Row(
                      children: [
                        Padding(
                          padding: EdgeInsets.only(right: 8.w),
                          child: Image.asset(
                            "assets/images/date.png",
                            height: isTablet ? 10.h : 18.h,
                            width: isTablet ? 10.w : 18.w,
                          ),
                        ),

                        Expanded(
                          child: buildHyphenDatePickerField(
                            context: context,
                            label: "DueDate",
                            value: selectedDueDate,
                            allowFutureDates: true,
                            firstdate: selectedDate,
                            controller: dueDateController,
                            isTablet: isTablet,
                            onChanged: (picked) {
                              setState(() {
                                selectedDueDate = picked;
                                dueDateController.text =
                                    "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                              });
                            },
                          ),
                        ),
                        if (selectedDueDate != null)
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedDueDate = null;
                                dueDateController.clear();
                              });
                            },
                            child: Padding(
                              padding: EdgeInsets.only(left: 5.w),
                              child: Icon(
                                Icons.close,
                                size: isTablet ? 14.sp : 18.sp,
                                color: Colors.redAccent,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 8.h),
              // Payment Section
              _buildPaymentSection(activeAccounts),

              SizedBox(height: 8.h),

              // Attachment Section
              _buildAttachmentSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildHyphenNewDropdown<T>({
    required String label,
    required String hint,
    required T? value,
    required List<T> items,
    required void Function(T?)? onChanged,
    required String Function(T) getItemLabel,
    bool isRequired = false,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: ScreenUtil().screenWidth * 0.4),
          child: RichText(
            text: TextSpan(
              text: label,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 13.sp,
                color: const Color(0xff3A3C43),
                fontWeight: FontWeight.w400,
              ),
              children: [
                if (isRequired)
                  TextSpan(
                    text: ' *',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: isTablet ? 8.sp : 13.sp,
                    ),
                  ),
              ],
            ),
            softWrap: true,
          ),
        ),

        SizedBox(width: 2.w),

        Expanded(
          child: DropdownButtonHideUnderline(
            child: DropdownButton2<T>(
              value: value,

              isExpanded: true,
              iconStyleData: const IconStyleData(
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xff727A84),
                ),
              ),
              buttonStyleData: ButtonStyleData(
                height: isTablet ? 30.h : 31.h,
                padding: EdgeInsets.symmetric(horizontal: 2.w),
              ),
              dropdownStyleData: DropdownStyleData(
                maxHeight: 170.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.15),
                      spreadRadius: 1,
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
              menuItemStyleData: MenuItemStyleData(
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                height: 28.h,
              ),
              items: items
                  .map(
                    (item) => DropdownMenuItem<T>(
                      value: item,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          getItemLabel(item),
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 13.sp,
                            color: const Color(0xff383A41),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
              hint: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  hint,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 12.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF727A84),
                  ),
                ),
              ),
              selectedItemBuilder: (context) {
                return items.map((item) {
                  return Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      getItemLabel(item),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xff383A41),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  );
                }).toList();
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget buildHyphenDatePickerField({
    required BuildContext context,
    required String label,
    DateTime? value,
    DateTime? firstdate,
    required OnDateSelected onChanged,
    bool isTablet = false,
    bool isRequired = false,
    TextStyle? labelStyle,
    TextStyle? valueStyle,
    TextEditingController? controller,
    String Function(DateTime?)? displayTextBuilder,
    bool allowFutureDates = false,
  }) {
    String _getDisplayText(DateTime? date) {
      if (displayTextBuilder != null) {
        return displayTextBuilder(date) ?? '';
      }
      if (date == null) return '--Select Date--';

      String _pad(int n) => n < 10 ? '0$n' : '$n';
      return '${_pad(date.day)}-${_pad(date.month)}-${date.year}';
    }

    Future<void> _showDatePicker() async {
      final pickedDate = await showDatePicker(
        context: context,
        initialDate: value ?? DateTime.now(),
        firstDate: allowFutureDates ? firstdate! : DateTime(1900),
        lastDate: allowFutureDates ? DateTime(2100) : DateTime.now(),
        initialEntryMode: DatePickerEntryMode.calendarOnly,
        useRootNavigator: false,
        builder: (context, child) {
          return Center(
            child: SizedBox(
              height: 420.h,
              child: Transform.scale(
                scale: 0.85,
                child: Theme(
                  data: Theme.of(context).copyWith(
                    dialogBackgroundColor: Colors.white,
                    colorScheme: const ColorScheme.light(
                      primary: Color(0xFF75985E),
                      onPrimary: Colors.white,
                      onSurface: Colors.black,
                    ),
                  ),
                  child: child!,
                ),
              ),
            ),
          );
        },
      );

      if (pickedDate == null) return;
      final finalDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
      );
      controller?.text =
          "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
      onChanged(finalDateTime);
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style:
                labelStyle ??
                TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: const Color(0xff3A3C43),
                ),
            children: [
              if (isRequired)
                TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: isTablet ? 8.sp : 12.sp,
                  ),
                ),
            ],
          ),
        ),

        Expanded(
          child: GestureDetector(
            onTap: _showDatePicker,
            child: Container(
              padding: EdgeInsets.symmetric(
                vertical: isTablet ? 8.h : 12.h,
                horizontal: isTablet ? 1.w : 1.w,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    _getDisplayText(value),
                    style:
                        valueStyle ??
                        TextStyle(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6F7176),
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAmountField() {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Image.asset(
              'assets/images/amount_wallet.png',
              width: isTablet ? 10.w : 18.w,
              height: isTablet ? 10.h : 18.h,
            ),
            SizedBox(width: 8.w),
            Text(
              "Amount",
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 13.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF3A3C43),
              ),
            ),
          ],
        ),
        Container(
          width: 190.w,
          height: 40.h,
          alignment: Alignment.centerRight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () {
                  if (_focusNode.hasFocus) {
                    _focusNode.unfocus();
                  } else {
                    _focusNode.requestFocus();
                  }
                },
                child: Container(
                  width: 110.w,
                  height: 36.h,
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  decoration: const BoxDecoration(color: Colors.transparent),
                  child: IgnorePointer(
                    child: TextFormField(
                      focusNode: _focusNode,
                      controller: _amountController,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6F7176),
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d*'),
                        ),
                      ],
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 8.h),
                        border: InputBorder.none,
                        hintText: '--Enter Amount--',
                        hintStyle: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6F7176),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // SizedBox(width: 8.w),
              // Container(
              //   width: isTablet ? 20.w : 22.w,
              //   height: isTablet ? 20.h : 22.h,
              //   decoration: BoxDecoration(
              //     color: const Color(0xFFD0E0C5),
              //     borderRadius: BorderRadius.circular(isTablet ? 3.r : 5.r),
              //   ),
              //   child: Center(
              //     child: Text(
              //       '₹',
              //       style: TextStyle(
              //         fontSize: isTablet ? 8.sp : 12.sp,
              //         fontWeight: FontWeight.w600,
              //         color: Colors.black,
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaidAmountField() {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Image.asset(
              'assets/images/amount_wallet.png',
              width: isTablet ? 10.w : 18.w,
              height: isTablet ? 10.h : 18.h,
            ),
            SizedBox(width: 8.w),
            Text(
              "Paid Amount",
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 13.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF3A3C43),
              ),
            ),
          ],
        ),
        Container(
          width: 190.w,
          height: 40.h,
          alignment: Alignment.centerRight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () {
                  if (_paidamountfocusnode.hasFocus) {
                    _paidamountfocusnode.unfocus();
                  } else {
                    _paidamountfocusnode.requestFocus();
                  }
                },

                child: Container(
                  width: 110.w,
                  height: 36.h,
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  decoration: const BoxDecoration(color: Colors.transparent),
                  child: IgnorePointer(
                    child: TextFormField(
                      focusNode: _paidamountfocusnode,

                      controller: _paidAmountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textAlign: TextAlign.right,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d*'),
                        ),
                      ],
                      onChanged: (value) {
                        final entered = double.tryParse(value) ?? 0;
                        final maxAllowed = _getRemainingPayable();

                        if (entered > maxAllowed) {
                          // _paidAmountController.text = maxAllowed.toStringAsFixed(2);
                          // _paidAmountController.selection = TextSelection.fromPosition(
                          //   TextPosition(offset: _paidAmountController.text.length),
                          // );
                          ToastService.showError(
                            context,
                            "Paid amount cannot exceed remaining payable amount",
                          );
                        }
                      },
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6F7176),
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 8.h),
                        border: InputBorder.none,
                        hintText: '--Enter Amount--',
                      ),
                    ),
                  ),
                ),
              ),
              // SizedBox(width: 8.w),
              // Container(
              //   width: isTablet ? 20.w : 22.w,
              //   height: isTablet ? 20.h : 22.h,
              //   decoration: BoxDecoration(
              //     color: const Color(0xFFD0E0C5),
              //     borderRadius: BorderRadius.circular(isTablet ? 3.r : 5.r),
              //   ),
              //   child: Center(
              //     child: Text(
              //       '₹',
              //       style: TextStyle(
              //         fontSize: isTablet ? 8.sp : 12.sp,
              //         fontWeight: FontWeight.w600,
              //         color: Colors.black,
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentSection(final activeAccounts) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle("Payment Method"),
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildPaymentButton(
                iconPath: 'assets/images/cash.png',
                label: 'Cash',
                isSelected: _selectedPaymentMethod == 'Cash',
                onTap: () {
                  setState(() {
                    _selectedPaymentMethod = 'Cash';
                    _selectedAccountId = null;
                  });
                },
              ),
              _buildPaymentButton(
                iconPath: 'assets/images/card.png',
                label: 'Card',
                isSelected: _selectedPaymentMethod == 'Card',
                onTap: () {
                  setState(() {
                    _selectedPaymentMethod = 'Card';
                  });
                },
              ),
              _buildPaymentButton(
                label: 'UPI',
                isSelected: _selectedPaymentMethod == 'UPI',
                onTap: () {
                  setState(() {
                    _selectedPaymentMethod = 'UPI';
                  });
                },
              ),
            ],
          ),
          _selectedPaymentMethod == 'Card' || _selectedPaymentMethod == 'UPI'
              ? SizedBox(height: 10.h)
              : SizedBox.shrink(),
          if (_selectedPaymentMethod == 'Card' ||
              _selectedPaymentMethod == 'UPI') ...[
            RichText(
              text: TextSpan(
                text: "Account",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 14.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF383A41),
                ),
                children: [
                  TextSpan(
                    text: " *",
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: isTablet ? 8.sp : 14.sp,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            DropdownButtonHideUnderline(
              child: DropdownButton2<int>(
                isExpanded: true,
                value:
                    activeAccounts.any((a) => a.accountId == _selectedAccountId)
                    ? _selectedAccountId
                    : null,

                hint: Text(
                  "Select Account",
                  style: TextStyle(
                    fontSize: isTablet ? 9.sp : 14.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xff9CA3AF),
                  ),
                ),

                items: activeAccounts.map<DropdownMenuItem<int>>((acc) {
                  return DropdownMenuItem<int>(
                    value: acc.accountId,
                    child: Text(
                      "${acc.bankName} (${acc.bankAccountNo})",
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isTablet ? 9.sp : 14.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() => _selectedAccountId = val);
                },
                iconStyleData: const IconStyleData(
                  icon: Icon(Icons.keyboard_arrow_down),
                ),
                buttonStyleData: ButtonStyleData(
                  height: 30.h,
                  padding: EdgeInsets.zero,
                  decoration: BoxDecoration(
                    border: Border.all(color: Color(0xFFECECEC)),
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                ),
                dropdownStyleData: DropdownStyleData(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],

          SizedBox(height: 8.h),
          _sectionTitle("Notes"),
          SizedBox(height: 8.h),

          Container(
            width: double.infinity,
            height: 50.h,
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(4.r),
            ),
            child: TextField(
              focusNode: _notesfocusnode,
              controller: _notesController,
              maxLines: 2,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: "Write Notes",
                hintStyle: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF666666),
                ),
              ),
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 13.sp,
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _removeExistingDocument(Document doc) {
    setState(() {
      _existingDocuments.remove(doc);
      if (doc.docId != null) {
        _docIdsToDelete.add(doc.docId!);
      }
    });
  }

  Widget _buildAttachmentSection() {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle("Attachments"),
          SizedBox(height: 8.h),
          Column(
            children: [
              GestureDetector(
                onTap: () => _showImagePicker(context),
                child: CustomPaint(
                  painter: DashedBorderPainter(),
                  child: Container(
                    width: double.infinity,
                    height: isTablet ? 100.h : 120.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/images/upload.png',
                            width: isTablet ? 28.w : 35.w,
                            height: isTablet ? 28.h : 35.h,
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            "No Attachments Found",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF0B0B0B),
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Container(
                            width: isTablet ? 75.w : 88.w,
                            height: isTablet ? 26.h : 30.h,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6.r),
                              border: Border.all(
                                color: const Color(0xFF1FA155),
                                width: 1,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                "Add Receipt",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1FA155),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              if (_existingDocuments.isNotEmpty ||
                  _selectedFiles.isNotEmpty) ...[
                SizedBox(height: 12.h),

                ..._existingDocuments.map((doc) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: GestureDetector(
                      onTap: () {
                        _viewImage(BaseUrl.imageUrl + doc.document, isTablet);
                      },
                      child: Container(
                        padding: EdgeInsets.all(isTablet ? 10.w : 12.w),
                        decoration: BoxDecoration(
                          color: const Color(0xffF9F9F9),
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(color: const Color(0xffE9E9E9)),
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              'assets/images/file.png',
                              width: isTablet ? 20.w : 24.w,
                              height: isTablet ? 20.h : 24.h,
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Text(
                                path.basename(doc.document),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _removeExistingDocument(doc),
                              child: Image.asset(
                                'assets/images/trash.png',
                                width: isTablet ? 20.w : 24.w,
                                height: isTablet ? 20.h : 24.h,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),

                ..._selectedFiles.asMap().entries.map((entry) {
                  final index = entry.key;
                  final file = entry.value;

                  return Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: Container(
                      padding: EdgeInsets.all(isTablet ? 10.w : 12.w),
                      decoration: BoxDecoration(
                        color: const Color(0xffF9F9F9),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: const Color(0xffE9E9E9)),
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            'assets/images/file.png',
                            width: isTablet ? 20.w : 24.w,
                            height: isTablet ? 20.h : 24.h,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _selectedviewImage(file, isTablet),
                              child: Text(
                                path.basename(file.path),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _removeSelectedFile(index),
                            child: Image.asset(
                              'assets/images/trash.png',
                              width: isTablet ? 20.w : 24.w,
                              height: isTablet ? 20.h : 24.h,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openNetworkFile(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ToastService.showError(context, "Unable to open attachment");
    }
  }

  void _showImagePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (BuildContext bc) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Photo Library'),
                onTap: () {
                  _pickImage(ImageSource.gallery);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () async {
                  Navigator.of(context).pop();
                  await Future.delayed(const Duration(milliseconds: 300));

                  final cameras = await availableCameras();
                  if (cameras.isEmpty) {
                    ToastService.showError(context, "No camera available");
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CameraScreen(
                        onImageCaptured: (File imageFile) {
                          setState(() {
                            _selectedFiles.add(imageFile);
                          });
                        },
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.picture_as_pdf),
                title: const Text('Document (PDF)'),
                onTap: () {
                  _pickDocument();
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickDocument() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowMultiple: true,
        allowedExtensions: ['pdf', 'doc', 'docx'],
      );

      if (result != null) {
        setState(() {
          _selectedFiles.addAll(
            result.files.where((f) => f.path != null).map((f) => File(f.path!)),
          );
        });
      }
    } catch (e) {
      ToastService.showError(context, "Error picking document: $e");
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await ImagePicker().pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (pickedFile != null) {
        final file = File(pickedFile.path);
        await Future.delayed(Duration(milliseconds: 100));
        final fileExists = await file.exists();
        final fileSize = fileExists ? await file.length() : 0;

        if (fileExists && fileSize > 0) {
          setState(() {
            _selectedFiles.add(file);
          });
        } else {
          _tryAlternativeImageApproach(pickedFile);
        }
      } else {}
    } catch (e) {
      ToastService.showError(context, "Error picking image: $e");
    }
  }

  void _tryAlternativeImageApproach(XFile pickedFile) {
    setState(() {
      _selectedFiles.add(File(pickedFile.path));
    });
  }

  Widget _buildPaymentButton({
    String? iconPath,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100.w,
        height: isTablet ? 28.h : 32.h,
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF1FA155).withOpacity(0.1)
              : Colors.white,
          border: Border.all(
            color: isSelected
                ? const Color(0xFF1FA155)
                : const Color(0xFFDEDEE0),
            width: isSelected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(5.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (iconPath != null) ...[
              Image.asset(
                iconPath,
                width: isTablet ? 10.w : 18.w,
                height: isTablet ? 15.h : 17.h,
                color: isSelected
                    ? const Color(0xFF1FA155)
                    : const Color(0xFF626F8A),
              ),
              SizedBox(width: 6.w),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? const Color(0xFF1FA155)
                    : const Color(0xFF626F8A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    dateController.dispose();
    expenseController.dispose();
    _focusNode.dispose();
    _paidamountfocusnode.dispose();
    _notesfocusnode.dispose();

    super.dispose();
  }
}

class DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFB4B4B4)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const dashWidth = 6.0;
    const dashSpace = 6.0;

    final rect = RRect.fromLTRBR(
      0,
      0,
      size.width,
      size.height,
      const Radius.circular(8),
    );

    final path = Path()..addRRect(rect);
    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final start = metric.getTangentForOffset(distance)?.position;
        final end = metric.getTangentForOffset(distance + dashWidth)?.position;
        if (start != null && end != null) {
          canvas.drawLine(start, end, paint);
        }
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
