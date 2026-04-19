import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/payroll/employee_salary_model.dart';
import '../../providers/payment/create_payment_provider.dart';
import '../../providers/payroll/employee_salary_provider.dart';
import 'employeement_attendance_page.dart';

class MakePaymentScreen extends StatefulWidget {
  final String employeeName;
  final int employeeId;
  final Payment? payment;

  const MakePaymentScreen({
    super.key,
    required this.employeeName,
    required this.employeeId,
    this.payment,
  });

  @override
  State<MakePaymentScreen> createState() => _MakePaymentScreenState();
}

class _MakePaymentScreenState extends State<MakePaymentScreen> {
  String selectedType = "Salary";
  String? paymentMode;
  final TextEditingController amountController = TextEditingController();
  final TextEditingController remarksController = TextEditingController();
  DateTime selectedDate = DateTime.now();
  bool _showRemarks = false;
  bool _isEditMode = false; // Track if we're in edit mode

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.payment != null;

    // Pre-fill data if in edit mode
    if (_isEditMode && widget.payment != null) {
      final payment = widget.payment!;
      selectedType = payment.paymentType;
      paymentMode = payment.paymentMode;
      amountController.text = payment.amount.toString();

      // Parse and set the transaction date
      final parsedDate = DateTime.tryParse(payment.transactionDate);
      if (parsedDate != null) {
        selectedDate = parsedDate;
      }

      // Set remarks if available
      if (payment.remarks != null && payment.remarks!.isNotEmpty) {
        remarksController.text = payment.remarks!;
        _showRemarks = true;
      }
    }
  }

  @override
  void dispose() {
    amountController.dispose();
    remarksController.dispose();
    super.dispose();
  }

  // Format DateTime to ISO 8601 string
  String _formatDateToIso8601(DateTime date) {
    return DateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'").format(date.toUtc());
  }

  Future<void> _submitPayment(BuildContext context) async {
    final provider = Provider.of<CreatePaymentProvider>(context, listen: false);

    // Validation
    if (amountController.text.isEmpty) {
      ToastService.showError(context, "Please enter amount");
      return;
    }

    if (paymentMode == null) {
      ToastService.showError(context, "Please select payment mode");
      return;
    }

    final amount = double.tryParse(amountController.text);
    if (amount == null || amount <= 0) {
      ToastService.showError(context, "Please enter a valid amount");
      return;
    }

    // Format the selected date to ISO 8601
    final transactionDate = _formatDateToIso8601(selectedDate);

    // Get salaryTransactionId for edit mode
    final salaryTransactionId = _isEditMode && widget.payment != null
        ? widget.payment!.salaryTransactionId
        : null;

    final success = await provider.createPayment(
      employeeId: widget.employeeId,
      amount: amount,
      paymentMode: paymentMode!,
      paymentType: selectedType,
      remarks: _showRemarks ? remarksController.text : null,
      transactionDate: transactionDate,
      salaryTransactionId: salaryTransactionId,
    );

    if (success && mounted) {
      final successMessage = _isEditMode
          ? "Payment updated successfully"
          : "Payment created successfully";
      ToastService.showSuccess(context, successMessage);

      final expenseCategoryProvider = Provider.of<EmployeeSalaryProvider>(
        context,
        listen: false,
      );
      final now = DateTime.now();
      await expenseCategoryProvider.fetchEmployeeSalaryDetail(
        employeeId: widget.employeeId,
        month: now.month,
        year: now.year,
      );

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => EmployeeAttendancePayrollPage(
            employeeId: widget.employeeId,
            employeeName: widget.employeeName,
            lastMonthDue: 0,
            totalPending: 0,
          ),
        ),
        (Route<dynamic> route) => route.isFirst,
      );
    }
  }

  int? _getSalaryTransactionId() {
    if (_isEditMode && widget.payment != null) {
      return widget.payment!.salaryTransactionId;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    final isTablet = ScreenUtil().screenWidth > 600;

    return ChangeNotifierProvider(
      create: (context) => CreatePaymentProvider(),
      child: Scaffold(
        backgroundColor: Color(0xFFF4F5F4),
        appBar: GradientAppBar(
          title: _isEditMode ? "Edit Payment" : "Make Payment",
        ),
        body: Consumer<CreatePaymentProvider>(
          builder: (context, provider, child) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Selected Employee Section
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: width * 0.05,
                      vertical: height * 0.02,
                    ),
                    width: double.infinity,
                    color: Colors.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Selected Employee",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: isTablet ? 8.sp : 12.sp,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.employeeName,
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16),

                        Text(
                          "Payment Type",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: isTablet ? 8.sp : 12.sp,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _buildPaymentTypeButton("Salary"),
                            SizedBox(width: width * 0.02),
                            _buildPaymentTypeButton("Advance Payment"),
                            SizedBox(width: width * 0.02),
                            _buildPaymentTypeButton("Bonus"),
                          ],
                        ),
                        const SizedBox(height: 16),

                        _buildInputBox(
                          hintText: "Amount",
                          controller: amountController,
                          keyboardType: TextInputType.number,
                          suffixWidget: Text(
                            "Enter Amount",
                            style: TextStyle(
                              color: const Color(0xFF75985E),
                              fontSize: isTablet ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        _buildDropdownBox(),
                        const SizedBox(height: 16),

                        // Date Field (Now included in request)
                        _buildDateBox(),
                        const SizedBox(height: 12),

                        // Remarks Link
                        if (!_showRemarks)
                          GestureDetector(
                            onTap: () => setState(() => _showRemarks = true),
                            child: Text(
                              "Add Remarks",
                              style: TextStyle(
                                color: Colors.blueAccent,
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          )
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildInputBox(
                                hintText: "Enter Remarks",
                                controller: remarksController,
                                keyboardType: TextInputType.text,
                              ),
                              const SizedBox(height: 8),
                              GestureDetector(
                                onTap: () =>
                                    setState(() => _showRemarks = false),
                                child: Text(
                                  "Remove remark",
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: isTablet ? 7.sp : 12.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),

                        // Error Message
                        if (provider.errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Text(
                              provider.errorMessage!,
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: isTablet ? 7.sp : 12.sp,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: Consumer<CreatePaymentProvider>(
          builder: (context, provider, child) {
            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: width * 0.05,
                vertical: height * 0.02,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 30.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF75985E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  onPressed: provider.isLoading
                      ? null
                      : () => _submitPayment(context),
                  child: provider.isLoading
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : Text(
                          _isEditMode ? "Update Payment" : "Save",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: isTablet ? 8.sp : 12.sp,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPaymentTypeButton(String type) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final isSelected = selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedType = type),
        child: Container(
          height: isTablet ? 24.h : 30.h,
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF75985E)
                : const Color(0xFFE8EDE5),
            borderRadius: BorderRadius.circular(6),
          ),
          alignment: Alignment.center,
          child: Text(
            type,
            style: TextStyle(
              color: isSelected ? Colors.white : Color(0xFF52723E),
              fontWeight: FontWeight.w600,
              fontSize: isTablet ? 7.sp : 10.sp,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputBox({
    String? hintText,
    TextEditingController? controller,
    TextInputType? keyboardType,
    Widget? suffixWidget,
  }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(6),
      ),
      alignment: Alignment.centerLeft,
      child: TextField(
        controller: controller,
        style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
        keyboardType: keyboardType,
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          hintText: hintText,
          hintStyle: TextStyle(
            color: Colors.black,
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.bold,
          ),
          suffixIcon: suffixWidget,
          suffixIconConstraints: const BoxConstraints(),
        ),
      ),
    );
  }

  Widget _buildDropdownBox() {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(6),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: paymentMode,
          hint: Text(
            "Payment Mode",
            style: TextStyle(
              color: Colors.black,
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          items: [
            DropdownMenuItem(
              value: "Cash",
              child: Text(
                "Cash",
                style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
              ),
            ),
            DropdownMenuItem(
              value: "Bank Transfer",
              child: Text(
                "Bank Transfer",
                style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
              ),
            ),
            DropdownMenuItem(
              value: "UPI",
              child: Text(
                "UPI",
                style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp),
              ),
            ),
          ],
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: Colors.black,
          ),
          onChanged: (value) => setState(() => paymentMode = value),
        ),
      ),
    );
  }

  Widget _buildDateBox() {
    final isTablet = ScreenUtil().screenWidth > 600;
    return GestureDetector(
      onTap: _selectDate,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(6),
        ),
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Transaction Date",
              style: TextStyle(
                color: Colors.black,
                fontSize: isTablet ? 8.sp : 12.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              DateFormat('dd MMM yyyy').format(selectedDate),
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 12.sp,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      useRootNavigator: false,

    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }
}
