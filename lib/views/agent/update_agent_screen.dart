import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:hms_backoffice/views/agent/agent_details.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:provider/provider.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../models/travel_agent/travel_agent_response_model.dart';
import '../../providers/travel_agent/create_agent_provider.dart';
import '../../providers/travel_agent/travel_agent_provider.dart';
import '../../widgets/new_label_fields.dart';
import 'agent_main_screen.dart';

class UpdateAgentScreen extends StatefulWidget {
  final int? agentId;
  final TravelAgentItem? agentData;
  final bool canEditAndDelete;

  const UpdateAgentScreen({
    super.key,
    this.agentId,
    this.agentData,
    required this.canEditAndDelete,
  });

  @override
  State<UpdateAgentScreen> createState() => _UpdateAgentScreenState();
}

class _UpdateAgentScreenState extends State<UpdateAgentScreen> {
  final TextEditingController _agentNameController = TextEditingController();
  final TextEditingController _contactPersonNameController =
      TextEditingController();
  final TextEditingController _contactNumberController =
      TextEditingController();
  final TextEditingController _alternateNumberController =
      TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _commissionValueController =
      TextEditingController();
  final TextEditingController _creditLimitController = TextEditingController();

  final double fieldGap = 12.0;

  String? selectedAgentType;
  String? selectedCommissionType;
  String? selectedCommissionAppliedOn;
  String? selectedBillingCycle;
  String? selectedSettlementType;
  String? selectedPaymentTerms;
  bool? agentstatus;

  @override
  void initState() {
    super.initState();
    _populateFormData();
  }

  void _populateFormData() {
    if (widget.agentData != null) {
      final agent = widget.agentData!;

      // Set text controller values
      _agentNameController.text = agent.agentName;
      _contactPersonNameController.text = agent.contactPersonName;
      _contactNumberController.text = agent.contactNumber;
      _alternateNumberController.text = agent.alternateNumber ?? '';
      _addressController.text = agent.address;
      _commissionValueController.text = agent.commissionValue.toStringAsFixed(
        0,
      );
      _creditLimitController.text = agent.creditLimit.toStringAsFixed(0);
      agentstatus = agent.status ?? true;

      // Set dropdown values
      setState(() {
        selectedAgentType = agent.agentType;
        selectedCommissionType = agent.commissionType;
        selectedCommissionAppliedOn = agent.commissionAppliedOn;
        selectedBillingCycle = agent.billingCycle;
        selectedSettlementType = agent.settlementType;
        selectedPaymentTerms = agent.paymentTerms;
      });
    }
  }

  @override
  void dispose() {
    _agentNameController.dispose();
    _contactPersonNameController.dispose();
    _contactNumberController.dispose();
    _alternateNumberController.dispose();
    _addressController.dispose();
    _commissionValueController.dispose();
    _creditLimitController.dispose();
    super.dispose();
  }

