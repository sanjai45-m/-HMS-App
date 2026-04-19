import 'dart:convert';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/laundry_service/selected_laundry_items.dart';
import 'package:hms_backoffice/views/new_reservation/signature.dart';
import 'package:provider/provider.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/helpers.dart';
import '../../models/laundry_service/create_laundry_service_model.dart';
import '../../models/laundry_vendor/laundry_vendor_response_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../../providers/laundry_service/create_laundry_service_provider.dart';
import '../../providers/laundry_vendor/laundry_vendor_provider.dart';
import '../../widgets/new_label_fields.dart';
import 'laundry_items_screen.dart';

class AddLaundryService extends StatefulWidget {
  const AddLaundryService({super.key});

  @override
  State<AddLaundryService> createState() => _AddLaundryServiceState();
}

class _AddLaundryServiceState extends State<AddLaundryService> {
  String selectedPayment = "Cash";
  final TextEditingController dateController = TextEditingController();
  final TextEditingController vendorController = TextEditingController();
  final TextEditingController dueDateController = TextEditingController();
  DateTime? selectedDate;
  DateTime? selectedDueDate;
  LaundryVendorItem? selectedVendor;
  List<Map<String, dynamic>> selectedItems = [];
  final TextEditingController discountController = TextEditingController();
  final TextEditingController _paidAmountController = TextEditingController();
  String? _selectedPaymentMethod;
  final TextEditingController _notesController = TextEditingController();
  String? selectedExpense;
  int? _selectedAccountid;
  final FocusNode _paidamountfocusnode = FocusNode();
  Uint8List? _laundryManSignatureBytes;

  double get subtotal {
    double total = 0;
    for (var item in selectedItems) {
      final price = (item["price"] ?? 0.0).toDouble();
      final qty = (item["quantity"] ?? 0).toInt();
      total += price * qty;
    }
    return total;
  }

  double get total {
    double discountPercent = double.tryParse(discountController.text) ?? 0.0;
    double discountAmount = subtotal * (discountPercent / 100);
    return subtotal - discountAmount;
  }

  double get balance {
    double payable = double.tryParse(_paidAmountController.text) ?? 0;
    double bal = total - payable;
    return bal < 0 ? 0 : bal;
  }

  bool get _shouldShowDueDate {
    final paid = double.tryParse(_paidAmountController.text) ?? 0;
    return paid < total;
  }

