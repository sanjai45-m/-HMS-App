import 'dart:io';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/purchase_management/create_vendor_screen.dart';
import 'package:hms_backoffice/views/purchase_management/purchase_list_view_page.dart';
import 'package:hms_backoffice/views/purchase_management/selected_items_widget.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as path;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/utils/auth_utils.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/helpers.dart';
import '../../models/purchase/purchase_list_response.dart' hide PurchaseDetail;
import '../../models/purchase/update_purchase_request_model.dart';
import '../../models/vendor/vendor_list_response_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../../providers/purchase/purchase_list_provider.dart';
import '../../providers/purchase/update_purchase_provider.dart';
import '../../providers/vendor/vendor_list_provider.dart';
import '../../widgets/new_label_fields.dart';
import '../expenses/addexpense_screen.dart';
import 'items_list_inpurchase_page.dart';

class UpdatePurchasePage extends StatefulWidget {
  final PurchaseItem purchaseItem;

  const UpdatePurchasePage({super.key, required this.purchaseItem});
  @override
  State<UpdatePurchasePage> createState() => _UpdatePurchasePageState();
}

class _UpdatePurchasePageState extends State<UpdatePurchasePage> {
  String selectedPayment = "Cash";
  final TextEditingController invoiceController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController vendorController = TextEditingController();
  final TextEditingController dueDateController = TextEditingController();
  DateTime? selectedDate;
  DateTime? selectedDueDate;
  VendorItem? selectedVendor;
  int? _selectedAccountId;
  List<Map<String, dynamic>> selectedItems = [];
  final TextEditingController discountController = TextEditingController();
  final TextEditingController payableController = TextEditingController();
  String _selectedPaymentMethod = "Cash";
  final TextEditingController _notesController = TextEditingController();
  String? selectedExpense;
  File? _selectedFile;
  String? _selectedFileName;
  List<int> deletedProductIds = [];
  List<int> deletedDocumentIds = [];

  double get subtotal {
    double total = 0;
    for (var item in selectedItems) {
      final double totalAmount = (item["totalAmount"] ?? 0.0).toDouble();
      total += totalAmount;
    }
    return total;
  }

