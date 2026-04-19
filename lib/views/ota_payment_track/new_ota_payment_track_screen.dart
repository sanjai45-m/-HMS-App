import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../models/account/account_list_model.dart';
import '../../models/ota_payment_track/create_ota_payment_track_model.dart';
import '../../models/reports_model/ota_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../../providers/ota_payment_track/create_ota_payment_track_provider.dart';
import '../../providers/ota_payment_track/ota_payment_track_list_provider.dart';
import '../../providers/reports/ota_provider.dart';
import '../../widgets/new_label_fields.dart';

class NewOtaPaymentTrackScreen extends StatefulWidget {
  const NewOtaPaymentTrackScreen({super.key});

  @override
  State<NewOtaPaymentTrackScreen> createState() =>
      _NewOtaPaymentTrackScreenState();
}

class _NewOtaPaymentTrackScreenState extends State<NewOtaPaymentTrackScreen> {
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

  DateTime _selectedPaymentDate = DateTime.now();
  AccountModel? _selectedBankAccount;
  OtaModel? _selectedSource;
  String? _selectedBankAccountId;
  bool _showBankAccountIdField = false;
  bool _showPaymentTypeField = false;
  bool _showSourceField = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final accountsProvider = Provider.of<AccountsListProvider>(
        context,
        listen: false,
      );
      final otaProvider = Provider.of<OtaProvider>(context, listen: false);

      accountsProvider.updateStatusFilter("Active", forceGetAll: true);
      accountsProvider.fetchAccounts();
      otaProvider.fetchOtaDropdown();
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

  Future<void> _saveOtaPayment() async {
    final provider = Provider.of<CreateOtaPaymentProvider>(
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

    final model = CreateOtaPaymentModel(
      accountId: _selectedAccountId!,
      source: _selectedSource!.otaName,
      paymentDate: _selectedPaymentDate.toIso8601String(),
      amount: double.tryParse(_amountController.text) ?? 0,
      paymentType: _selectedPaymentType!,
      remarks: _remarksController.text.isEmpty ? null : _remarksController.text,
    );

    final success = await provider.createOtaPayment(model, _selectedImages);

    if (!mounted) return;

    if (success) {
      final accountsProvider = Provider.of<OtaPaymentsListProvider>(
        context,
        listen: false,
      );
      accountsProvider.fetchOtaPayments();
      ToastService.showSuccess(
        context,
        provider.successMessage ?? "OTA Payment created successfully",
      );
      Navigator.pop(context, true);
    } else {
      ToastService.showSuccess(
        context,
        provider.errorMessage ?? "Failed to create OTA Payment",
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
          appBar: GradientAppBar(title: "Add OTA Payment"),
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
                    "Log OTA financial transactions for accurate accounting.",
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
                              isSearchable: true,
                              searchHint: "Search by name or account...",
                              value: _selectedBankAccount,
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
                              showField: _showBankAccountIdField,
                              onTapToggle: () {
                                setState(() {
                                  _showBankAccountIdField =
                                      !_showBankAccountIdField;
                                });
                              },
                              searchController: _bankSearchController,
                              externalFocusNode: _bankSearchFocusNode,
                            );
                          },
                        ),
                        SizedBox(height: fieldGap.h),
                        Consumer<OtaProvider>(
                          builder: (context, provider, _) {
                            final List<OtaModel> transformedList = [];
                            bool hasWalkIn = false;
                            String normalize(String v) =>
                                v.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
                            for (final ota in provider.otas) {
                              if (normalize(ota.otaName) == 'walkin') {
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
                              hint: "--Enter Source--",
                              value: safeValue,
                              iconPath: 'assets/images/amount_wallet.png',
                              items: transformedList,
                              isRequired: true,
                              getItemLabel: (acc) => acc.otaName,
                              onChanged: (acc) {
                                setState(() {
                                  _selectedSource = acc;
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
                        buildLabelFieldWithIcon(
                          label: "Amount",
                          hint: "--Enter Amount--",
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          iconPath: 'assets/images/cash.png',
                          isRequired: true,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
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
                                allowFutureDates: false,
                                context: context,
                                label: "Date",
                                isTablet: isTablet,
                                value: selectedDate,
                                controller: _dateController,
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
    return Consumer<CreateOtaPaymentProvider>(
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
                      onTap: _saveOtaPayment,
                      child: Container(
                        height: isTablet ? 30.h : 38.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFF75985E),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "Save OTA Payment",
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
