import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;

import '../../widgets/new_label_fields.dart';

class PurchaseHistory extends StatefulWidget {
  const PurchaseHistory({super.key});

  @override
  State<PurchaseHistory> createState() => _PurchaseHistoryState();
}

class _PurchaseHistoryState extends State<PurchaseHistory> {
  late final TextEditingController openingBalanceController;
  late final TextEditingController dateController;
  DateTime? selectedDate;
  bool _viewOnly = false;
  File? _pickedFile;

  @override
  void initState() {
    super.initState();
    openingBalanceController = TextEditingController();
    dateController = TextEditingController();
    selectedDate = DateTime.now();
    dateController.text =
        "${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}";
  }

  @override
  void dispose() {
    openingBalanceController.dispose();
    dateController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );

    if (result != null) {
      setState(() {
        _pickedFile = File(result.files.single.path!);
      });
    } else {
      // User canceled the picker
    }
  }

  Future<void> _openFile(String filePath) async {
    final result = await OpenFile.open(filePath);

    if (result.type != ResultType.done) {
      // Handle error, e.g., show a snackbar
      debugPrint('Error opening file: ${result.message}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(120.h),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF75985E), Color(0xFF567A3F)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          padding: EdgeInsets.only(top: 48.h, left: 12.w, right: 12.w),
          child: Row(
            children: [
              Container(
                height: 30.h,
                width: 29.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(5.r),
                ),
                child: IconButton(
                  padding: EdgeInsets.only(left: 6.w),
                  icon: Icon(
                    Icons.arrow_back_ios,
                    size: 12.sp,
                    color: Colors.white,
                  ),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
              Expanded(
                child: Text(
                  "Purchase History",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: Image.asset(
                  'assets/images/helper.png',
                  width: 33.w,
                  color: Colors.transparent,
                  height: 33.h,
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.04,
          vertical: height * 0.02,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "ADD PAYMENTS",
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            SizedBox(height: height * 0.02),

            _buildHypenLabeledField(
              "Amount",
              "--Enter Balance--",
              controller: openingBalanceController,
              hintImagePath: "assets/images/opening_balance.png",
              suffixIcon: Image.asset(
                "assets/images/rupees_sym.png",
                height: 12.h,
                width: 12.w,
              ),
            ),

            buildHyphenDatePickerField(
              context: context,
              label: "Date ",
              value: selectedDate,
              controller: dateController,
              prefixIcon: Image.asset(
                'assets/images/date.png',
                width: width * 0.05,
                height: width * 0.05,
              ),
              onChanged: (picked) {
                setState(() {
                  selectedDate = picked;
                  dateController.text =
                      "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                });
              },
            ),
            // Payment Method
            Text(
              "Payment Method",
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: height * 0.01),
            Container(
              padding: EdgeInsets.all(width * 0.03),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildPaymentOption(
                    context,
                    "Cash",
                    imagePath: 'assets/images/cash_grey.png',
                  ),
                  _buildPaymentOption(
                    context,
                    "Card",
                    imagePath: 'assets/images/card_grey.png',
                  ),
                  _buildPaymentOption(
                    context,
                    "UPI",
                    imagePath: "assets/images/upi.png",
                  ),
                ],
              ),
            ),

            SizedBox(height: height * 0.025),

            // Notes
            Text(
              "Notes",
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: height * 0.01),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: width * 0.01,
                vertical: height * 0.01,
              ),
              child: TextField(
                maxLines: 4,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: "Write Notes",
                  filled: true,
                  fillColor: Color(0xFFF5F5F5),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.r),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.r),
                    borderSide: BorderSide.none,
                  ),
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 12.sp),
                ),
              ),
            ),

            SizedBox(height: height * 0.025),

            // Attachments
            Text(
              "Attachments",
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: height * 0.01),
            DottedBorder(
              borderType: BorderType.RRect,
              radius: const Radius.circular(10),
              color: _viewOnly ? Colors.transparent : const Color(0xFFD3D3D3),
              strokeWidth: 1,
              dashPattern: _viewOnly ? const [1, 0] : const [6, 3],
              child: _pickedFile == null && !_viewOnly
                  ? SizedBox(
                      width: double.infinity,
                      child: Column(
                        children: [
                          if (_viewOnly) ...[
                            SizedBox(height: 10.h),
                            _buildImageView(_pickedFile!),
                            SizedBox(height: 10.h),
                          ] else ...[
                            // Existing "No Attachments Found" UI
                            SizedBox(height: 10.h),
                            Image.asset(
                              'assets/images/no_attachment.png',
                              width: 45.w,
                              height: 45.h,
                            ),
                            SizedBox(height: height * 0.015),
                            Text(
                              "No Attachments Found",
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(height: height * 0.015),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: Color(0xFF1FA155),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              onPressed: _pickFile,
                              child: Text(
                                "Add Receipt",
                                style: TextStyle(
                                  color: const Color(0xFF1FA155),
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                          SizedBox(height: 10.h),
                        ],
                      ),
                    )
                  : Container(
                      child: Column(
                        children: [
                          if (_viewOnly)
                            Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 10.h,
                                horizontal: 10.w,
                              ),
                              child: _buildImageView(_pickedFile!),
                            )
                          else
                            Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 10.h,
                                horizontal: 10.w,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          p.basename(_pickedFile!.path),
                                          style: TextStyle(fontSize: 12.sp),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        SizedBox(height: 10.h),

                                        InkWell(
                                          onTap: () async {
                                            if (_pickedFile != null) {
                                              // setState(() => _viewOnly = true);
                                              await _openFile(
                                                _pickedFile!.path,
                                              );
                                            }
                                          },
                                          child: Text(
                                            "Click to view",
                                            style: TextStyle(
                                              color: Colors.blue,
                                              fontSize: 12.sp,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          setState(() => _pickedFile = null);
                                        },
                                        child: Image.asset(
                                          'assets/images/trash.png',
                                          height: 24.h,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
            ),

            SizedBox(height: height * 0.04),
          ],
        ),
      ),

      // Bottom Button
      bottomNavigationBar: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.04,
          vertical: height * 0.015,
        ),
        child: SizedBox(
          width: double.infinity,
          height: height * 0.045,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF75985E),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {},
            child: Text(
              "Record Payment",
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHypenLabeledField(
    String label,
    String hint, {
    required TextEditingController controller,
    String? hintImagePath,
    Widget? suffixIcon,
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
            readOnly: readOnly,
          ),
        ),
      ],
    );
  }

  Widget buildHyphenDatePickerField({
    required BuildContext context,
    required String label,
    DateTime? value,
    required OnDateSelected onChanged,
    Widget? prefixIcon,
    TextStyle? labelStyle,
    TextStyle? valueStyle,
    TextEditingController? controller,
    String Function(DateTime?)? displayTextBuilder,
  }) {
    String _getDisplayText(DateTime? date) {
      if (displayTextBuilder != null) {
        if (controller != null && controller.text.isNotEmpty) {
          return controller.text;
        }
        return displayTextBuilder(date) ?? '';
      }
      if (date == null) return '--Select Date--';

      String _pad(int n) => n < 10 ? '0$n' : '$n';

      final formattedDate =
          '${date.year}-${_pad(date.month)}-${_pad(date.day)}';
      return formattedDate;
    }

    Future<void> _showDatePicker() async {
      final pickedDate = await showDatePicker(
        context: context,
        initialDate: value ?? DateTime.now(),
        firstDate: DateTime(1900),
        lastDate: DateTime.now(),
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
                    textButtonTheme: TextButtonThemeData(
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF000000),
                      ),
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

      final currentTime = TimeOfDay.now();

      final finalDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        currentTime.hour,
        currentTime.minute,
      );

      controller?.text =
          "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";

      onChanged(finalDateTime);
    }

    final isTablet = ScreenUtil().screenWidth > 600;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (prefixIcon != null)
          Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: prefixIcon,
          ),
        Text(
          label,
          style:
              labelStyle ??
              TextStyle(
                fontSize: 12.sp,
                color: const Color(0xff3A3C43),
                fontWeight: FontWeight.w500,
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
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6F7176),
                        ),
                  ),
                  if (value != null)
                    Padding(
                      padding: EdgeInsets.only(left: 8.w),
                      child: Image.asset(
                        'assets/images/calender.png', // Assuming this asset exists
                        width: isTablet ? 9.w : 16.w,
                        height: isTablet ? 9.h : 16.h,
                        fit: BoxFit.contain,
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

  Widget buildHyphenNewLabelField({
    required String label,
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
    bool obscure = false,
    Widget? suffixIcon,
    bool readOnly = false,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    int? length,
    bool isRequired = true,
    void Function(String)? onChanged,
    bool showField = false,
    VoidCallback? onTapToggle,
    bool enabled = true,
    FocusNode? focusNode,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                color: const Color(0xff3A3C43),
                fontWeight: FontWeight.w500,
              ),
            ),
            Expanded(
              child: TextFormField(
                controller: controller,
                focusNode: focusNode,
                maxLines: maxLines,
                obscureText: obscure,
                maxLength: length,
                keyboardType: keyboardType,
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp(r'\n')),
                  ...(inputFormatters ?? []),
                ],
                onChanged: onChanged,
                textInputAction: TextInputAction.done,
                enabled: enabled,
                textAlign: TextAlign.end,
                textAlignVertical: TextAlignVertical.center,
                readOnly: readOnly,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: const Color(0xff383A41),
                ),
                decoration: InputDecoration(
                  counterText: "",
                  hintText: hint,
                  isDense: true,
                  hintStyle: TextStyle(
                    fontSize: 12.sp,
                    color: const Color(0xff727A84),
                    fontWeight: FontWeight.w400, // Regular
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
                  border: InputBorder.none,
                  suffixIcon: suffixIcon != null
                      ? Padding(
                          padding: EdgeInsets.only(right: 4.w),
                          child: SizedBox(
                            width: 16.w,
                            height: 16.h,
                            child: suffixIcon,
                          ),
                        )
                      : null,
                  suffixIconConstraints: BoxConstraints(
                    maxHeight: 20.h,
                    maxWidth: 20.w,
                  ),
                ),
                onFieldSubmitted: (_) => onTapToggle?.call(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPaymentOption(
    BuildContext context,
    String label, {
    IconData? icon,
    String? imagePath,
  }) {
    final width = MediaQuery.of(context).size.width;

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: width * 0.025,
        horizontal: width * 0.06,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Row(
        children: [
          if (icon != null)
            Icon(icon, color: Colors.grey, size: width * 0.045)
          else if (imagePath != null)
            Image.asset(
              imagePath,
              width: width * 0.045,
              height: width * 0.045,
              color: Colors.grey,
            ),
          SizedBox(width: width * 0.015),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageView(File imageFile) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final isPdf = p.extension(imageFile.path).toLowerCase() == '.pdf';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isPdf)
          Center(
            child: Column(
              children: [
                Icon(Icons.picture_as_pdf, size: 50.h, color: Colors.red),
                SizedBox(height: 8.h),
                Text(
                  p.basename(imageFile.path),
                  style: TextStyle(fontSize: 12.sp),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          )
        else
          Image.file(
            imageFile,
            height: 100.h,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        SizedBox(height: 10.h),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: Size(double.infinity, 36.h),
            side: const BorderSide(color: Colors.grey),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          onPressed: () => setState(() => _viewOnly = false),
          child: Text(
            "Back",
            style: TextStyle(color: Colors.black, fontSize: 12.sp),
          ),
        ),
      ],
    );
  }
}