  Future<void> _updateAgent() async {
    final provider = Provider.of<CreateTAgentProvider>(context, listen: false);

    if (_agentNameController.text.isEmpty) {
      ToastService.showError(context, 'Please enter Agent Name');
      return;
    }

    if (selectedAgentType == null) {
      ToastService.showError(context, 'Please select Agent Type');
      return;
    }

    if (_contactPersonNameController.text.isEmpty) {
      ToastService.showError(context, 'Please enter Contact Person Name');
      return;
    }

    if (_contactNumberController.text.isEmpty) {
      ToastService.showError(context, 'Please enter Contact Number');
      return;
    }

    if (_contactNumberController.text.length != 10) {
      ToastService.showError(context, 'Contact Number must be 10 digits');
      return;
    }

    // Validate that contact number contains only digits
    if (!RegExp(r'^[0-9]+$').hasMatch(_contactNumberController.text)) {
      ToastService.showError(
        context,
        'Contact Number must contain only digits',
      );
      return;
    }

    // Validate alternate number if provided
    if (_alternateNumberController.text.isNotEmpty) {
      if (_alternateNumberController.text.length != 10) {
        ToastService.showError(context, 'Alternate Number must be 10 digits');
        return;
      }
      if (!RegExp(r'^[0-9]+$').hasMatch(_alternateNumberController.text)) {
        ToastService.showError(
          context,
          'Alternate Number must contain only digits',
        );
        return;
      }
    }

    // Validate commission value if commission type is selected
    if (selectedCommissionType != null && selectedCommissionType!.isNotEmpty) {
      if (_commissionValueController.text.isEmpty) {
        ToastService.showError(context, 'Please enter Commission Value');
        return;
      }

      // Parse commission value to ensure it's a valid number
      final commissionValue = int.tryParse(
        _commissionValueController.text.trim(),
      );
      if (commissionValue == null) {
        ToastService.showError(
          context,
          'Commission Value must be a valid number',
        );
        return;
      }

      // Additional validation for percentage type
      if (selectedCommissionType == "Percentage" &&
          (commissionValue < 0 || commissionValue > 100)) {
        ToastService.showError(context, 'Percentage must be between 0 and 100');
        return;
      }

      // Validate commission applied on when commission type is selected
      if (selectedCommissionAppliedOn == null ||
          selectedCommissionAppliedOn!.isEmpty) {
        ToastService.showError(context, 'Please select Commission Applied On');
        return;
      }
    }

    // Validate billing cycle
    if (selectedBillingCycle == null || selectedBillingCycle!.isEmpty) {
      ToastService.showError(context, 'Please select Billing Cycle');
      return;
    }

    // Validate settlement type
    if (selectedSettlementType == null || selectedSettlementType!.isEmpty) {
      ToastService.showError(context, 'Please select Settlement Type');
      return;
    }

    // Validate credit limit
    if (_creditLimitController.text.isEmpty) {
      ToastService.showError(context, 'Please enter Credit Limit');
      return;
    }

    final CreditLimit = int.tryParse(_creditLimitController.text.trim());
    if (CreditLimit == null) {
      ToastService.showError(context, 'Credit Limit must be a valid number');
      return;
    }

    if (CreditLimit < 0) {
      ToastService.showError(context, 'Credit Limit cannot be negative');
      return;
    }

    // Validate payment terms
    if (selectedPaymentTerms == null || selectedPaymentTerms!.isEmpty) {
      ToastService.showError(context, 'Please select Payment Terms');
      return;
    }

    final contactNumber =
        int.tryParse(_contactNumberController.text.trim()) ?? 0;

    final alternateNumber = _alternateNumberController.text.isEmpty
        ? 0
        : int.tryParse(_alternateNumberController.text.trim()) ?? 0;

    final commissionValue = _commissionValueController.text.isEmpty
        ? 0
        : int.tryParse(_commissionValueController.text.trim()) ?? 0;

    final creditLimit = _creditLimitController.text.isEmpty
        ? 0
        : int.tryParse(_creditLimitController.text.trim()) ?? 0;
    final success = await provider.updateTAgent(
      id: widget.agentData!.id,
      agentName: _agentNameController.text.trim(),
      agentType: selectedAgentType ?? '',
      contactPersonName: _contactPersonNameController.text.isEmpty
          ? ''
          : _contactPersonNameController.text.trim(),
      contactNumber: contactNumber,
      alternateNumber: alternateNumber,
      address: _addressController.text.isEmpty
          ? ''
          : _addressController.text.trim(),
      commissionType: selectedCommissionType ?? '',
      commissionValue: commissionValue,
      commissionAppliedOn: selectedCommissionAppliedOn ?? '',
      billingCycle: selectedBillingCycle ?? '',
      settlementType: selectedSettlementType ?? '',
      creditLimit: creditLimit,
      paymentTerms: selectedPaymentTerms ?? '',
      status: agentstatus ?? true,
    );

    if (success && mounted) {
      ToastService.showSuccess(context, 'Agent updated successfully!');
      final travelAgentProvider = Provider.of<TravelAgentProvider>(
        context,
        listen: false,
      );

      await travelAgentProvider.fetchTravelAgents(
        statusType: 'all',
        loadMore: false,
      );

      pushFast(context, AgentMainScreen(), ms: 100);
    } else {
      ToastService.showError(context, 'Failed to update agent');
    }
  }

