import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/purchase_management/purchase_list_view_page.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import '../../core/utils/helpers.dart';
import '../../models/purchase/purchase_list_response.dart';
import '../../models/purchase/record_payment_purchase_model.dart';
import '../../providers/purchase/add_payment_purchase_provider.dart';
import '../../providers/purchase/purchase_list_provider.dart';
import '../../widgets/new_label_fields.dart';
import '../expenses/addexpense_screen.dart';

class RecordPaymentPage extends StatefulWidget {
  final PurchaseItem purchaseItem;

  const RecordPaymentPage({super.key, required this.purchaseItem});

  @override
  State<RecordPaymentPage> createState() => _RecordPaymentPageState();
}

class _RecordPaymentPageState extends State<RecordPaymentPage> {
  String selectedPayment = "Cash";
  final TextEditingController amountController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  DateTime? selectedDate;
  String _selectedPaymentMethod = "Cash";
  final TextEditingController _notesController = TextEditingController();
  File? _selectedFile;
  String? _selectedFileName;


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

    amountController.addListener(() {
      final entered = double.tryParse(amountController.text) ?? 0.0;
      final balance = widget.purchaseItem.balanceAmount;

      if (entered > balance) {
        amountController.text = balance.toStringAsFixed(2);
        amountController.selection = TextSelection.fromPosition(
          TextPosition(offset: amountController.text.length),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Amount cannot exceed ₹${balance.toStringAsFixed(2)}"),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });
  }


  @override
  void dispose() {
    amountController.dispose();
    dateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _onRecordPaymentPressed() async {
    final provider = Provider.of<AddPaymentPurchaseProvider>(context, listen: false);
    provider.resetMessages();

    if (amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter an amount."), backgroundColor: Colors.red),
      );
      return;
    }
    if ( selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a payment date."), backgroundColor: Colors.red),
      );
      return;
    }

    if ( selectedPayment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a payment date."), backgroundColor: Colors.red),
      );
      return;
    }

    final recordPayment = RecordPaymentPurchaseModel(
      purchaseId: widget.purchaseItem.purchaseId,
      paidAmount: double.tryParse(amountController.text.trim()) ?? 0.0,
      paymentType: _selectedPaymentMethod,
      paymentDate:selectedDate!.toIso8601String(),
      notes: _notesController.text.trim(),
    );

    final success = await provider.recordPaymentPurchase(recordPayment, _selectedFile);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.successMessage ?? "Payment recorded successfully"), backgroundColor: Colors.green),
      );
      final purchaseProvider = Provider.of<PurchaseListProvider>(context, listen: false);
      purchaseProvider.fetchPurchaseList(paymentStatus: "Paid");
      purchaseProvider.fetchPurchaseList(paymentStatus: "not paid");
      purchaseProvider.fetchPurchaseList(paymentStatus: "Partially paid");
      pushFast(context, PurchaseListViewPage(), ms: 100);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage ?? "Failed to record payment"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AddPaymentPurchaseProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xffF9F9F9),
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        color: Colors.white,
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height:  37.h,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF75985E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),

              onPressed: provider.isLoading ? null : _onRecordPaymentPressed,
              child: provider.isLoading
                  ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                  : Text(
                "Record Payment",
                style: TextStyle(fontSize: 14.sp, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Image.asset(
            'assets/images/white_back_button.png',
            width: 28.w,
            height: 28.h,
          ),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF75985E), Color(0xFF75985E)],
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        title: Text(
          "Add Payment",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize:  14.sp,
          ),
        ),
        centerTitle: true,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: SingleChildScrollView(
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
                      "ADD PAYMENTS",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp,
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
                        Expanded(
                          child: _buildHypenLabeledField(
                            "Amount",
                            "--Enter Amount--",
                            controller: amountController,
                            hintImagePath: "assets/images/opening_balance.png",
                            suffixIcon: Image.asset("assets/images/rupees_sym.png"),
                            suffixIconHeight: 16.h,
                            suffixIconWidth: 16.w,
                            isRequired: true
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
                            height: 18.h,
                            width: 18.w,
                          ),
                        ),
                        Expanded(
                          child: buildHyphenDatePickerFields(
                            context: context,
                            label: "Date",
                            value: selectedDate,
                            controller: dateController,
                            isRequired: true,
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
                  ],
                ),
              ),
              SizedBox(height: 8.h),
              _buildPaymentSection(),
              SizedBox(height: 8.h),
              _buildAttachmentSection(),
              SizedBox(height: 22.h),
            ],
          ),
        ),
      )
    );
  }

  Widget _buildAttachmentSection() {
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
                  fontSize: 14.sp,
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
                    height: 120.h,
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
                            width: 35.w,
                            height: 35.h,
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            "No Attachments Found",
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF0B0B0B),
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Container(
                            width: 88.w,
                            height: 30.h,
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
                                  fontSize: 12.sp,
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
                        width: 24.w,
                        height: 24.h,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          _selectedFileName ?? "Selected File",
                          style: TextStyle(
                            fontSize: 13.sp,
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
                          width: 24.w,
                          height: 24.h,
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
                          fontSize: 12.sp,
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

  Widget _buildPaymentSection() {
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
              fontSize: 14.sp,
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
          SizedBox(height: 8.h),
          buildCommonDescriptionField(controller: _notesController,
              label: "Notes",
              hint: "Write Notes",
              isRequired: false),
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 90.w,
        height: 32.h,
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1FA155).withOpacity(0.1) : Colors.white,
          border: Border.all(
            color: isSelected ? const Color(0xFF1FA155) : const Color(0xFFDEDEE0),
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
                width: 18.w,
                height: 17.h,
                color: isSelected ? const Color(0xFF1FA155) : const Color(0xFF626F8A),
              ),
              SizedBox(width: 6.w),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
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

Widget _buildHypenLabeledField(
    String label,
    String hint, {
      required TextEditingController controller,
      String? hintImagePath,
      Widget? suffixIcon,
      double? suffixIconHeight,
      bool isRequired = false,
      double? suffixIconWidth,
      bool readOnly = false,
    }) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      if (hintImagePath != null)
        Padding(
          padding: EdgeInsets.only(right: 8.w),
          child: Image.asset(hintImagePath, height: 20.h, width: 20.w),
        ),
      Expanded(
        child: buildHyphenNewLabelField(
          label: label,
          hint: hint,
          controller: controller,
          suffixIcon: suffixIcon,
          suffixIconHeight: suffixIconHeight,
          suffixIconWidth: suffixIconWidth,
          readOnly: readOnly,
          hintImagePath: hintImagePath,
          isRequired: isRequired,
        ),
      ),
    ],
  );
}