  @override
  void initState() {
    super.initState();

    selectedDate = DateTime.now();
    dateController.text =
        "${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}";

    discountController.addListener(() {
      setState(() {});
    });

    _paidAmountController.addListener(() {
      setState(() {});
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<LaundryVendorProvider>();

      if (provider.activeVendors.isEmpty && !provider.isActiveLoading) {
        provider.fetchLaundryVendors(statusType: "active");
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final provider = context.watch<AccountsListProvider>();
    final allaccounts = provider.accounts;
    final activeAccounts = allaccounts.where((e) => e.status == true).toList();
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xffF9F9F9),
        bottomNavigationBar: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          color: Colors.white,
          child: SafeArea(
            child: SizedBox(
              width: double.infinity,
              height: isTablet ? 30.h : 37.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF75985E),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),

                onPressed: () async {
                  final provider = context.read<CreateLaundryServiceProvider>();

                  if (selectedVendor == null || selectedDate == null) {
                    ToastService.showError(
                      context,
                      "Please fill all required fields",
                    );
                    return;
                  }

                  if (selectedItems.isEmpty) {
                    ToastService.showError(context, "Please add laundry items");
                    return;
                  }
                  final paidAmount =
                      double.tryParse(_paidAmountController.text) ?? 0;

                  if (paidAmount < total && selectedDueDate == null) {
                    ToastService.showError(
                      context,
                      "Due date is required when payment is pending",
                    );
                    return;
                  }

                  if (paidAmount > 0 && _selectedPaymentMethod == null) {
                    ToastService.showError(
                      context,
                      "Please select payment method",
                    );
                    return;
                  }
                  if (paidAmount > 0 &&
                      (_selectedPaymentMethod == 'Card' ||
                          _selectedPaymentMethod == 'UPI') &&
                      _selectedAccountid == null) {
                    ToastService.showError(
                      context,
                      "Please select account for ${_selectedPaymentMethod} payment",
                    );
                    return;
                  }
                  final items = selectedItems.map((item) {
                    return LaundryInvoiceItem(
                      laundryProductId: item["laundryProductId"],
                      quantity: item["quantity"],
                    );
                  }).toList();

                  final laundryManSignatureBase64 =
                      _laundryManSignatureBytes != null
                      ? "data:image/png;base64,${base64Encode(_laundryManSignatureBytes!)}"
                      : "";

                  final model = CreateLaundryInvoiceModel(
                    laundryVendorId: selectedVendor!.laundryVendorId,
                    laundryDate: selectedDate!,
                    dueDate: selectedDueDate,
                    paidAmount:
                        double.tryParse(_paidAmountController.text) ?? 0,
                    paymentMethod: _selectedPaymentMethod,
                    accountId: _selectedAccountid,
                    raisedBySignature: laundryManSignatureBase64,
                    remarks: _notesController.text,
                    items: items,
                  );

                  final success = await provider.createLaundryService(model);

                  if (success) {
                    ToastService.showSuccess(
                      context,
                      provider.successMessage ??
                          "Laundry invoice created successfully!",
                    );
                    Navigator.pop(context, true);
                  } else {
                    ToastService.showError(
                      context,
                      provider.errorMessage ??
                          "Failed to create laundry invoice.",
                    );
                  }
                },
                child: Text(
                  "Create Laundry Invoice",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 14.sp,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(isTablet ? 55.h : 70.h),
          child: Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/bgexp.png"),
                fit: BoxFit.cover,
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 10.w : 12.w,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: isTablet ? 4.h : 6.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Image.asset(
                            'assets/images/white_back_button.png',
                            width: isTablet ? 20.w : 28.w,
                            height: isTablet ? 20.h : 28.h,
                            color: Colors.black,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                "Create Laundry Service",
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: isTablet ? 8.sp : 14.sp,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: isTablet ? 1.h : 2.h),
                              Text(
                                "Fill all details to record a Laundry Invoice",
                                style: TextStyle(
                                  fontWeight: FontWeight.w400,
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: isTablet ? 32.w : 40.w),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(isTablet ? 8.w : 12.w),
                child: Row(
                  children: [
                    Text(
                      "Fill Laundry Details",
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
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 10.w : 14.w,
                  vertical: isTablet ? 8.h : 10.h,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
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
                            "assets/images/purvendor.png",
                            height: isTablet ? 10.h : 18.h,
                            width: isTablet ? 10.w : 18.w,
                          ),
                        ),
                        Expanded(
                          child: Consumer<LaundryVendorProvider>(
                            builder: (context, vendorProvider, child) {
                              final activeVendor = vendorProvider.activeVendors;
                              if (vendorProvider.isActiveLoading &&
                                  activeVendor.isEmpty) {
                                return buildHyphenNewDropdown<
                                  LaundryVendorItem
                                >(
                                  label: "Vendor",
                                  hint: "Loading vendors...",
                                  value: null,
                                  isRequired: true,
                                  items: const [],
                                  onChanged: null,
                                  getItemLabel: (val) => "",
                                );
                              }

                              if (!vendorProvider.isActiveLoading &&
                                  activeVendor.isEmpty) {
                                return buildHyphenNewDropdown<
                                  LaundryVendorItem
                                >(
                                  label: "Vendor",
                                  hint: "No vendors available",
                                  value: null,
                                  isRequired: true,
                                  items: const [],
                                  onChanged: null,
                                  getItemLabel: (val) => "",
                                );
                              }

                              return buildHyphenNewDropdown<LaundryVendorItem>(
                                label: "Vendor",
                                hint: "Select Vendor",
                                value: selectedVendor,
                                isRequired: true,
                                items: activeVendor,
                                onChanged: (LaundryVendorItem? val) {
                                  setState(() {
                                    selectedVendor = val;
                                    vendorController.text =
                                        val?.vendorName ?? "";
                                  });
                                },
                                getItemLabel: (val) => val.vendorName,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Padding(
                          padding: EdgeInsets.only(right: 8.w),
                          child: Image.asset(
                            "assets/images/purdate.png",
                            height: isTablet ? 14.h : 18.h,
                            width: isTablet ? 14.w : 18.w,
                          ),
                        ),
                        Expanded(
                          child: buildHyphenDatePickerFields(
                            context: context,
                            label: "Date",
                            value: selectedDate,
                            isRequired: true,
                            isTablet: isTablet,
                            controller: dateController,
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
                    _buildPaidAmountField(),
                    _shouldShowDueDate
                        ? Row(
                            children: [
                              Padding(
                                padding: EdgeInsets.only(right: 8.w),
                                child: Image.asset(
                                  "assets/images/date.png",
                                  height: isTablet ? 12.h : 18.h,
                                  width: isTablet ? 12.w : 18.w,
                                ),
                              ),
                              Expanded(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: buildHyphenDatePickerField(
                                        context: context,
                                        label: "Due Date",
                                        isTablet: isTablet,
                                        firstdate: selectedDate,
                                        allowFutureDates: true,
                                        value: selectedDueDate,
                                        controller: dueDateController,
                                        isRequired: true,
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
                              ),
                            ],
                          )
                        : Container(),
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              Container(
                padding: EdgeInsets.all(isTablet ? 10.w : 12.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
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
                    Text(
                      "Items",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),

                    SizedBox(height: 8.h),
                    if (selectedItems.isEmpty)
                      GestureDetector(
                        onTap: () async {
                          final result = await pushFast(
                            context,
                            LaundryItemsScreen(existingItems: selectedItems),
                            ms: 100,
                          );

                          if (result != null &&
                              result is List<Map<String, dynamic>>) {
                            setState(() {
                              selectedItems = result;
                            });
                          }
                        },
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            vertical: isTablet ? 7.h : 9.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xffF0F6F0),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              "ADD ITEMS",
                              style: TextStyle(
                                color: Color(0xff2F9A48),
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (selectedItems.isNotEmpty) ...[
                      SelectedLaundryItemsWidget(
                        selectedItems: selectedItems,
                        onIncrease: (index) {
                          setState(() {
                            final item = Map<String, dynamic>.from(
                              selectedItems[index],
                            );
                            item["quantity"] = (item["quantity"] ?? 0) + 1;
                            selectedItems[index] = item;
                          });
                        },

                        onDecrease: (index) {
                          setState(() {
                            final item = Map<String, dynamic>.from(
                              selectedItems[index],
                            );

                            if ((item["quantity"] ?? 1) > 1) {
                              item["quantity"] = item["quantity"] - 1;
                              selectedItems[index] = item;
                            } else {
                              selectedItems.removeAt(index);
                            }
                          });
                        },

                        onAddMore: () async {
                          final result = await pushFast(
                            context,
                            LaundryItemsScreen(existingItems: selectedItems),
                            ms: 100,
                          );
                          if (result != null &&
                              result is List<Map<String, dynamic>>) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              setState(() {
                                final newIds = result
                                    .map((e) => e["laundryProductId"])
                                    .toSet();

                                selectedItems.removeWhere(
                                  (old) =>
                                      !newIds.contains(old["laundryProductId"]),
                                );
                                for (var newItem in result) {
                                  final existingIndex = selectedItems
                                      .indexWhere(
                                        (item) =>
                                            item["laundryProductId"] ==
                                            newItem["laundryProductId"],
                                      );
                                  if (existingIndex >= 0) {
                                    selectedItems[existingIndex] = newItem;
                                  } else {
                                    selectedItems.add(newItem);
                                  }
                                }
                              });
                            });
                          }
                        },
                        total: total,
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 8.h),
              _buildPaymentSection(activeAccounts),
              SizedBox(height: 8.h),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Digital Signature",
                    style: TextStyle(
                      color: const Color(0xFF121319),
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  _laundryManSignatureBytes == null
                      ? InkWell(
                          onTap: () {
                            pushFast(
                              context,
                              SignatureCaptureScreen(
                                onSignatureDone: (Uint8List bytes) {
                                  setState(() {
                                    _laundryManSignatureBytes = bytes;
                                  });
                                },
                              ),
                              ms: 100,
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: const Color(0xFFEBEBEB),
                              ),
                              borderRadius: BorderRadius.circular(5.r),
                              color: Colors.white,
                            ),
                            child: Row(
                              children: [
                                Image.asset(
                                  "assets/images/signature.png",
                                  height: isTablet ? 18.h : 22.h,
                                  width: isTablet ? 20.w : 26.w,
                                ),
                                SizedBox(width: 10.w),
                                Text(
                                  "Add Digital Signature",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.5.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xff374151),
                                  ),
                                ),
                                const Spacer(),
                                Image.asset(
                                  "assets/images/add.png",
                                  height: isTablet ? 14.h : 22.h,
                                  width: isTablet ? 14.w : 22.w,
                                  color: const Color(0xff475CB2),
                                ),
                              ],
                            ),
                          ),
                        )
                      : Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 6.w : 8.w,
                            vertical: isTablet ? 4.h : 6.h,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5.r),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                            color: Colors.white,
                          ),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () => _showSignaturePreview(context),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(7.r),
                                    border: Border.all(
                                      color: Color(0xffEBEBEB),
                                      width: 0.8.w,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(7.r),
                                    child: Image.memory(
                                      _laundryManSignatureBytes!,
                                      height: isTablet ? 24.h : 32.h,
                                      width: isTablet ? 28.w : 38.w,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 5.w),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => _showSignaturePreview(context),
                                  child: Text(
                                    "signature.png",
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 14.sp,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xff111827),
                                    ),
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _laundryManSignatureBytes = null;
                                  });
                                },
                                child: Image.asset(
                                  "assets/images/resclose.png",
                                  height: isTablet ? 16.h : 22.h,
                                  width: isTablet ? 16.w : 22.w,
                                  color: const Color(0xffEB5569),
                                ),
                              ),
                            ],
                          ),
                        ),
                ],
              ),
              SizedBox(height: 22.h),
            ],
          ),
        ),
      ),
    );
  }

  void _showSignaturePreview(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          insetPadding: EdgeInsets.all(20.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              color: Colors.white,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Signature Preview",
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 15.h),
                Image.memory(
                  _laundryManSignatureBytes!,
                  width: double.infinity,
                  height: 200.h,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: 15.h),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      "Close",
                      style: TextStyle(
                        color: Color(0xff475CB2),
                        fontSize: 14.sp,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPaymentSection(final activeAccounts) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTablet ? 8.w : 10.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Payment Method",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 14.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF383A41),
            ),
          ),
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
                    if (_selectedPaymentMethod == 'Cash') {
                      _selectedPaymentMethod = null;
                      _selectedAccountid = null;
                    } else {
                      _selectedPaymentMethod = 'Cash';
                      _selectedAccountid = null;
                    }
                  });
                },
              ),
              _buildPaymentButton(
                iconPath: 'assets/images/card.png',
                label: 'Card',
                isSelected: _selectedPaymentMethod == 'Card',
                onTap: () {
                  setState(() {
                    if (_selectedPaymentMethod == 'Card') {
                      _selectedPaymentMethod = null;
                      _selectedAccountid = null;
                    } else {
                      _selectedPaymentMethod = 'Card';
                    }
                  });
                },
              ),
              _buildPaymentButton(
                label: 'UPI',
                isSelected: _selectedPaymentMethod == 'UPI',
                onTap: () {
                  setState(() {
                    if (_selectedPaymentMethod == 'UPI') {
                      _selectedPaymentMethod = null;
                      _selectedAccountid = null;
                    } else {
                      _selectedPaymentMethod = 'UPI';
                    }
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
            DropdownButtonHideUnderline(
              child: DropdownButton2<int>(
                isExpanded: true,
                value: _selectedAccountid,
                hint: Text(
                  "Select Account",
                  style: TextStyle(
                    fontSize: 14.sp,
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
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() => _selectedAccountid = val);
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
          buildCommonDescriptionField(
            controller: _notesController,
            label: "Notes",
            hint: "Write Notes",
            isRequired: false,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentButton({
    String? iconPath,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: isTablet ? 80.w : 90.w,
        height: isTablet ? 28.h : 32.h,
        padding: EdgeInsets.symmetric(horizontal: isTablet ? 8.w : 10.w),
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
                width: isTablet ? 15.w : 18.w,
                height: isTablet ? 10.h : 17.h,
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
                color: const Color(0xFF626F8A),
              ),
            ),
          ],
        ),
      ),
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
              width: isTablet ? 8.sp : 18.w,
              height: isTablet ? 8.sp : 18.h,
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
          height: 30.h,
          alignment: Alignment.centerRight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 60.w),
              GestureDetector(
                onTap: () {
                  if (_paidamountfocusnode.hasFocus) {
                    _paidamountfocusnode.unfocus();
                  } else {
                    _paidamountfocusnode.requestFocus();
                  }
                },
                child: Container(
                  width: 130.w,
                  height: isTablet ? 25.h : 36.h,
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
                        final paid = double.tryParse(value) ?? 0;

                        if (paid > total) {
                          ToastService.showError(
                            context,
                            "Paid amount cannot be greater than total amount",
                          );

                          _paidAmountController.text = total.toStringAsFixed(2);
                          _paidAmountController.selection =
                              TextSelection.fromPosition(
                                TextPosition(
                                  offset: _paidAmountController.text.length,
                                ),
                              );
                          return;
                        }

                        if (paid >= total) {
                          selectedDueDate = null;
                          dueDateController.clear();
                        }

                        setState(() {});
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
                        // hintText: '--Enter Paid Amount--',
                        labelText: "--Enter Amount--",
                        alignLabelWithHint: true,
                        floatingLabelBehavior: FloatingLabelBehavior.never,
                        labelStyle: AppTextStyles.baseTextStyle().copyWith(
                          fontSize: isTablet ? 7.sp : 12.sp,
                          height: 1.0,
                          color: const Color(0xff727A84),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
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
                          fontSize: isTablet ? 8.sp : 12.sp,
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
}
