import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/constant.dart';
import '../../models/account/account_list_model.dart';
import '../../models/ota_payment_track/ota_payment_track_list_model.dart';
import '../../models/ota_payment_track/update_ota_payment_track_model.dart';
import '../../models/reports_model/ota_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../../providers/ota_payment_track/ota_payment_track_list_provider.dart';
import '../../providers/ota_payment_track/update_ota_payment_track_provider.dart';
import '../../providers/reports/ota_provider.dart';
import '../../widgets/new_label_fields.dart';

class UpdateOtaPaymentTrackScreen extends StatefulWidget {
  final OtaPaymentModel payment;

  const UpdateOtaPaymentTrackScreen({super.key, required this.payment});

  @override
  State<UpdateOtaPaymentTrackScreen> createState() =>
      _UpdateOtaPaymentTrackScreenState();
}

class _UpdateOtaPaymentTrackScreenState extends State<UpdateOtaPaymentTrackScreen> {

  final OtaModel _posOta = OtaModel(otaId: -101, otaName: 'POS - Indian Bank');
  final OtaModel _paytmOta = OtaModel(otaId: -102, otaName: 'Paytm');

  final _sourceController = TextEditingController();
  final _amountController = TextEditingController();
  final _remarksController = TextEditingController();
  final _dateController = TextEditingController();
  final TextEditingController _bankSearchController = TextEditingController();
  final FocusNode _bankSearchFocusNode = FocusNode();
  List<File> _selectedImages = [];
  DateTime? selectedDate;
  int? _selectedAccountId;
  final List<String> _paymentTypes = ["Credit", "Debit"];
  String? _selectedPaymentType;
  OtaModel? _selectedSource;
  bool _showSourceField = false;

  DateTime _selectedPaymentDate = DateTime.now();
  AccountModel? _selectedBankAccount;
  String? _selectedBankAccountId;
  bool _showBankAccountIdField = false;
  bool _showPaymentTypeField = false;
  List<int> _existingDocumentIds = [];

