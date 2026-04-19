import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/providers/web_config/get_web_config_provider.dart';
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:provider/provider.dart';

import '../../models/web_config/web_config_model.dart';
import '../../providers/web_config/web_config_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import 'cancellation_policy_screen.dart';
import 'configuration_screen.dart';
import 'contact_details_screen.dart';

class WebConfigScreen extends StatefulWidget {
  final GetWebConfigProvider webconfig;

  const WebConfigScreen({super.key, required this.webconfig});

  @override
  State<WebConfigScreen> createState() => _WebConfigScreenState();
}

class _WebConfigScreenState extends State<WebConfigScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TabController _tabController;
  final GlobalKey<ConfigurationScreenState> _configurationKey =
      GlobalKey<ConfigurationScreenState>();
  final GlobalKey<CancellationPolicyScreenState> _cancellationPolicyKey =
      GlobalKey<CancellationPolicyScreenState>();
  final GlobalKey<ContactDetailsScreenState> _contactDetailsKey =
      GlobalKey<ContactDetailsScreenState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    widget.webconfig.addListener(_onProviderChanged);

    if (widget.webconfig.webConfiguration == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.webconfig.fetchWebConfig();
      });
    }
  }

  void _onProviderChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _saveConfiguration() async {
    final configData =
        _configurationKey.currentState?.getConfigurationData() ?? {};
    final cancellationData =
        _cancellationPolicyKey.currentState?.getCancellationPolicyData() ?? {};
    final contactData =
        _contactDetailsKey.currentState?.getContactDetailsData() ?? {};
    final cancellationRules =
        _cancellationPolicyKey.currentState?.getCancellationRules() ?? [];
    String? storedOrgId = await const FlutterSecureStorage().read(
      key: 'organizationId',
    );
    int orgId = int.tryParse(storedOrgId ?? '1') ?? 1;

    if (configData['invoiceHeading'].isEmpty) {
      ToastService.showError(context, 'Please Enter the Invoice Heading');
      return;
    }
    if (configData['invoiceName'].isEmpty) {
      ToastService.showError(context, 'Please Enter the Invoice Name');
      return;
    }
    // if(configData['logoImage'] == null && configData['existingImage'] == null){
    //   ToastService.showError(context, 'Please Upload the Logo');
    //   return;
    // }

    try {
      final webConfigModel = WebConfigModel(
        configurationId:
            widget.webconfig.webConfiguration?.config.configurationId,
        organizationId: orgId,
        invoiceHeading: configData['invoiceHeading'] ?? '',
        invoiceName: configData['invoiceName'] ?? '',
        gstin: configData['gstin'] ?? '',
        checkInTime: configData['checkInTime'] ?? '09:00',
        checkOutTime: configData['checkOutTime'] ?? '21:00',
        maximumReservation: configData['maximumReservation'] ?? 0,
        invoiceAddress: configData['invoiceAddress'] ?? '',
        specialInstructions: null,
        propertyRules: cancellationData['propertyRules'],
        cancellationPolicy: cancellationData['cancellationPolicy'],
        mobileNo: contactData['mobileNo'],
        email: contactData['email'],
        facebook: contactData['facebook'],
        instagram: contactData['instagram'],
        twitter: contactData['twitter'],
        googleMapUrl: contactData['googleMapUrl'],
        taxSplitUp: configData['taxSplitUp'] ?? false,
        averageRate: configData['averageRate'] ?? false,
        maximumRate: configData['maximumRate'] ?? false,
        minimumRate: configData['minimumRate'] ?? false,
        cancellationPolicyRules: cancellationRules,
        InvoiceLogo:
            configData['logoImage'] == null &&
                configData['existingImage'] == null
            ? null
            : configData['logoImage'],
        signatureImage: configData['signatureImage'],
        openForBooking: configData['OpenForBooking'] == 'Yes' ? true : false,
      );
      print('The request json is ${webConfigModel.toJson()}');
      final webConfigProvider = Provider.of<WebConfigProvider>(
        context,
        listen: false,
      );
      webConfigProvider.updateConfigData(
        config: webConfigModel,
        rules: cancellationRules,
      );

      // Save configuration
      final success = await webConfigProvider.saveWebConfig();

      if (success) {
        NavigationHelper.navigateToMasterControl(context);
        ToastService.showSuccess(context, 'Configuration saved successfully!');
      } else {
        ToastService.showError(context, 'Failed to save configuration');
      }
    } catch (e) {
      ToastService.showError(context, 'Error saving configuration: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final configData = widget.webconfig.webConfiguration;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          await NavigationHelper.navigateToMasterControl(context);
        }
      },
      child: Scaffold(
        appBar: GradientAppBar(
          title: "Web Config",
          onBack: () => NavigationHelper.navigateToMasterControl(context),
        ),
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Form(
            key: _formKey,
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        vertical: 8.h,
                        horizontal: 16.w,
                      ),
                      color: const Color(0xFFF4F5F4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Adjust system behavior, and features from a single configuration panel.",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF383A41),
                            ),
                          ),
                          SizedBox(height: 8.h),

                          Container(
                            height: isTablet ? 28.h : 34.h,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8.r),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF000000,
                                  ).withOpacity(0.12),
                                  blurRadius: 32,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: TabBar(
                              controller: _tabController,
                              overlayColor: MaterialStateProperty.all(
                                Colors.transparent,
                              ),
                              dividerColor: Colors.transparent,
                              indicator: BoxDecoration(
                                color: const Color(0xFF75985E),
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              indicatorSize: TabBarIndicatorSize.tab,
                              indicatorPadding: EdgeInsets.symmetric(
                                vertical: 4.h,
                                horizontal: 4.w,
                              ),
                              labelPadding: EdgeInsets.symmetric(
                                horizontal: isTablet ? 18.w : 8.w,
                              ),

                              labelColor: Colors.white,
                              labelStyle: TextStyle(
                                fontSize: isTablet ? 7.sp : 9.sp,
                                fontWeight: FontWeight.w600,
                              ),
                              unselectedLabelColor: Colors.black,
                              unselectedLabelStyle: TextStyle(
                                fontSize: isTablet ? 7.sp : 9.sp,
                                fontWeight: FontWeight.w500,
                              ),

                              tabs: const [
                                Tab(text: "Configuration"),
                                Tab(text: "Cancellation Policy"),
                                Tab(text: "Contact Details"),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          ConfigurationScreen(
                            key: _configurationKey,
                            configuration_data: configData,
                          ),
                          CancellationPolicyScreen(
                            key: _cancellationPolicyKey,
                            cancellationdata: configData,
                          ),
                          ContactDetailsScreen(
                            key: _contactDetailsKey,
                            contactdata: configData,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 5.h),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: Colors.grey.shade300, width: 1.0),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveConfiguration,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF75985E),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: isTablet ? 7.h : 8.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                elevation: 0,
              ),
              child: Text(
                "Save Configuration",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
