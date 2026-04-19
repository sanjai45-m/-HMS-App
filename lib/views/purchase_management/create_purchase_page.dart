import 'dart:io';

import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/purchase_management/create_vendor_screen.dart';
import 'package:hms_backoffice/views/purchase_management/selected_items_widget.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:provider/provider.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/auth_utils.dart';
import '../../core/utils/helpers.dart';
import '../../models/purchase/create_purchase_request_model.dart';
import '../../models/vendor/vendor_list_response_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../../providers/purchase/create_purchase_provider.dart';
import '../../providers/vendor/vendor_list_provider.dart';
import '../../widgets/expenses/camera_screen.dart';
import '../../widgets/new_label_fields.dart';
import '../expenses/addexpense_screen.dart';
import 'items_list_inpurchase_page.dart';

class CreatePurchasePage extends StatefulWidget {
  const CreatePurchasePage({super.key});

  @override
  State<CreatePurchasePage> createState() => _CreatePurchasePageState();
}

class _CreatePurchasePageState extends State<CreatePurchasePage> {
  String selectedPayment = "Cash";
  final TextEditingController invoiceController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController vendorController = TextEditingController();
  final TextEditingController dueDateController = TextEditingController();
  DateTime? selectedDate;
  DateTime? selectedDueDate;
  VendorItem? selectedVendor;
  List<Map<String, dynamic>> selectedItems = [];
  final TextEditingController discountController = TextEditingController();
  final TextEditingController payableController = TextEditingController();
  String _selectedPaymentMethod = "Cash";
  final TextEditingController _notesController = TextEditingController();
  String? selectedExpense;
  File? _selectedFile;
  String? _selectedFileName;
  int? _selectedAccountid;
  double get subtotal {
    double total = 0;
    for (var item in selectedItems) {
      final double subtotal =
          (item["subtotal"] ?? ((item["rate"] ?? 0.0) * (item["count"] ?? 0)));
      final double taxAmount = (item["taxAmount"] ?? 0.0);
      total += subtotal + taxAmount;
    }
    return total;
  }

  double get total {
    double discountPercent = double.tryParse(discountController.text) ?? 0.0;
    double discountAmount = subtotal * (discountPercent / 100);
    return subtotal - discountAmount;
  }

  double get balance {
    double payable = double.tryParse(payableController.text) ?? 0;
    double bal = total - payable;
    return bal < 0 ? 0 : bal;
  }