  @override
  void initState() {
    super.initState();

    final p = widget.payment;

    _sourceController.text = p.source;
    _amountController.text = p.amount.toStringAsFixed(0);
    _remarksController.text = p.remarks;
    _selectedPaymentType = p.paymentType;

    selectedDate = p.paymentDate;
    _selectedPaymentDate = p.paymentDate;
    _dateController.text =
        "${p.paymentDate.year}-${p.paymentDate.month.toString().padLeft(2, '0')}-${p.paymentDate.day.toString().padLeft(2, '0')}";
    _existingDocumentIds = widget.payment.documents
        .map((d) => d.otaPaymentDocumentId)
        .toList();

    _selectedAccountId = p.accountId;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final accountsProvider = Provider.of<AccountsListProvider>(
        context,
        listen: false,
      );
      final otaProvider = Provider.of<OtaProvider>(context, listen: false);

      accountsProvider.updateStatusFilter("Active", forceGetAll: true);
      await accountsProvider.fetchAccounts();
      await otaProvider.fetchOtaDropdown();

      final accountMatch = accountsProvider.accounts.firstWhere(
        (a) => a.accountId == p.accountId,
        orElse: () => accountsProvider.accounts.first,
      );

      OtaModel? matchedSource;

      final apiKey = _normalizeOta(widget.payment.source);

      if (apiKey == _normalizeOta(_posOta.otaName)) {
        matchedSource = _posOta;
      } else if (apiKey == _normalizeOta(_paytmOta.otaName)) {
        matchedSource = _paytmOta;
      } else {
        for (final ota in otaProvider.otas) {
          if (_normalizeOta(ota.otaName) == apiKey) {
            matchedSource = ota;
            break;
          }
        }
      }


      setState(() {
        _selectedBankAccount = accountMatch;
        _selectedAccountId = accountMatch.accountId;
        _selectedSource = matchedSource;
      });
    });
  }

  String _normalizeOta(String v) {
    return v
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z]'), '');
  }


  Widget _buildExistingDocumentsPreview() {
    bool isTablet = ScreenUtil().screenWidth > 600;

    if (widget.payment.documents.isEmpty) {
      return const SizedBox();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 12.h),
        Text(
          "Existing Images:",
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: widget.payment.documents.map((doc) {
            final imageUrl = BaseUrl.imageUrl + doc.documentPath;

            return Stack(
              children: [
                Container(
                  width: isTablet ? 60.w : 80.w,
                  height: isTablet ? 60.h : 80.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: const Color(0xFFEAECF0)),
                  ),
                  child: Image.network(imageUrl, fit: BoxFit.cover),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () =>
                        _removeExistingDocument(doc.otaPaymentDocumentId),
                    child: Container(
                      width: isTablet ? 14.w : 20.w,
                      height: isTablet ? 14.h : 20.h,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: isTablet ? 8 : 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  void _removeExistingDocument(int documentId) {
    setState(() {
      _existingDocumentIds.remove(documentId);
      widget.payment.documents.removeWhere(
        (d) => d.otaPaymentDocumentId == documentId,
      );
    });
  }

  Widget _buildImagePreview() {
    bool isTablet = ScreenUtil().screenWidth > 600;
    if (_selectedImages.isEmpty) {
      return Container();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 12.h),
        Text(
          "Selected Images:",
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF2D2D2D),
          ),
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: _selectedImages.asMap().entries.map((entry) {
            final index = entry.key;
            final file = entry.value;
            return Stack(
              children: [
                Container(
                  width: isTablet ? 60.w : 80.w,
                  height: isTablet ? 60.h : 80.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: const Color(0xFFEAECF0)),
                  ),
                  child: Image.file(
                    file,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[200],
                        child: const Icon(Icons.error),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () => _removeImage(index),
                    child: Container(
                      width: isTablet ? 14.w : 20.w,
                      height: isTablet ? 14.h : 20.h,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: isTablet ? 8 : 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  Future<void> _handleAddImages() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );

    if (result == null) return;

    setState(() {
      _selectedImages.addAll(
        result.files
            .where((file) => file.path != null)
            .map((file) => File(file.path!))
            .toList(),
      );
    });

    ToastService.showSuccess(context, 'Images added successfully.');
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Future<void> _updateOtaPayment() async {
    final provider = Provider.of<UpdateOtaPaymentProvider>(
      context,
      listen: false,
    );

    if (_selectedAccountId == null ||
        _selectedPaymentType == null ||
        _selectedSource == null ||
        _amountController.text.isEmpty) {
      ToastService.showError(context, 'Please fill all required fields');
      return;
    }

    final model = UpdateOtaPaymentModel(
      otaPaymentId: widget.payment.otaPaymentId,
      accountId: _selectedAccountId!,
      source: _selectedSource!.otaName,
      paymentDate: _selectedPaymentDate.toIso8601String(),
      amount: double.parse(_amountController.text),
      paymentType: _selectedPaymentType!,
      remarks: _remarksController.text.trim().isEmpty
          ? null
          : _remarksController.text.trim(),
    );

    final success = await provider.updateOtaPayment(
      model,
      _existingDocumentIds,
      _selectedImages,
    );

    if (!mounted) return;

    if (success) {
      final accountsProvider = Provider.of<OtaPaymentsListProvider>(
        context,
        listen: false,
      );
      accountsProvider.fetchOtaPayments();
      ToastService.showSuccess(
        context,
        provider.successMessage ?? "OTA Payment Updated successfully",
      );
      Navigator.pop(context, true);
    } else {
      ToastService.showSuccess(
        context,
        provider.errorMessage ?? "Failed to Update OTA Payment",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    const double fieldGap = 8.0;
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        return Scaffold(
          backgroundColor: const Color(0xFFF4F5F4),
          appBar: GradientAppBar(title: "Update OTA Payment"),
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: 18.w,
                vertical: isTablet ? 10.h : 18.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Modify existing OTA transaction records to maintain financial accuracy.",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      color: const Color(0xFF4A4A4A),
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: isTablet ? 10.h : 16.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: isTablet ? 10.h : 18.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Consumer<AccountsListProvider>(
                          builder: (context, provider, _) {
                            final accounts = provider.accounts;

                            return buildDropdownWithIconSearch<AccountModel>(
                              label: "Bank Account",
                              hint: "Select Bank Account",
                              value: _selectedBankAccount,
                              searchHint: "Search by name or account...",
                              isSearchable: true,
                              iconPath: 'assets/images/department.png',
                              items: accounts,
                              isRequired: true,
                              getItemLabel: (acc) {
                                final nick = acc.bankNickName?.trim();
                                return nick == null || nick.isEmpty
                                    ? acc.bankAccountNo
                                    : "${acc.bankAccountNo} ($nick)";
                              },
                              onChanged: (acc) {
                                setState(() {
                                  _selectedBankAccount = acc;
                                  _selectedAccountId = acc?.accountId;
                                });
                              },
                              searchController: _bankSearchController,
                              externalFocusNode: _bankSearchFocusNode,
                              showField: _showBankAccountIdField,
                              onTapToggle: () {
                                setState(() {
                                  _showBankAccountIdField =
                                      !_showBankAccountIdField;
                                });
                              },
                            );
                          },
                        ),
                        SizedBox(height: fieldGap.h),
                        Consumer<OtaProvider>(
                          builder: (context, provider, _) {
                            final List<OtaModel> transformedList = [];
                            bool hasWalkIn = false;

                            for (final ota in provider.otas) {
                              if (ota.otaName.toLowerCase() == 'walk-in' ||
                                  ota.otaName.toLowerCase() == 'walk in') {
                                hasWalkIn = true;
                                transformedList.add(_posOta);
                                transformedList.add(_paytmOta);
                              } else {
                                transformedList.add(ota);
                              }
                            }

                            OtaModel? safeValue = _selectedSource;

                            if (hasWalkIn &&
                                safeValue != null &&
                                (safeValue.otaName.toLowerCase() == 'walk-in' ||
                                    safeValue.otaName.toLowerCase() == 'walk in')) {
                              safeValue = null;
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted) {
                                  setState(() {
                                    _selectedSource = null;
                                  });
                                }
                              });
                            }

                            return buildDropdownWithIcon<OtaModel>(
                              label: "Source",
                              hint: "--Select Source--",
                              value: safeValue,
                              iconPath: 'assets/images/amount_wallet.png',
                              items: transformedList,
                              isRequired: true,
                              getItemLabel: (ota) => ota.otaName,
                              onChanged: (val) {
                                setState(() {
                                  _selectedSource = val;
                                });
                              },
                              showField: _showSourceField,
                              onTapToggle: () {
                                setState(() {
                                  _showSourceField = !_showSourceField;
                                });
                              },
                            );
                          },
                        ),

                        SizedBox(height: fieldGap.h),
                        buildDropdownWithIcon<String>(
                          label: "Payment Type",
                          hint: "Select",
                          value: _selectedPaymentType,
                          iconPath: 'assets/images/price.png',
                          items: _paymentTypes,
                          isRequired: true,
                          getItemLabel: (s) => s,
                          onChanged: (val) {
                            setState(() {
                              _selectedPaymentType = val;
                            });
                          },
                          showField: _showPaymentTypeField,
                          onTapToggle: () {
                            setState(() {
                              _showPaymentTypeField = !_showPaymentTypeField;
                            });
                          },
                        ),

                        Row(
                          children: [
                            Padding(
                              padding: EdgeInsets.only(right: 8.w),
                              child: Image.asset(
                                "assets/images/date.png",
                                height: isTablet ? 12.h : 19.h,
                                width: isTablet ? 12.w : 19.w,
                              ),
                            ),
                            Expanded(
                              child: buildHyphenDatePickerField(
                                context: context,
                                label: "Date",
                                isTablet: isTablet,
                                value: selectedDate,
                                controller: _dateController,
                                allowFutureDates: false,
                                isRequired: true,
                                onChanged: (picked) {
                                  setState(() {
                                    selectedDate = picked;
                                    _selectedPaymentDate = picked;
                                    _dateController.text =
                                        "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: fieldGap.h),
                        buildCommonDescriptionField(
                          controller: _remarksController,
                          label: "Remarks",
                          hint: "--Optional remarks--",
                          isRequired: false,
                        ),
                        SizedBox(height: fieldGap.h),

                        Text(
                          "Upload Images",
                          style: TextStyle(
                            color: Color(0xFF3A3C43),
                            fontWeight: FontWeight.w600,
                            fontSize: isTablet ? 8.sp : 12.sp,
                          ),
                        ),

                        SizedBox(height: fieldGap.h),
                        GestureDetector(
                          onTap: _handleAddImages,
                          child: Container(
                            width: double.infinity,
                            height: isTablet ? 30.h : 36.h,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: Color(0xFFEAECF0)),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    "assets/images/add_addtachment.png",
                                    height: isTablet ? 12.h : 15.h,
                                    width: isTablet ? 12.w : 15.w,
                                  ),
                                  SizedBox(width: 5.w),
                                  Text(
                                    "Add Images",
                                    style: TextStyle(
                                      color: const Color(0xFF75985E),
                                      fontWeight: FontWeight.w600,
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        _buildExistingDocumentsPreview(),
                        _buildImagePreview(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          bottomNavigationBar: _buildSaveBar(context),
        );
      },
    );
  }

  Widget buildHyphenDatePickerField({
    required BuildContext context,
    required String label,
    DateTime? value,
    DateTime? firstDate,
    required OnDateSelected onChanged,
    bool isTablet = false,
    bool isRequired = false,
    TextStyle? labelStyle,
    TextStyle? valueStyle,
    TextEditingController? controller,
    String Function(DateTime?)? displayTextBuilder,
    bool allowFutureDates =
        false, // Default to false (don't allow future dates)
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
      final DateTime now = DateTime.now();
      final DateTime lastDate = allowFutureDates ? DateTime(2100) : now;

      final DateTime initialFirstDate = firstDate ?? DateTime(1900);

      final DateTime effectiveFirstDate = initialFirstDate.isAfter(lastDate)
          ? lastDate
          : initialFirstDate;

      DateTime initialDate = value ?? now;
      if (!allowFutureDates && initialDate.isAfter(now)) {
        initialDate = now;
      }

      final pickedDate = await showDatePicker(
        context: context,
        initialDate: initialDate,
        firstDate: effectiveFirstDate,
        lastDate: lastDate,
        initialEntryMode: DatePickerEntryMode.calendarOnly,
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

      if (!allowFutureDates && pickedDate.isAfter(now)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Future dates are not allowed'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final finalDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
      );

      if (controller != null) {
        controller.text =
            "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
      }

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
                  fontSize: isTablet ? 8.sp : 13.5.sp,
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
                          fontSize: isTablet ? 8.sp : 12.5.sp,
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

  Widget _buildSaveBar(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Consumer<UpdateOtaPaymentProvider>(
      builder: (context, provider, child) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
              child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : GestureDetector(
                      onTap: _updateOtaPayment,
                      child: Container(
                        height: isTablet ? 30.h : 38.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFF75985E),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "Update OTA Payment",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: isTablet ? 8.sp : 14.sp,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
