import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/models/web_config/get_web_config_model.dart';
import '../../models/web_config/web_config_model.dart';
import '../../widgets/new_label_fields.dart';

class CancellationPolicyScreen extends StatefulWidget {
  final WebConfiguration? cancellationdata;

  const CancellationPolicyScreen({super.key, this.cancellationdata});

  @override
  State<CancellationPolicyScreen> createState() =>
      CancellationPolicyScreenState();
}

class CancellationPolicyScreenState extends State<CancellationPolicyScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final _formKey = GlobalKey<FormState>();
  final List<CancellationRule> _rules = [];

  // Controllers for text fields
  final _propertyRulesController = TextEditingController();
  final _cancellationPolicyController = TextEditingController();
  int newid = 1;

  @override
  void initState() {
    super.initState();
    // Add one initial rule
    _rules.add(CancellationRule(id: newid++));
    _populateFields();
  }

  void _populateFields() {
    if (widget.cancellationdata != null) {
      final contact = widget.cancellationdata!.config;
      setState(() {
        _propertyRulesController.text = contact.propertyRules ?? '';
        _cancellationPolicyController.text = contact.cancellationPolicy ?? '';

        if (contact.cancellationPolicyRules != null &&
            contact.cancellationPolicyRules!.isNotEmpty) {
          _rules.clear();
          for (var rule in contact.cancellationPolicyRules!) {
            final newRule = CancellationRule(
              id: rule.cancellationPolicyId ?? 0,
            );
            String daytext = rule.day?.toString() ?? '';
            if (daytext.endsWith(".0")) {
              daytext = daytext.substring(0, daytext.length - 2);
            }
            newRule.daysController.text = daytext;
            String penaltyText = rule.percentage?.toString() ?? '';
            if (penaltyText.endsWith(".0")) {
              penaltyText = penaltyText.substring(0, penaltyText.length - 2);
            }
            newRule.penaltyController.text = penaltyText;
            _rules.add(newRule);
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _propertyRulesController.dispose();
    _cancellationPolicyController.dispose();
    for (var rule in _rules) {
      rule.daysController.dispose();
      rule.penaltyController.dispose();
    }
    super.dispose();
  }

  void _addRule() {
    setState(() {
      _rules.add(CancellationRule(id: newid++));
    });
  }

  void _removeRule(int index) {
    if (_rules.length > 1) {
      setState(() {
        _rules[index].daysController.dispose();
        _rules[index].penaltyController.dispose();
        _rules.removeAt(index);
      });
    }
  }

  Map<String, dynamic> getCancellationPolicyData() {
    return {
      'propertyRules': _propertyRulesController.text.trim(),
      'cancellationPolicy': _cancellationPolicyController.text.trim(),
      'CancellationPolicyRules': _rules
          .map(
            (rule) => {
              'CancellationPolicyId': rule.id,
              'Day': int.tryParse(rule.daysController.text.trim()) ?? 0,
              'Percentage':
                  double.tryParse(rule.penaltyController.text.trim()) ?? 0.0,
            },
          )
          .toList(),
    };
  }

  List<CancellationRuleModel> getCancellationRules() {
    return _rules
        .map((rule) {
          return CancellationRuleModel(
            day: int.tryParse(rule.daysController.text.trim()),
            percentage: double.tryParse(rule.penaltyController.text.trim()),
          );
        })
        .where((rule) => rule.day != null || rule.percentage != null)
        .toList();
  }

  bool validateCancellationPolicy() {
    return true;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    final isTablet = ScreenUtil().screenWidth > 600;
    print(widget.cancellationdata?.config.toJson());
    return Scaffold(
      backgroundColor: Color(0xFFF4F5F4),

      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Container(
            margin: EdgeInsets.all(12.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // Main container with border
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: const Color(0xFFE5E5E5)),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 10.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Cancellation Policy Rules",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF3A3C43),
                            ),
                          ),
                          SizedBox(
                            width: isTablet ? 80.w : 80.w,
                            child: ElevatedButton.icon(
                              onPressed: _addRule,
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                backgroundColor: const Color(0xFFF4FFF1),
                                foregroundColor: const Color(0xFF75985E),
                                side: BorderSide(
                                  color: const Color(0xFFEEF6FD),
                                ),
                                padding: EdgeInsets.symmetric(
                                  vertical: isTablet ? 5.h : 8.h,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                              ),
                              icon: Icon(
                                Icons.add_circle_rounded,
                                size: isTablet ? 12.sp : 20.sp,
                              ),
                              // Image.asset(
                              //   'assets/images/schedule_housekeeping.png',
                              //   width: isTablet ? 12.w : 16.w,
                              //   height: isTablet ? 12.h : 16.h,
                              //   fit: BoxFit.contain,
                              // ),
                              label: Text(
                                "Add Rule",
                                style: TextStyle(
                                  fontSize: isTablet ? 6.sp : 10.sp,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Rules list
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _rules.length,
                        itemBuilder: (context, index) {
                          final rule = _rules[index];
                          return Column(
                            children: [
                              if (index > 0) SizedBox(height: 12.h),

                              // Rule container with border
                              Container(
                                padding: EdgeInsets.all(12.w),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Column(
                                  children: [
                                    // Header row with delete button
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Rule ${index + 1}",
                                          style: TextStyle(
                                            fontSize: isTablet ? 7.sp : 11.sp,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF383A41),
                                          ),
                                        ),
                                        if (_rules.length > 1)
                                          GestureDetector(
                                            onTap: () => _removeRule(index),
                                            child: Container(
                                              padding: EdgeInsets.all(4.w),
                                              decoration: BoxDecoration(
                                                color: Colors.red.shade50,
                                                borderRadius:
                                                    BorderRadius.circular(4.r),
                                              ),
                                              child: Icon(
                                                Icons.delete_outline,
                                                size: isTablet ? 12.sp : 16.sp,
                                                color: Colors.red,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    SizedBox(height: 12.h),

                                    // Days field
                                    buildRowField(
                                      iconPath: 'assets/images/date.png',
                                      label: "Days",
                                      controller: rule.daysController,
                                      hint: "--Enter No.of.Days--",
                                      keyboardType: TextInputType.number,
                                      isRequired: false,
                                      isTablet: isTablet,
                                      context: context,
                                    ),
                                    SizedBox(height: 12.h),

                                    // Penalty field
                                    buildRowField(
                                      iconPath: 'assets/images/penalaty.png',
                                      label: "Penalty",
                                      controller: rule.penaltyController,
                                      hint: "--Enter Percentage--",
                                      keyboardType: TextInputType.number,
                                      isRequired: false,
                                      isTablet: isTablet,
                                      context: context,
                                      suffixtext: '%',
                                      inputformatter: [
                                        FilteringTextInputFormatter.allow(
                                          RegExp(
                                            r'^(?:100(?:\.0{0,2})?|\d{1,2}(?:\.\d{0,2})?)$',
                                          ),
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: 12.h),


                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),

                      SizedBox(height: 16.h),

                      // Add Rules button
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                Container(
                  height: 240.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: const Color(0xFFE5E5E5)),
                  ),
                  child: Column(
                    children: [
                      SizedBox(height: 12.h),

                      Padding(
                        padding: const EdgeInsets.only(left: 8.0,right: 8),
                        child: _buildBoxedAddressField(
                          icon: 'assets/images/addon_name.png',
                          label: "Property Rules",
                          hint: "Enter property rules...",
                          controller: _propertyRulesController,
                        ),
                      ),

                      SizedBox(height: 12.h),

                      Padding(
                        padding: const EdgeInsets.only(left: 8.0,right: 8),
                        child: _buildBoxedAddressField(
                          icon: 'assets/images/addon_name.png',
                          label: "Cancellation Policy",
                          hint: "Enter Cancellation policy...",
                          controller: _cancellationPolicyController,
                        ),
                      ),
                      SizedBox(height: 12.h),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CancellationRule {
  final int id;
  final TextEditingController daysController = TextEditingController();
  final TextEditingController penaltyController = TextEditingController();

  CancellationRule({required this.id});
}

Widget _buildBoxedAddressField({
  required String icon,
  required String label,
  required String hint,
  required TextEditingController controller,
}) {
  final bool isTablet = ScreenUtil().screenWidth > 600;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Image.asset(
            icon,
            width: isTablet ? 10.w : 19.w,
            height: isTablet ? 10.h : 19.h,
          ),
          SizedBox(width: 6.w),
          Text(
            label,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.5.sp,
              color: const Color(0xFF3A3C43),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      SizedBox(height: 4.h),
      Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF8F8F8),
          borderRadius: BorderRadius.circular(6.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
        child: TextField(
          controller: controller,
          maxLines: 3,
          style: TextStyle(fontSize: isTablet ? 8.sp : 13.sp),
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: hint,
            hintStyle: TextStyle(
              color: const Color(0xFF666666),
              fontSize: isTablet ? 8.sp : 12.sp,
            ),
          ),
        ),
      ),
    ],
  );
}