  void _clearForm() {
    _agentNameController.clear();
    _contactPersonNameController.clear();
    _contactNumberController.clear();
    _alternateNumberController.clear();
    _addressController.clear();
    _commissionValueController.clear();
    _creditLimitController.clear();
    setState(() {
      selectedAgentType = null;
      selectedCommissionType = null;
      selectedCommissionAppliedOn = null;
      selectedBillingCycle = null;
      selectedSettlementType = null;
      selectedPaymentTerms = null;
    });

    // Clear provider messages
    final provider = Provider.of<CreateTAgentProvider>(context, listen: false);
    provider.clearMessages();
    provider.clearAgentData();
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return ChangeNotifierProvider(
      create: (context) => CreateTAgentProvider(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        appBar: GradientAppBar(title: "Update Agent"), // Changed title
        body: Consumer<CreateTAgentProvider>(
          builder: (context, provider, child) {
            return Stack(
              children: [
                SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 16.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Update agent details to modify the profile.",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          color: Colors.black87,
                        ),
                      ),

                      SizedBox(height: 10.h),

                      /// Agent Details Container
                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            buildLabelFieldWithIcon(
                              label: "Agent Name",
                              hint: "Enter Agent Name",
                              controller: _agentNameController,
                              iconPath: 'assets/images/agent_name.png',
                              isRequired: true,
                            ),
                            SizedBox(height: fieldGap.h),

                            Row(
                              children: [
                                Image.asset(
                                  "assets/images/agent_name.png",
                                  height: isTablet ? 17.h : 20.h,
                                  width: isTablet ? 17.w : 20.w,
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: buildHyphenNewDropdown<String>(
                                    label: "Agent Type",
                                    hint: "Select",
                                    value: selectedAgentType,
                                    isRequired: true,
                                    items: [
                                      "Travel Agent",
                                      "Corporate",
                                      "OTA",
                                      "Broker",
                                      "Sales Partner",
                                    ],
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() => selectedAgentType = val);
                                      }
                                    },
                                    getItemLabel: (item) => item,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: fieldGap.h),

                            buildLabelFieldWithIcon(
                              label: "Contact Person Name",
                              hint: "Enter Contact Person Name",
                              controller: _contactPersonNameController,
                              iconPath: 'assets/images/contact_person_name.png',
                              isRequired: true,
                            ),
                            SizedBox(height: fieldGap.h),

                            buildLabelFieldWithIcon(
                              label: "Contact Number",
                              hint: "Enter Contact Number",
                              controller: _contactNumberController,
                              iconPath: 'assets/images/phone_icon.png',
                              isRequired: true,
                              keyboardType: TextInputType.phone,
                            ),
                            SizedBox(height: fieldGap.h),

                            buildLabelFieldWithIcon(
                              label: "Alternate Number",
                              hint: "Enter Alternate Number",
                              controller: _alternateNumberController,
                              iconPath:
                                  'assets/images/alternate_phone_number.png',
                              isRequired: true,
                              keyboardType: TextInputType.phone,
                            ),
                            SizedBox(height: fieldGap.h),

                            buildCommonDescriptionField(
                              controller: _addressController,
                              label: "Address",
                              hint: "Enter address",
                              isRequired: true,
                              maxlines: 3,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 15.h),

                      Text(
                        "Commission Settings",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w900,
                          color: Colors.black87,
                        ),
                      ),

                      SizedBox(height: 10.h),

                      /// Commission Settings Container
                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(5.r),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  "assets/images/commission_type.png",
                                  height: isTablet ? 17.h : 20.h,
                                  width: isTablet ? 17.w : 20.w,
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: buildHyphenNewDropdown<String>(
                                    label: "Commission Type",
                                    hint: "Select",
                                    isRequired: true,
                                    value: selectedCommissionType,
                                    items: ["Percentage", "Fixed Amount"],
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(
                                          () => selectedCommissionType = val,
                                        );
                                      }
                                    },
                                    getItemLabel: (item) => item,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: fieldGap.h),

                            buildHypenLabeledField(
                              "Commission Value",
                              "Enter Value",
                              controller: _commissionValueController,
                              isRequired: true,
                              hintImagePath:
                                  "assets/images/commission_value.png",
                              keyboardType: TextInputType.number,
                              suffixIcon: selectedCommissionType == "Percentage"
                                  ? Padding(
                                      padding: EdgeInsets.only(right: 8.w),
                                      child: Text(
                                        "%",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                    )
                                  : Container(
                                      height: isTablet ? 17.h : 20.h,
                                      width: isTablet ? 17.w : 20.w,
                                      margin: EdgeInsets.only(right: 8.w),
                                      child: Image.asset(
                                        "assets/images/rupees_sym.png",
                                        height: isTablet ? 17.h : 20.h,
                                        width: isTablet ? 17.w : 20.w,
                                      ),
                                    ),
                            ),
                            SizedBox(height: fieldGap.h),

                            Row(
                              children: [
                                Image.asset(
                                  "assets/images/commission_applied.png",
                                  height: isTablet ? 17.h : 20.h,
                                  width: isTablet ? 17.w : 20.w,
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: buildHyphenNewDropdown<String>(
                                    label: "Commission Applied On",
                                    hint: "Select",
                                    value: selectedCommissionAppliedOn,
                                    isRequired: true,
                                    items: [
                                      "Room Tariff",
                                      "Room Night",
                                      "Total Bill",
                                    ],
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(
                                          () =>
                                              selectedCommissionAppliedOn = val,
                                        );
                                      }
                                    },
                                    getItemLabel: (item) => item,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 20.h),

                      Text(
                        "Billing & Settlement",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w900,
                          color: Colors.black87,
                        ),
                      ),

                      SizedBox(height: 10.h),

                      /// Billing & Settlement Container
                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(5.r),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  "assets/images/billing_cycle.png",
                                  height: isTablet ? 17.h : 20.h,
                                  width: isTablet ? 17.w : 20.w,
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: buildHyphenNewDropdown<String>(
                                    label: "Billing Cycle",
                                    hint: "Select billing cycle",
                                    isRequired: true,
                                    value: selectedBillingCycle,
                                    items: [
                                      "Daily",
                                      "Weekly",
                                      "Monthly",
                                      "End of Stay",
                                    ],
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(
                                          () => selectedBillingCycle = val,
                                        );
                                      }
                                    },
                                    getItemLabel: (item) => item,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: fieldGap.h),

                            Row(
                              children: [
                                Image.asset(
                                  "assets/images/settlement_type.png",
                                  height: isTablet ? 17.h : 20.h,
                                  width: isTablet ? 17.w : 20.w,
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: buildHyphenNewDropdown<String>(
                                    label: "Settlement Type",
                                    hint: "Settlement type",
                                    isRequired: true,
                                    value: selectedSettlementType,
                                    items: ["Credit", "Cash", "Cheque", "Upi"],
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(
                                          () => selectedSettlementType = val,
                                        );
                                      }
                                    },
                                    getItemLabel: (item) => item,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: fieldGap.h),

                            buildHypenLabeledField(
                              "Credit Limit",
                              "Enter credit limit",
                              controller: _creditLimitController,
                              hintImagePath: "assets/images/credit_limit.png",
                              keyboardType: TextInputType.number,
                              isRequired: true,
                              suffixIcon: Container(
                                height: isTablet ? 10.sp : 20.sp,
                                width: isTablet ? 10.sp : 20.sp,
                                margin: EdgeInsets.only(right: 8.w),
                                child: Image.asset(
                                  "assets/images/rupees_sym.png",
                                  height: isTablet ? 10.sp : 20.sp,
                                  width: isTablet ? 10.sp : 20.sp,
                                ),
                              ),
                            ),
                            SizedBox(height: fieldGap.h),

                            Row(
                              children: [
                                Image.asset(
                                  "assets/images/payment_termss.png",
                                  height: isTablet ? 17.h : 20.h,
                                  width: isTablet ? 17.w : 20.w,
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: buildHyphenNewDropdown<String>(
                                    label: "Payment Terms",
                                    hint: "Select Payment Terms",
                                    value: selectedPaymentTerms,
                                    isRequired: true,

                                    items: [
                                      "Net30",
                                      "Net15",
                                      "Net60",
                                      "EOM",
                                      "Net45",
                                    ],
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(
                                          () => selectedPaymentTerms = val,
                                        );
                                      }
                                    },
                                    getItemLabel: (item) => item,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 10.h),
                      Row(
                        children: [
                          Image.asset(
                            "assets/images/status.png",
                            width: isTablet ? 18.w : 22.w,
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Text(
                              "Status",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          Transform.scale(
                            scale: 0.9,
                            child: Switch(
                              value: agentstatus!,
                              activeColor: Colors.white,
                              activeTrackColor: const Color.fromARGB(
                                255,
                                14,
                                105,
                                240,
                              ),
                              inactiveThumbColor: const Color.fromARGB(
                                255,
                                173,
                                163,
                                163,
                              ),
                              inactiveTrackColor: const Color(0xFFE0E0E0),
                              trackOutlineColor: WidgetStateProperty.all(
                                Colors.transparent,
                              ),
                              splashRadius: 0,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              onChanged: (v) => setState(() => agentstatus = v),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                if (provider.isLoading)
                  Container(
                    color: Colors.black.withOpacity(0.5),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            );
          },
        ),

        bottomNavigationBar: Consumer<CreateTAgentProvider>(
          builder: (context, provider, child) {
            return Container(
              padding: EdgeInsets.all(16.w),
              color: Colors.white,
              child: SizedBox(
                height: isTablet ? 30.h : 35.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF75985E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.r),
                    ),
                  ),
                  onPressed: provider.isLoading ? null : _updateAgent,
                  child: provider.isLoading
                      ? SizedBox(
                          height: 20.h,
                          width: 20.h,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : Text(
                          "Update Agent", // Changed button text
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w600,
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
}