  double get grandSubtotal => subtotal;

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
      if (widget.purchaseItem.documents.isNotEmpty && _selectedFile == null) {
        deletedDocumentIds.add(widget.purchaseItem.documents.first.docId);
      }
      _selectedFile = null;
      _selectedFileName = null;
    });
  }

  String _mapPaymentStatusToMethod(String paymentStatus) {
    switch (paymentStatus.toLowerCase()) {
      case 'cash':
        return 'Cash';
      case 'card':
        return 'Card';
      case 'upi':
        return 'UPI';
      default:
        return 'Cash';
    }
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<VendorListProvider>(context, listen: false);
      provider.fetchVendors();
    });

    final purchase = widget.purchaseItem;
    dateController.text = purchase.purchaseDate;
    if (purchase.purchaseDate.isNotEmpty) {
      try {
        selectedDate = DateTime.parse(purchase.purchaseDate);
      } catch (_) {}
    }

    if (purchase.dueDate != null && purchase.dueDate!.isNotEmpty) {
      dueDateController.text = purchase.dueDate!;
      try {
        selectedDueDate = DateTime.parse(purchase.dueDate!);
      } catch (_) {}
    }

    vendorController.text = purchase.vendorName;
    selectedVendor = VendorItem(
      vendorId: purchase.vendorId,
      firstName: '',
      lastName: '',
      companyName: purchase.vendorName,
      primaryPhone: '',
      alternatePhone: '',
      primaryEmail: '',
      alternateEmail: '',
      contactPerson: '',
      contactPersonPhone: '',
      panNumber: '',
      gstIn: '',
      paymentTerms: '',
      bankName: '',
      accountNumber: '',
      ifsccode: '',
      accountHolderName: '',
      status: true,
      createdDate: '',
      updatedDate: '',
      addressDetails: '',
      webSite: '',
      isMsmeRegistered: false,
    );

    _notesController.text = purchase.notes ?? '';
    if (purchase.discountPercentage != null) {
      discountController.text = purchase.discountPercentage!.toString();
    }

    payableController.text = purchase.paidAmount.toStringAsFixed(2);
    if (purchase.payments.isNotEmpty) {
      final firstPaymentType = purchase.payments.first.paymentType
          .toLowerCase();

      if (firstPaymentType.contains("upi")) {
        _selectedPaymentMethod = "UPI";
      } else if (firstPaymentType.contains("card")) {
        _selectedPaymentMethod = "Card";
      } else {
        _selectedPaymentMethod = "Cash";
      }
    } else {
      _selectedPaymentMethod = _mapPaymentStatusToMethod(
        purchase.paymentStatus!,
      );
    }

    selectedItems = purchase.details.map((detail) {
      final bool isDiscountPercentage = detail.isDiscountPercentage;
      final double subtotalBeforeDiscount = detail.unitCost * detail.quantity;
      final double discountAmount = isDiscountPercentage
          ? subtotalBeforeDiscount * (detail.discount / 100)
          : detail.discount;
      final double afterDiscount = subtotalBeforeDiscount - discountAmount;
      final double taxAmount = afterDiscount * (detail.taxPercentage / 100);
      final double totalAmount = afterDiscount + taxAmount;

      return {
        "id": detail.itemId,
        "purchaseDetailId": detail.purchaseDetailId,
        "name": detail.itemName,
        "image": detail.itemImage,
        "rate": detail.unitCost,
        "count": detail.quantity.toInt(),
        "gst": detail.taxPercentage,
        "discount": detail.discount,
        "isDiscountPercentage": isDiscountPercentage,
        "description": detail.description,
        "measurementId": detail.measurementId,
        "measurement": detail.measurementName,
        "taxAmount": detail.taxAmount,
        "subtotal": afterDiscount,
        "totalAmount": totalAmount,
        "taxId": detail.taxId,
        "taxPercentage": detail.taxPercentage,
        "taxName": detail.taxName,
      };
    }).toList();

    if (purchase.documents.isNotEmpty) {
      final doc = purchase.documents.first;
      _selectedFileName = doc.document.split('/').last;
    }
    discountController.addListener(() => setState(() {}));
    payableController.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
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
                  final provider = Provider.of<UpdatePurchaseProvider>(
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
                    return UpdatePurchaseDetailModel(
                      purchaseDetailId: item["purchaseDetailId"],
                      itemId: item["id"],
                      quantity: (item["count"] ?? 1).toDouble(),
                      measurementId: item["measurementId"] ?? 0,
                      isDiscountPercentage:
                          item["isDiscountPercentage"] ?? false,
                      discount: (item["discount"] ?? 0.0).toDouble(),
                      taxId: item["taxId"],
                      taxPercentage: (item["taxPercentage"] ?? 0.0).toDouble(),
                      unitCost: (item["rate"] ?? 0.0).toDouble(),
                      totalCost: (item["totalAmount"] ?? 0.0).toDouble(),
                      description: item["description"] ?? "",
                    );
                  }).toList();

                  final updateModel = UpdatePurchaseModel(
                    purchaseDate: selectedDate!.toIso8601String(),
                    dueDate: selectedDueDate!.toIso8601String(),
                    purchaseDetails: purchaseDetails,
                    totalCost: total,
                    vendorId: selectedVendor!.vendorId,
                    id: widget.purchaseItem.purchaseId,
                    productIdsToDelete: deletedProductIds.isEmpty
                        ? null
                        : deletedProductIds.toSet().toList(),
                    documentIdsToDelete: deletedDocumentIds.isEmpty
                        ? null
                        : List<int>.from(deletedDocumentIds),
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

                  final success = await provider.updatePurchase(updateModel);

                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          provider.successMessage ??
                              "Purchase updated successfully!",
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                    final purchaseProvider = Provider.of<PurchaseListProvider>(
                      context,
                      listen: false,
                    );
                    purchaseProvider.fetchPurchaseList(paymentStatus: "Paid");
                    purchaseProvider.fetchPurchaseList(
                      paymentStatus: "not paid",
                    );
                    purchaseProvider.fetchPurchaseList(
                      paymentStatus: "Partially paid",
                    );
                    pushFast(context, PurchaseListViewPage(), ms: 100);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          provider.errorMessage ?? "Failed to update purchase.",
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },

                child: Text(
                  "Update Purchase",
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
          preferredSize: Size.fromHeight(70.h),
          child: Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/bgexp.png"),
                fit: BoxFit.cover,
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 6.h),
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
                                "Update Purchase",
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: isTablet ? 12.sp : 14.sp,

                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 40.w),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(12.w),
                child: Row(
                  children: [
                    Text(
                      "Fill Purchase Details",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: isTablet ? 8.sp : 14.sp,
                        color: const Color(0xff383A41),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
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
                            height: isTablet ? 12.h : 18.h,
                            width: isTablet ? 12.w : 18.w,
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
                            height: isTablet ? 12.h : 18.h,
                            width: isTablet ? 12.w : 18.w,
                          ),
                        ),
                        Expanded(
                          child: buildHyphenDatePickerField(
                            context: context,
                            label: "Date",
                            value: selectedDate,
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
                            height: isTablet ? 12.h : 18.h,
                            width: isTablet ? 12.w : 18.w,
                          ),
                        ),
                        Expanded(
                          child: buildHyphenDatePickerFields(
                            context: context,
                            label: "Due Date",
                            dateOnly: true,
                            isTablet: isTablet,
                            allowFutureDates: true,
                            hintText: "--Due Date--",
                            value: selectedDueDate,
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
                padding: EdgeInsets.all(12.w),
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
                                    newItem["purchaseDetailId"] =
                                        selectedItems[existingIndex]["purchaseDetailId"];
                                    selectedItems[existingIndex] = newItem;
                                  } else {
                                    newItem["purchaseDetailId"] = null;
                                    selectedItems.add(newItem);
                                  }
                                }
                              });
                            });
                          }
                        },
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(vertical: 10.h),
                          decoration: BoxDecoration(
                            color: const Color(0xffF0F6F0),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              "ADD ITEMS",
                              style: TextStyle(
                                color: Color(0xff2F9A48),
                                fontSize: 13.sp,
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
                              if (item["purchaseDetailId"] != null) {
                                deletedProductIds.add(
                                  int.tryParse(
                                        item["purchaseDetailId"].toString(),
                                      ) ??
                                      0,
                                );
                              }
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
                                    newItem["purchaseDetailId"] =
                                        selectedItems[existingIndex]["purchaseDetailId"];
                                    selectedItems[existingIndex] = newItem;
                                  } else {
                                    newItem["purchaseDetailId"] = null;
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
                                        width: 20.w,
                                        height: 20.h,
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
                                  // GestureDetector(
                                  //   onTap: () async {
                                  //     final result = await pushFast(
                                  //       context,
                                  //       CreateVendorScreen(),
                                  //       ms: 100,
                                  //     );
                                  //     if (result == true) {
                                  //       vendorProvider.fetchVendors();
                                  //     }
                                  //   },
                                  //   child: Image.asset(
                                  //     'assets/images/add_green.png',
                                  //     height: isTablet ? 20.h : 25.h,
                                  //     width: isTablet ? 20.w : 25.w,
                                  //   ),
                                  // ),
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
                                      color: const Color(0xff252020),
                                      fontSize: 14.sp,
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
                                        fontSize: 13.sp,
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
                                                  fontSize: 13.sp,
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
                                                    horizontal: isTablet
                                                        ? 10.w
                                                        : width * 0.04,
                                                    vertical: isTablet
                                                        ? 10.h
                                                        : height * 0.015,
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
                                                        height: isTablet
                                                            ? 35.h
                                                            : height * 0.06,
                                                        width: isTablet
                                                            ? 35.w
                                                            : height * 0.06,
                                                        decoration: BoxDecoration(
                                                          color: const Color(
                                                            0xFFF6F6F6,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                        child: Icon(
                                                          Icons
                                                              .storefront_outlined,
                                                          color: Colors.grey,
                                                          size: isTablet
                                                              ? 18.0
                                                              : 28.0,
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
                                                                    ? 7.sp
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
                                                                    ? 7.sp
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
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(10.w),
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
                onTap: _handleAddReceipt,
                child: CustomPaint(
                  painter: DashedBorderPainter(),
                  child: Container(
                    width: double.infinity,
                    height: isTablet ? 90.h : 120.h,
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
                              fontSize: isTablet ? 7.sp : 12.sp,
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
                                  fontSize: isTablet ? 7.sp : 12.sp,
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
            child: Container(
              padding: EdgeInsets.all(12.w),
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
                        width: isTablet ? 16.w : 24.w,
                        height: isTablet ? 16.h : 24.h,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          _selectedFileName ?? "Selected File",
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 13.sp,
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
                          width: isTablet ? 16.w : 24.w,
                          height: isTablet ? 16.h : 24.h,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Padding(
                    padding: EdgeInsets.only(left: 36.w),
                    child: GestureDetector(
                      onTap: () async {
                        try {
                          await OpenFile.open(_selectedFile!.path);
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Could not open the file."),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      child: Text(
                        "Click to view",
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 12.sp,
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
        ],
        if (_selectedFile == null &&
            widget.purchaseItem.documents.isNotEmpty) ...[
          SizedBox(height: 12.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 1.w),
            child: Container(
              padding: EdgeInsets.all(12.w),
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
                        width: isTablet ? 16.w : 24.w,
                        height: isTablet ? 16.h : 24.h,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          path.basename(
                            widget.purchaseItem.documents.first.document,
                          ),
                          style: TextStyle(
                            fontSize: isTablet ? 9.sp : 13.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            if (widget.purchaseItem.documents.isNotEmpty) {
                              deletedDocumentIds.add(
                                widget.purchaseItem.documents.first.docId,
                              );
                            }
                            widget.purchaseItem.documents.clear();
                          });
                        },
                        child: Image.asset(
                          'assets/images/trash.png',
                          width: isTablet ? 16.w : 24.w,
                          height: isTablet ? 16.h : 24.h,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Padding(
                    padding: EdgeInsets.only(left: 36.w),
                    child: GestureDetector(
                      onTap: () async {
                        try {
                          final url =
                              "${BaseUrl.imageUrl}${widget.purchaseItem.documents.first.document}";
                          await launchUrl(
                            Uri.parse(url),
                            mode: LaunchMode.externalApplication,
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Could not open the file."),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      child: Text(
                        "Click to view",
                        style: TextStyle(
                          fontSize: isTablet ? 9.sp : 12.sp,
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
        ],
      ],
    );
  }

  Widget _buildPaymentSection(final activeAccounts) {
    bool isTablet = ScreenUtil().screenWidth > 600;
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
          //       value: _selectedAccountId,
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
          //         setState(() => _selectedAccountId = val);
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
    bool isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: isTablet ? 75.w : 90.w,
        height: isTablet ? 26.h : 32.h,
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
                width: isTablet ? 14.w : 18.w,
                height: isTablet ? 14.h : 17.h,
                color: isSelected
                    ? const Color(0xFF1FA155)
                    : const Color(0xFF626F8A),
              ),
              SizedBox(width: 6.w),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: isTablet ? 7.sp : 12.sp,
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