  Future<void> _handleAddReceipt() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowMultiple: false,
      allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
    );

    if (result == null) return;

    final file = result.files.single;
    if (file.path == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selected file path is not available.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    setState(() {
      _selectedFile = File(file.path!);
      _selectedFileName = file.name;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Attachment added.'),
        backgroundColor: Color(0xFF1FA155),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _removeSelectedFile() {
    setState(() {
      _selectedFile = null;
      _selectedFileName = null;
    });
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<VendorListProvider>(context, listen: false);
      provider.filterActiveVendors();
    });

    discountController.addListener(() {
      setState(() {});
    });

    payableController.addListener(() {
      setState(() {});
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
                  final provider = Provider.of<CreatePurchaseProvider>(
                    context,
                    listen: false,
                  );
                  final userId = await AuthUtils.getUserId();

                  if (selectedVendor == null ||
                      selectedDate == null ||
                      selectedDueDate == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Please fill all required fields and add items.",
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  if (selectedItems.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Please Add Items."),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  final purchaseDetails = selectedItems.map((item) {
                    return PurchaseDetail(
                      itemId: item["id"],
                      quantity: item["count"],
                      measurementId: item["measurementId"] ?? 0,
                      isDiscountPercentage:
                          item["isDiscountPercentage"] ?? false,
                      discount: (item["discount"] ?? 0.0).toDouble(),
                      taxId: item["taxId"],
                      taxPercentage: (item["taxPercentage"] ?? 0.0).toDouble(),
                      unitCost: (item["rate"] ?? 0).toDouble(),
                      totalCost: (item["totalAmount"] ?? 0.0).toDouble(),
                      description: item["description"] ?? '',
                    );
                  }).toList();

                  final purchaseModel = CreatePurchaseModel(
                    purchaseDate: selectedDate!.toIso8601String(),
                    dueDate: selectedDueDate!.toIso8601String(),
                    purchaseDetails: purchaseDetails,
                    totalCost: total,
                    vendorId: selectedVendor!.vendorId,
                    subTotal: subtotal,
                    discountPercentage:
                        double.tryParse(discountController.text) ?? 0.0,
                    notes: _notesController.text,
                    documents: _selectedFile != null
                        ? [_selectedFile!.path]
                        : [],
                    userId: userId!,
                    paymentMethod: _selectedPaymentMethod,
                    paidAmount: double.tryParse(payableController.text) ?? 0.0,
                  );

                  final success = await provider.createPurchase(
                    purchaseModel,
                    _selectedFile,
                  );
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          provider.successMessage ??
                              "Purchase created successfully!",
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                    Navigator.pop(context, true);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          provider.errorMessage ?? "Failed to create purchase.",
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: Text(
                  "Record Expenses",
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
                                "Create Purchase",
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: isTablet ? 8.sp : 14.sp,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: isTablet ? 1.h : 2.h),
                              Text(
                                "Fill all details to record an Purchase",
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
                      "Fill Purchase Details",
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
                            height: isTablet ? 14.h : 18.h,
                            width: isTablet ? 14.w : 18.w,
                          ),
                        ),
                        Expanded(
                          child: _buildVendorDropdownWithBottomSheet(
                            label: "Vendor",
                            hint: "Select Vendor",
                            value: selectedVendor,
                            onChanged: (val) {
                              setState(() {
                                selectedVendor = val;
                                vendorController.text = val?.companyName ?? "";
                              });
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
                            label: "Due Date",
                            allowFutureDates: true,
                            dateOnly: true,
                            hintText: "--Due Date--",
                            value: selectedDueDate,
                            isRequired: true,
                            isTablet: isTablet,
                            controller: dueDateController,
                            onChanged: (picked) {
                              setState(() {
                                selectedDueDate = picked;
                                dueDateController.text =
                                    "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                              });
                            },
                          ),
                        ),
                      ],
                    ),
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
                            ItemsListInPurchasePage(
                              existingItems: selectedItems,
                            ),
                            ms: 100,
                          );
                          if (result != null &&
                              result is List<Map<String, dynamic>>) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              setState(() {
                                final newIds = result
                                    .map((e) => e["id"])
                                    .toSet();
                                selectedItems.removeWhere(
                                  (old) => !newIds.contains(old["id"]),
                                );

                                for (var newItem in result) {
                                  final existingIndex = selectedItems
                                      .indexWhere(
                                        (item) => item["id"] == newItem["id"],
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
                      SelectedItemsWidget(
                        selectedItems: selectedItems,
                        onIncrease: (index) {
                          setState(() {
                            final item = selectedItems[index];
                            item["count"]++;

                            final double rate = (item["rate"] ?? 0.0)
                                .toDouble();
                            final double gst =
                                (item["taxPercentage"] ?? item["gst"] ?? 0.0)
                                    .toDouble();
                            final double discount = (item["discount"] ?? 0.0)
                                .toDouble();
                            final bool isDiscountPercentage =
                                item["isDiscountPercentage"] ?? true;

                            final double base = rate * item["count"];
                            final double discountAmt = isDiscountPercentage
                                ? base * (discount / 100)
                                : discount;
                            final double subtotal = base - discountAmt;
                            final double taxAmount = subtotal * (gst / 100);

                            item["subtotal"] = subtotal;
                            item["taxAmount"] = taxAmount;
                            item["totalAmount"] = subtotal + taxAmount;
                          });
                        },

                        onDecrease: (index) {
                          setState(() {
                            final item = selectedItems[index];
                            if (item["count"] > 1) {
                              item["count"]--;

                              final double rate = (item["rate"] ?? 0.0)
                                  .toDouble();
                              final double gst =
                                  (item["taxPercentage"] ?? item["gst"] ?? 0.0)
                                      .toDouble();
                              final double discount = (item["discount"] ?? 0.0)
                                  .toDouble();
                              final bool isDiscountPercentage =
                                  item["isDiscountPercentage"] ?? true;

                              final double base = rate * item["count"];
                              final double discountAmt = isDiscountPercentage
                                  ? base * (discount / 100)
                                  : discount;
                              final double subtotal = base - discountAmt;
                              final double taxAmount = subtotal * (gst / 100);

                              item["subtotal"] = subtotal;
                              item["taxAmount"] = taxAmount;
                              item["totalAmount"] = subtotal + taxAmount;
                            } else {
                              selectedItems.removeAt(index);
                            }
                          });
                        },

                        onAddMore: () async {
                          final result = await pushFast(
                            context,
                            ItemsListInPurchasePage(
                              existingItems: selectedItems,
                            ),
                            ms: 100,
                          );
                          if (result != null &&
                              result is List<Map<String, dynamic>>) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              setState(() {
                                final newIds = result
                                    .map((e) => e["id"])
                                    .toSet();
                                selectedItems.removeWhere(
                                  (old) => !newIds.contains(old["id"]),
                                );

                                for (var newItem in result) {
                                  final existingIndex = selectedItems
                                      .indexWhere(
                                        (item) => item["id"] == newItem["id"],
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
                        subtotal: subtotal,
                        discountController: discountController,
                        payableController: payableController,
                        total: total,
                        balance: balance,
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 8.h),
              _buildPaymentSection(activeAccounts),
              SizedBox(height: 8.h),
              _buildAttachmentSection(),
              SizedBox(height: 22.h),
            ],
          ),
        ),
      ),
    );
  }

  void _showVendorBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (_) {
        final width = MediaQuery.of(context).size.width;
        final height = MediaQuery.of(context).size.height;
        final isTablet = ScreenUtil().screenWidth > 600;

        return ChangeNotifierProvider(
          create: (_) => VendorListProvider()..fetchVendors(),
          child: Consumer<VendorListProvider>(
            builder: (context, vendorProvider, _) {
              final vendors = vendorProvider.vendors;

              return Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Stack(
                  alignment: Alignment.topCenter,
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Positioned(
                      top: -55.h,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: isTablet ? 35.w : 45.w,
                          height: isTablet ? 35.h : 45.h,
                          decoration: const BoxDecoration(
                            color: Color(0xFF484640),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Icon(
                              Icons.close,
                              color: Colors.white,
                              size: isTablet ? 12.sp : 16.sp,
                              weight: 700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SafeArea(
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 14.w : 18.w,
                          vertical: isTablet ? 12.h : 15.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(13.r),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12.withOpacity(0.07),
                              blurRadius: 12,
                              offset: const Offset(0, -2),
                            ),
                          ],
                        ),
                        child: SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Image.asset(
                                        'assets/images/vendor.png',
                                        width: isTablet ? 15.w : 20.w,
                                        height: isTablet ? 15.h : 20.h,
                                        fit: BoxFit.contain,
                                      ),
                                      SizedBox(width: 6.w),
                                      Text(
                                        "Vendor",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 13.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black,
                                          height: 1.0,
                                        ),
                                      ),
                                    ],
                                  ),
                                  GestureDetector(
                                    onTap: () async {
                                      final result = await pushFast(
                                        context,
                                        CreateVendorScreen(),
                                        ms: 100,
                                      );
                                      if (result == true) {
                                        vendorProvider.fetchVendors();
                                      }
                                    },
                                    child: Image.asset(
                                      'assets/images/add_green.png',
                                      height: isTablet ? 20.h : 25.h,
                                      width: isTablet ? 20.w : 25.w,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 10.h),
                              SizedBox(
                                height: 30.h,
                                child: TextField(
                                  onChanged: (val) {
                                    vendorProvider.setSearch(val);
                                    vendorProvider.fetchVendors();
                                  },
                                  decoration: InputDecoration(
                                    prefixIcon: Padding(
                                      padding: EdgeInsets.all(7.w),
                                      child: Image.asset(
                                        "assets/images/search.png",
                                        width: 20.w,
                                        height: 20.h,
                                        fit: BoxFit.contain,
                                        color: const Color(0xff4C4C4C),
                                      ),
                                    ),
                                    hintText: "Search",
                                    hintStyle: TextStyle(
                                      color: Color(0xff252020),
                                      fontSize: isTablet ? 8.sp : 14.sp,
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFFF4F4F4),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 0,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(6),
                                      borderSide: BorderSide.none,
                                    ),
                                    prefixIconConstraints: BoxConstraints(
                                      minWidth: 40.w,
                                      minHeight: 40.h,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 10.h),

                              if (vendorProvider.isLoading)
                                const Padding(
                                  padding: EdgeInsets.all(20),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: Color(0xFF75985E),
                                    ),
                                  ),
                                )
                              else if (vendorProvider.errorMessage != null)
                                Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Text(
                                    vendorProvider.errorMessage!,
                                    style: const TextStyle(color: Colors.red),
                                  ),
                                )
                              else if (vendors.isEmpty)
                                Column(
                                  children: [
                                    Image.asset(
                                      "assets/images/no_purchase_log.png",
                                      height: 150.h,
                                      width: 150.w,
                                    ),
                                    Text(
                                      "No Vendors Found",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                      ),
                                    ),
                                  ],
                                )
                              else
                                SizedBox(
                                  height: height * 0.4,
                                  child: Builder(
                                    builder: (_) {
                                      if (vendorProvider.isLoading) {
                                        return const Center(
                                          child: CircularProgressIndicator(
                                            color: Color(0xFF75985E),
                                          ),
                                        );
                                      } else if (vendorProvider.errorMessage !=
                                          null) {
                                        return Center(
                                          child: Text(
                                            vendorProvider.errorMessage!,
                                            style: const TextStyle(
                                              color: Colors.red,
                                            ),
                                          ),
                                        );
                                      } else if (vendors.isEmpty) {
                                        return SingleChildScrollView(
                                          physics:
                                              const AlwaysScrollableScrollPhysics(),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              SizedBox(height: height * 0.05),
                                              Image.asset(
                                                "assets/images/no_purchase_log.png",
                                                height: 150.h,
                                                width: 150.w,
                                              ),
                                              SizedBox(height: 8.h),
                                              Text(
                                                "No Vendors Found",
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 13.sp,
                                                  color: const Color(
                                                    0xff383A41,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      } else {
                                        return NotificationListener<
                                          ScrollNotification
                                        >(
                                          onNotification: (scrollInfo) {
                                            if (!vendorProvider.isLoading &&
                                                vendorProvider.hasMore &&
                                                scrollInfo.metrics.pixels ==
                                                    scrollInfo
                                                        .metrics
                                                        .maxScrollExtent) {
                                              vendorProvider.fetchVendors(
                                                loadMore: true,
                                              );
                                            }
                                            return false;
                                          },
                                          child: ListView.separated(
                                            itemCount: vendors.length,
                                            separatorBuilder: (_, __) =>
                                                SizedBox(
                                                  height: height * 0.015,
                                                ),
                                            itemBuilder: (context, index) {
                                              final vendor = vendors[index];
                                              return GestureDetector(
                                                onTap: () {
                                                  setState(() {
                                                    selectedVendor = vendor;
                                                    vendorController.text =
                                                        vendor.companyName;
                                                  });
                                                  Navigator.pop(context);
                                                },
                                                child: Container(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: width * 0.04,
                                                    vertical: height * 0.015,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          12,
                                                        ),
                                                    border: Border.all(
                                                      color:
                                                          (selectedVendor
                                                                  ?.vendorId ==
                                                              vendor.vendorId)
                                                          ? const Color(
                                                              0xff75985E,
                                                            )
                                                          : Colors.transparent,

                                                      width: 1.5,
                                                    ),
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: Colors.black12,
                                                        blurRadius: 6,
                                                        offset: const Offset(
                                                          0,
                                                          2,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  child: Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      Container(
                                                        height: height * 0.06,
                                                        width: height * 0.06,
                                                        decoration: BoxDecoration(
                                                          color: const Color(
                                                            0xFFF6F6F6,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                        child: const Icon(
                                                          Icons
                                                              .storefront_outlined,
                                                          color: Colors.grey,
                                                          size: 28,
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        width: width * 0.04,
                                                      ),
                                                      Expanded(
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                              vendor
                                                                  .companyName,
                                                              style: TextStyle(
                                                                fontSize:
                                                                    isTablet
                                                                    ? 8.sp
                                                                    : 12.sp,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: Colors
                                                                    .black87,
                                                              ),
                                                            ),
                                                            SizedBox(
                                                              height:
                                                                  height *
                                                                  0.004,
                                                            ),
                                                            Text(
                                                              vendor
                                                                  .contactPerson
                                                                  .toString(),
                                                              style: TextStyle(
                                                                fontSize:
                                                                    isTablet
                                                                    ? 8.sp
                                                                    : 12.sp,
                                                                color: Colors
                                                                    .grey[600],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ),

                              SizedBox(height: 10.h),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildVendorDropdownWithBottomSheet({
    required String label,
    required String hint,
    required VendorItem? value,
    required ValueChanged<VendorItem?> onChanged,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: ScreenUtil().screenWidth * 0.4),
          child: Text(
            label,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 13.sp,
              color: const Color(0xff3A3C43),
              fontWeight: FontWeight.w500,
            ),
            softWrap: true,
          ),
        ),
        Text(
          " *",
          style: TextStyle(color: Colors.red, fontSize: 14.sp),
        ),
        SizedBox(width: 7.w),
        Expanded(
          child: GestureDetector(
            onTap: () {
              _showVendorBottomSheet();
            },
            child: Container(
              height: isTablet ? 30.h : 31.h,
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.transparent),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        value?.companyName ?? hint,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: isTablet ? 7.5.sp : 13.sp,
                          fontWeight: FontWeight.w500,
                          color: value != null
                              ? const Color(0xff383A41)
                              : const Color(0xFF727A84),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: isTablet ? 14.sp : 18.sp,
                    color: const Color(0xff727A84),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAttachmentSection() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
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
                "Attachments",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 14.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF383A41),
                ),
              ),
              SizedBox(height: 8.h),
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
            ],
          ),
        ),

        if (_selectedFile != null) ...[
          SizedBox(height: 12.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 1.w),
            child: GestureDetector(
              onTap: () => _viewImage(_selectedFile!, isTablet),
              child: Container(
                padding: EdgeInsets.all(isTablet ? 10.w : 12.w),
                decoration: BoxDecoration(
                  color: const Color(0xffF9F9F9),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: const Color(0xffE9E9E9)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/file.png',
                          width: isTablet ? 20.w : 24.w,
                          height: isTablet ? 20.h : 24.h,
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            path.basename(_selectedFile!.path),
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 13.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        GestureDetector(
                          onTap: _removeSelectedFile,
                          child: Image.asset(
                            'assets/images/trash.png',
                            width: isTablet ? 20.w : 24.w,
                            height: isTablet ? 20.h : 24.h,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Padding(
                      padding: EdgeInsets.only(left: 36.w),
                      child: GestureDetector(
                        onTap: () => _viewImage(_selectedFile!, isTablet),
                        child: Text(
                          "Click to view",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: const Color(0xffE85829),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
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

                  try {
                    final cameras = await availableCameras();
                    if (cameras.isEmpty) {
                      if (mounted) {
                        ToastService.showError(context, "No camera available");
                      }
                      return;
                    }

                    if (mounted) {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CameraScreen(
                            onImageCaptured: (File imageFile) {
                              setState(() {
                                _selectedFile = imageFile;
                                _selectedFileName = path.basename(
                                  imageFile.path,
                                );
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Photo captured successfully'),
                                  backgroundColor: Color(0xFF1FA155),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ToastService.showError(context, "Camera error: $e");
                    }
                  }
                },
              ),
            ],
          ),
        );
      },
    );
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
            _selectedFile = file;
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
      _selectedFile = File(pickedFile.path);
    });
  }

  Future<void> _viewImage(File imageFile, bool isTablet) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Stack(
            children: [
              Container(
                padding: EdgeInsets.all(16.w),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: Image.file(
                    imageFile,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 300.h,
                        width: 300.w,
                        color: Colors.grey[200],
                        child: Center(
                          child: Text(
                            'Unable to load image',
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              color: Colors.grey[600],
                            ),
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
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: isTablet ? 14.w : 20.w,
                    ),
                  ),
                ),
              ),
            ],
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
                    _selectedPaymentMethod = 'Cash';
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
          // _selectedPaymentMethod == 'Card' || _selectedPaymentMethod == 'UPI'
          //     ? SizedBox(height: 10.h)
          //     : SizedBox.shrink(),
          // if (_selectedPaymentMethod == 'Card' ||
          //     _selectedPaymentMethod == 'UPI') ...[
          //   DropdownButtonHideUnderline(
          //     child: DropdownButton2<int>(
          //       isExpanded: true,
          //       value: _selectedAccountid,
          //       hint: Text(
          //         "Select Account",
          //         style: TextStyle(
          //           fontSize: 14.sp,
          //           fontWeight: FontWeight.w500,
          //           color: const Color(0xff9CA3AF),
          //         ),
          //       ),
          //
          //       items: activeAccounts.map<DropdownMenuItem<int>>((acc) {
          //         return DropdownMenuItem<int>(
          //           value: acc.accountId,
          //           child: Text(
          //             "${acc.bankName} (${acc.bankAccountNo})",
          //             overflow: TextOverflow.ellipsis,
          //             style: TextStyle(
          //               fontSize: 14.sp,
          //               fontWeight: FontWeight.w500,
          //               color: Colors.black,
          //             ),
          //           ),
          //         );
          //       }).toList(),
          //       onChanged: (val) {
          //         setState(() => _selectedAccountid = val);
          //       },
          //       iconStyleData: const IconStyleData(
          //         icon: Icon(Icons.keyboard_arrow_down),
          //       ),
          //       buttonStyleData: ButtonStyleData(
          //         height: 30.h,
          //         padding: EdgeInsets.zero,
          //         decoration: BoxDecoration(
          //           border: Border.all(color: Color(0xFFECECEC)),
          //             borderRadius: BorderRadius.circular(5.r)
          //
          //         ),
          //       ),
          //       dropdownStyleData: DropdownStyleData(
          //         decoration: BoxDecoration(
          //           borderRadius: BorderRadius.circular(12.r),
          //           color: Colors.white,
          //         ),
          //       ),
          //     ),
          //   ),
          // ],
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
}
