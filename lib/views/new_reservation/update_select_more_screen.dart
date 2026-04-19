import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/models/stay_view/stay_view_model.dart';
import 'package:provider/provider.dart' show Consumer, Provider, ReadContext;
import 'package:responsive_builder/responsive_builder.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/helpers.dart';
import '../../models/stay_view/check_availablity_bybranch_model.dart';
import '../../providers/packages/package_provider.dart';
import '../../providers/service/service_provider.dart';

class UpdateSelectMoreScreen extends StatefulWidget {
  final Map<String, dynamic>? previousSelection;
  final List<AvailableByBranchAddOnModel>? addOnData;
  final int personCount;

  const UpdateSelectMoreScreen({
    super.key,
    this.previousSelection,
    this.addOnData,
    this.personCount = 0,
  });

  @override
  State<UpdateSelectMoreScreen> createState() => _UpdateSelectMoreScreenState();
}

class _UpdateSelectMoreScreenState extends State<UpdateSelectMoreScreen> {
  String selectedTab = "Add-Ons";
  List<Map<String, dynamic>> _prefilledServices = [];
  Map<String, dynamic>? _prefilledPackage;

  bool isExpanded = false;
  bool _isTaxesExpanded = false;
  int? selectedPackageIndex;
  final ScrollController _serviceScrollController = ScrollController();
  final ScrollController _packageScrollController = ScrollController();

  List<Map<String, dynamic>> availableAddOns = [];
  Map<String, bool> dynamicAddOnSelection = {};
  Map<String, bool> dynamicServiceSelection = {};
  Map<String, int> serviceCountMap = {};

  @override
  void initState() {
    super.initState();

    if (widget.addOnData != null) {
      availableAddOns = widget.addOnData!.map((e) => {
        "id": e.addOnId,
        "title": e.addOnName,
        "price": e.price,
        "totalPrice": e.totalPrice,
        "description": e.description,
        "type": "Add-On",
        "tax": e.tax,
      },
      ).toList();

      for (var addon in availableAddOns) {
        dynamicAddOnSelection[addon["title"]] = false;
      }
    }
    debugPrint("AVAILABLE ADDONS:");
    for (final a in availableAddOns) {
      debugPrint(" - ${a["title"]}");
    }


    final previous = widget.previousSelection;

    debugPrint("PREVIOUS SELECTED ADDONS:");
    if (previous?["addOns"] != null) {
      for (final a in previous?["addOns"]) {
        debugPrint(" - ${a["title"]}");
      }
    } else {
      debugPrint(" - NONE");
    }


    if (previous != null && previous["addOns"] != null) {
      final List prevAddOns = previous["addOns"];

      for (final a in prevAddOns) {
        final String? prevTitle = a["title"]?.toString();
        if (prevTitle == null || prevTitle.isEmpty) continue;

        for (final addon in availableAddOns) {
          if (addon["title"] == prevTitle) {
            dynamicAddOnSelection[addon["title"]] = true;
          }
        }
      }
    }




    if (previous != null && previous["services"] != null) {
      final List services = previous["services"];
      for (var service in services) {
        final title = service["title"];
        final count = service["count"] ?? 1;
        if (title != null) {
          dynamicServiceSelection[title] = true;
          serviceCountMap[title] = count;
        }
      }
    }

    if (previous != null && previous["package"] != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final prevPkg = previous["package"];
        final prevPkgId = prevPkg["packageId"] is int ? prevPkg["packageId"] as int : int.tryParse('${prevPkg["packageId"]}');
        final prevPkgName = prevPkg["title"]?.toString();

        final provider = context.read<TouristPackageProvider>();

        void trySelect() {
          final packages = provider.touristPackageList;
          if (packages.isEmpty) return;
          final index = prevPkgId != null
              ? packages.indexWhere((p) => p.packageId == prevPkgId)
              : (prevPkgName != null ? packages.indexWhere((p) => p.packageName == prevPkgName) : -1);
          if (index != -1) {
            setState(() {
              selectedPackageIndex = index;
            });
            try { provider.removeListener(trySelect); } catch (_) {}
          }
        }

        trySelect();
        provider.addListener(trySelect);
      });
    }

    if (previous != null && previous["services"] != null) {
      final List services = previous["services"];
      _prefilledServices = services.map<Map<String, dynamic>>((s) => Map<String, dynamic>.from(s)).toList();
      try {
        final serviceProvider = context.read<GetAllServiceProvider>();
        if (serviceProvider.serviceList.isEmpty && !serviceProvider.isLoading) {
          serviceProvider.fetchServiceList(status: true);
        }
      } catch (_) {}
    }

    if (previous != null && previous["package"] != null) {
      _prefilledPackage = Map<String, dynamic>.from(previous["package"]);
      try {
        final packageProvider = context.read<TouristPackageProvider>();
        if (packageProvider.touristPackageList.isEmpty && !packageProvider.isLoading) {
          packageProvider.fetchTouristPackageList(status: true);
        }
      } catch (_) {}
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });

    _serviceScrollController.addListener(() {
      final provider = context.read<GetAllServiceProvider>();
      if (_serviceScrollController.position.pixels >=
          _serviceScrollController.position.maxScrollExtent - 200 &&
          !provider.isLoading &&
          provider.hasMore) {
        provider.fetchServiceList(loadMore: true, status: true);
      }
    });

    _packageScrollController.addListener(() {
      final packageProvider = context.read<TouristPackageProvider>();
      if (_packageScrollController.position.pixels >=
          _packageScrollController.position.maxScrollExtent - 200 &&
          !packageProvider.isLoading &&
          packageProvider.hasMore) {
        packageProvider.fetchTouristPackageList(loadMore: true, status: true);
      }
    });


  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        final isTablet = sizingInfo.deviceScreenType == DeviceScreenType.tablet;
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            backgroundColor: const Color(0xFFF4F5F4),
            bottomNavigationBar: SafeArea(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() => isExpanded = !isExpanded);
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 4.h),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Summary (incl. tax)",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF000000),
                              ),
                            ),
                            Container(
                              height: isTablet ? 25.h : 27.h,
                              width: isTablet ? 25.h : 29.h,
                              decoration: BoxDecoration(
                                color: const Color(0xffF9F9F9),
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                              child: Center(
                                child: Icon(
                                  isExpanded
                                      ? Icons.keyboard_arrow_up_rounded
                                      : Icons.keyboard_arrow_down_rounded,
                                  size:isTablet ? 18.sp :  24.sp,
                                  color: const Color(0xFF000000),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    if (isExpanded)
                      Padding(
                        padding: EdgeInsets.only(top: 4.h, bottom: 6.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _buildSelectedSummary(),
                        ),
                      ),

                    SizedBox(height: 8.h),
                    SizedBox(
                      width: double.infinity,
                      height: isTablet ? 30.h : 40.h,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF75985E),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                        onPressed: () {
                          final List<Map<String, dynamic>> addOns = [];
                          final List<Map<String, dynamic>> services = [];
                          Map<String, dynamic>? selectedPackage;

                          for (final entry in dynamicAddOnSelection.entries) {
                            if (entry.value) {
                              final addon = availableAddOns.cast<Map<String, dynamic>>().firstWhere(
                                    (a) => a["title"] == entry.key,
                                orElse: () => <String, dynamic>{},
                              );
                              if (addon.isNotEmpty) {
                                final double reportedBasePrice = (addon["price"] ?? null) is num ? (addon["price"] as num).toDouble() : double.nan;
                                final double reportedTotalPrice = (addon["totalPrice"] ?? addon["price"] ?? 0.0).toDouble();
                                final List taxList = (addon["tax"] ?? []) as List;
                                final double totalPct = taxList.fold<double>(0.0, (s, t) => s + ((t.taxPercentage as num).toDouble()));

                                double basePrice;
                                if (!reportedBasePrice.isNaN) {
                                  basePrice = reportedBasePrice;
                                } else if (totalPct > 0) {
                                  basePrice = reportedTotalPrice / (1 + totalPct / 100);
                                } else {
                                  basePrice = reportedTotalPrice;
                                }

                                final List<Map<String, dynamic>> taxDetails = (addon["tax"] as List<AvailableByBranchAddOnTax>?)
                                    ?.map<Map<String, dynamic>>((tax) {
                                  final taxAmount = double.parse((basePrice * (tax.taxPercentage / 100)).toStringAsFixed(2));
                                  return {
                                    "taxId": tax.taxId,
                                    "taxName": tax.taxName,
                                    "taxPercentage": tax.taxPercentage,
                                    "taxAmount": taxAmount,
                                    "itemTitle": addon["title"],
                                    "itemType": "Add-On",
                                  };
                                }).toList() ?? [];

                                final double totalTaxAmount = taxDetails.fold<double>(0.0, (sum, tax) => sum + (tax["taxAmount"] ?? 0.0));
                                final double totalWithTax = basePrice + totalTaxAmount;

                                addOns.add({
                                  "title": addon["title"],
                                  "subtitle": "Additional Add-On charge",
                                  "price": basePrice,
                                  "totalPrice": totalWithTax,
                                  "taxAmount": totalTaxAmount,
                                  "taxDetails": taxDetails,
                                  "type": "Add-On",
                                });
                              }
                            }
                          }

                          final serviceProvider = Provider.of<GetAllServiceProvider>(context, listen: false,);
                          final allServices = serviceProvider.serviceList;

                          dynamicServiceSelection.forEach((title, selected) {
                            if (selected) {
                              final matchedService = context.read<GetAllServiceProvider>().serviceList
                                  .firstWhereOrNull((s) => s.serviceName == title,);
                              if (matchedService != null) {
                                final int count = serviceCountMap[title] ?? 1;

                                final double unitPrice = matchedService.serviceCost;

                                final List<Map<String, dynamic>>taxDetails = matchedService.tax.map((t) {
                                  final totalBasePrice = unitPrice * count;
                                  final taxAmount = double.parse((totalBasePrice * (t.taxPercentage / 100)).toStringAsFixed(2),);

                                  return {
                                    "taxId": t.taxId,
                                    "taxName": t.taxName,
                                    "taxPercentage": t.taxPercentage,
                                    "taxAmount": taxAmount,
                                  };}).toList();

                                final totalTaxAmount = taxDetails.fold<double>(0.0,
                                      (sum, tax) => sum + (tax["taxAmount"] ?? 0.0),
                                );
                                final basePrice = unitPrice * count;
                                final totalWithTax = basePrice + totalTaxAmount;

                                services.add({
                                  "title": matchedService.serviceName,
                                  "subtitle": "Additional service charge",
                                  "price": matchedService.serviceCost,
                                  "totalPrice": totalWithTax,
                                  "taxAmount": totalTaxAmount,
                                  "taxDetails": taxDetails,
                                  "count": count,
                                  "type": "Service",
                                });

                              }
                            }
                          });
                          final packageProvider = Provider.of<TouristPackageProvider>(context, listen: false,);
                          final packageList = packageProvider.touristPackageList;
                          if (selectedPackageIndex != null && selectedPackageIndex! < packageList.length) {
                            final pkg = packageList[selectedPackageIndex!];
                            final int totalPersons = widget.personCount > 0 ? widget.personCount : 1;
                            final double pricePerPerson = pkg.packagePricePerPerson;
                            final double perPersonTax = pkg.taxes.fold<double>(0.0,
                                  (sum, t) => sum + (pricePerPerson * (t.taxPercentage / 100)),
                            );

                            final double perPersonWithTax = pricePerPerson + perPersonTax;
                            final double totalAmountWithTax = perPersonWithTax * totalPersons;

                            final List<Map<String, dynamic>> taxDetails = pkg.taxes.map((t) {
                              final taxAmountForPackage = (pricePerPerson * (t.taxPercentage / 100)) * totalPersons;
                              return {
                                "taxId": t.taxId,
                                "taxName": t.taxName,
                                "taxPercentage": t.taxPercentage,
                                "taxAmount": taxAmountForPackage,
                              };
                            }).toList();

                            final double totalTaxAmount = taxDetails.fold<double>(0.0, (sum, tax) => sum + (tax["taxAmount"] ?? 0.0));
                            final double basePrice = pricePerPerson * totalPersons;
                            final double totalWithTax = basePrice + totalTaxAmount;

                            selectedPackage = {
                              "title": pkg.packageName,
                              "subtitle": "Package charge per Person",
                              "price": pricePerPerson,
                              "perPersonWithTax": perPersonWithTax,
                              "priceWithTax": perPersonWithTax,
                              "totalPrice": totalWithTax,
                              "totalAmountWithTax": totalAmountWithTax,
                              "taxAmount": totalTaxAmount,
                              "taxDetails": taxDetails,
                              "type": "Package",
                              "packageId": pkg.packageId,
                              "personCount": totalPersons,
                            };
                          }


                          final Map<String, dynamic> selectedData = {
                            "addOns": addOns,
                            "services": services,
                            "package": selectedPackage,
                            "isExpanded": true,
                            "personCount": widget.personCount,
                          };
                          Navigator.pop(context, selectedData);
                        },
                        child: Text(
                          "Add to Bookings",
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 14.sp,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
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
                "Select More",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: isTablet ? 8.sp : 14.sp,
                ),
              ),
              centerTitle: true,
            ),
            body: SingleChildScrollView(
              padding: EdgeInsets.all(14.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 240.w,
                    height: 32.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFFFF),
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 4.h,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        buildTab("Add-Ons"),
                        buildTab("Service"),
                        buildTab("Packages"),
                      ],
                    ),
                  ),
                  SizedBox(height: 14.h),
                  if (selectedTab == "Add-Ons") _buildAddOnsCard(),
                  if (selectedTab == "Service") _buildServicesCard(),
                  if (selectedTab == "Packages") _buildPackagesCard(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildTab(String title) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final bool isSelected = selectedTab == title;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedTab = title),
        child: Container(
          height:isTablet ? 20.h :  28.h,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF75985E) : Colors.transparent,
            borderRadius: BorderRadius.circular(isTablet ? 4.r : 6.r),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddOnsCard() {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Select Add-On",
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 13.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 8.h),

          if (availableAddOns.isNotEmpty)
            ...availableAddOns.map((addon) {
              final title = addon["title"];
              final price = addon["price"] ?? 0.0;
              final isSelected = dynamicAddOnSelection[title] ?? false;

              return Column(
                children: [
                  _buildAddonRow(
                    title,
                    "₹${price.toStringAsFixed(0)}",
                    isSelected,
                        (v) => setState(() {
                      if (v) {
                        for (var key in dynamicAddOnSelection.keys) {
                          dynamicAddOnSelection[key] = false;
                        }
                      }
                      dynamicAddOnSelection[title] = v;}), 1,
                    isService: false,
                    onIncrease: () {},
                    onDecrease: () {},
                  ),
                  Divider(color: const Color(0xFFEDEDED)),
                ],
              );
            }).toList()
          else
            Text(
              "No Add-Ons available for this room type.",
              style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp, color: Colors.grey),
            ),
        ],
      ),
    );
  }

  Widget _buildServicesCard() {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Consumer<GetAllServiceProvider>(
      builder: (context, provider, child) {
        if (provider.serviceList.isEmpty && !provider.isLoading) {
          provider.fetchServiceList(status: true);
        }

        if (provider.isLoading && provider.serviceList.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: CircularProgressIndicator(color: Color(0xFF75985E)),
            ),
          );
        }

        final services = provider.serviceList.where((s) => s.status).toList();

        if (services.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "No active services found.",
              style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp, color: Colors.grey),
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          height: 400.h,
          child: ListView.builder(
            controller: _serviceScrollController,
            itemCount: services.length + (provider.isLoading ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= services.length) {
                return const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF75985E)),
                  ),
                );
              }

              final service = services[index];
              final title = service.serviceName;
              final price = service.serviceCost;
              final bool isSelected = dynamicServiceSelection[title] ?? false;
              dynamicServiceSelection.putIfAbsent(title, () => false);
              serviceCountMap.putIfAbsent(title, () => 1);

              return Column(
                children: [
                  _buildAddonRow(
                    title,
                    "₹${price.toStringAsFixed(0)}",
                    isSelected,
                        (v) => setState(() {dynamicServiceSelection[title] = v;}),
                    serviceCountMap[title]!,
                    isService: true,
                    onIncrease: () {
                      setState(
                            () => serviceCountMap[title] = serviceCountMap[title]! + 1,
                      );
                    },
                    onDecrease: () {
                      setState(() {
                        if (serviceCountMap[title]! > 1) {
                          serviceCountMap[title] = serviceCountMap[title]! - 1;
                        }
                      });
                    },
                  ),
                  Divider(color: const Color(0xFFEDEDED)),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildAddonRow(
      String title,
      String subtitle,
      bool value,
      ValueChanged<bool> onChanged,
      int count, {
        required bool isService,
        required VoidCallback onIncrease,
        required VoidCallback onDecrease,
      }) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Transform.scale(
              scale: 0.8,
              child: Material(
                type: MaterialType.transparency,
                child: SwitchTheme(
                  data: SwitchThemeData(
                    thumbColor: MaterialStateProperty.all(Colors.white),
                    trackColor: MaterialStateProperty.resolveWith<Color>((states,) {
                      return states.contains(MaterialState.selected)
                          ? const Color(0xFF2563EB)
                          : const Color(0xFFE0E0E0);
                    }),
                    trackOutlineColor: WidgetStateProperty.all(Colors.transparent,),
                    trackOutlineWidth: WidgetStateProperty.all(0.0),
                  ),
                  child: Switch(
                    value: value,
                    onChanged: onChanged,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                  ),
                ),
              ),
            ),
            SizedBox(width: 6.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 140.w,
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize:isTablet ? 8.sp : 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    color: const Color(0xFF757575),
                  ),
                ),
              ],
            ),
          ],
        ),
        if (isService && value)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F6F6),
              borderRadius: BorderRadius.circular(6.r),
              border: Border.all(color: const Color(0xFFE2E2E2)),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onDecrease,
                  child:  Icon(
                    Icons.remove,
                    size: isTablet ? 10.sp : 18,
                    color: Color(0xFF75985E),
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  count.toString(),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: isTablet ? 8.sp : 13.sp,
                  ),
                ),
                SizedBox(width: 8.w),
                GestureDetector(
                  onTap: onIncrease,
                  child:  Icon(
                    Icons.add,
                    size: isTablet ? 10.sp : 18,
                    color: Color(0xFF75985E),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildPackagesCard() {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Consumer<TouristPackageProvider>(
      builder: (context, provider, child) {

        if (provider.touristPackageList.isEmpty && !provider.isLoading) {
          provider.fetchTouristPackageList(status: true);
        }
        if (provider.isLoading && provider.touristPackageList.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: CircularProgressIndicator(color: Color(0xFF75985E)),
            ),
          );
        }
        if (provider.touristPackageList.isEmpty) {

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "No packages found.",
              style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp, color: Colors.grey),
            ),
          );
        }

        final packages = provider.touristPackageList;
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          height: 400.h,
          child: ListView.builder(
            controller: _packageScrollController,
            itemCount: packages.length + (provider.isLoading ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= packages.length) {
                return const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF75985E)),
                  ),
                );
              }

              final pkg = packages[index];
              final bool isSelected = selectedPackageIndex == index;

              return Column(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () {
                      setState(() {
                        if (selectedPackageIndex == index) {
                          selectedPackageIndex = null;
                        } else {
                          selectedPackageIndex = index;
                        }
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFDFF8E3)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8.r),
                            child:  pkg.images.isNotEmpty
                                ? Image.network(
                              BaseUrl.imageUrl + pkg.images.first.imagePath,
                              width:  isTablet ? 40.w : 50.w,
                              height: isTablet ? 40.w : 50.w,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 59.45.w,
                                  height: 58.w,
                                  color: Colors.grey.shade300,
                                  child: Icon(
                                    Icons.broken_image,
                                    size: 28.sp,
                                    color: Colors.grey.shade600,
                                  ),
                                );
                              },
                            )
                                : Container(
                              width:isTablet ? 40.w :  50.w,
                              height: isTablet ? 40.w : 50.w,
                              color: Colors.grey.shade300,
                              child: Icon(
                                Icons.broken_image,
                                size: isTablet ? 18.sp : 28.sp,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${pkg.numberOfDays} DAYS",
                                  style: TextStyle(
                                    color: const Color(0xFF9C27B0),
                                    fontSize: isTablet ? 8.sp : 11.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  pkg.packageName,
                                  style: TextStyle(
                                    fontSize:isTablet ? 8.sp :  13.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  pkg.quickItinerary,
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 11.sp,
                                    color: Colors.grey[600],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "₹${pkg.packagePricePerPerson.toStringAsFixed(0)}",
                                style: TextStyle(
                                  color: const Color(0xFF00A651),
                                  fontSize: isTablet ? 8.sp : 13.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                "per person",
                                style: TextStyle(
                                  fontSize:isTablet ? 8.sp :  11.sp,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (index != packages.length - 1)
                    Divider(color: const Color(0xFFEDEDED), height: 10.h),
                ],
              );
            },
          ),
        );
      },
    );
  }

  List<Widget> _buildSelectedSummary() {
    final List<Widget> summary = [];
    double totalPrice = 0.0;
    double totalBasePrice = 0.0;
    final List<Map<String, dynamic>> allTaxes = [];
    final isTablet = ScreenUtil().screenWidth > 600;


    dynamicAddOnSelection.forEach((title, selected) {
      if (selected) {
        final addon = availableAddOns.cast<Map<String, dynamic>>().firstWhere(
              (a) => a["title"] == title,
          orElse: () => <String, dynamic>{},
        );
        if (addon.isNotEmpty) {
          final double finalAddOnTotal = (addon["totalPrice"] ?? addon["price"] ?? 0.0).toDouble();
          final double basePriceForTax = (addon["price"] != null)
              ? (addon["price"] as num).toDouble()
              : (() {
            final List taxesList = (addon["tax"] ?? []) as List;
            final double totalPct = taxesList.fold<double>(0.0, (s, t) => s + ((t.taxPercentage as num).toDouble()));
            return totalPct > 0 ? finalAddOnTotal / (1 + totalPct / 100) : finalAddOnTotal;
          })();
          final List<Map<String, dynamic>> taxDetails = (addon["tax"] as List<AvailableByBranchAddOnTax>?)
              ?.map<Map<String, dynamic>>((tax) {
            final taxAmount = double.parse((basePriceForTax * (tax.taxPercentage / 100)).toStringAsFixed(2));
            return {
              "taxId": tax.taxId,
              "taxName": tax.taxName,
              "taxPercentage": tax.taxPercentage,
              "taxAmount": taxAmount,
              "itemTitle": addon["title"],
              "itemType": "Add-On",
            };
          }).toList() ??
              [];
          final double totalTaxAmount = taxDetails.fold<double>(0.0, (sum, t) => sum + (t["taxAmount"] ?? 0.0));
          final double basePrice = basePriceForTax;
          final double totalWithTax = basePrice + totalTaxAmount;

          totalBasePrice += basePrice;
          totalPrice += totalWithTax;

          summary.add(_buildSummaryItem("$title (Add-On)", basePrice));
        }
      }
    });


    dynamicServiceSelection.forEach((title, selected) {
      if (selected) {
        final serviceProvider = context.read<GetAllServiceProvider>();
        final matchedService = serviceProvider.serviceList.firstWhereOrNull((s) => s.serviceName == title);
        if (matchedService != null) {
          final int count = serviceCountMap[title] ?? 1;
          final double unitPrice = matchedService.serviceCost;
          final totalTaxAmount = matchedService.tax.fold<double>(0.0, (sum, tax,) {
            final totalBasePrice = unitPrice * count;
            final taxAmount = double.parse((totalBasePrice * (tax.taxPercentage / 100)).toStringAsFixed(2),);
            return sum + taxAmount;
          });
          final basePrice = unitPrice * count;
          final totalWithTax = basePrice + totalTaxAmount;
          totalBasePrice += basePrice;
          totalPrice += totalWithTax;
          summary.add(_buildSummaryItem("$count× $title (Service)", basePrice));
        } else {
          final fallback = _prefilledServices.firstWhereOrNull((s) => (s["title"] ?? s["serviceName"]) == title);
          if (fallback != null) {
            final int count = (fallback["count"] ?? fallback["quantity"] ?? 1) as int;
            final double unitPrice = (fallback["price"] ?? fallback["basePrice"] ?? fallback["serviceCost"] ?? 0.0).toDouble();
            final taxDetailsRaw = (fallback["taxDetails"] ?? []) as List;
            final double totalTaxAmount = taxDetailsRaw.fold<double>(0.0, (sum, t) {
              final pct = ((t["taxPercentage"] ?? 0) as num).toDouble();
              final taxAmount = ((unitPrice * count) * pct) / 100;
              return sum + taxAmount;
            });
            final double basePrice = unitPrice * count;
            final double totalWithTax = basePrice + totalTaxAmount;
            totalBasePrice += basePrice;
            totalPrice += totalWithTax;
            summary.add(_buildSummaryItem("$count× $title (Service)", basePrice));
          }
        }
      }
    });

    if (selectedPackageIndex != null) {
      final packageProvider = context.read<TouristPackageProvider>();
      final packageList = packageProvider.touristPackageList;

      if (selectedPackageIndex! < packageList.length) {
        final pkg = packageList[selectedPackageIndex!];
        final int totalPersons = widget.personCount > 0 ? widget.personCount : 1;

        final double pricePerPerson = pkg.packagePricePerPerson;
        final double packageBasePrice = pricePerPerson * totalPersons;

        final totalTaxAmount = pkg.taxes.fold<double>(0.0, (sum, tax) => sum +
            ((pricePerPerson * (tax.taxPercentage / 100)) * totalPersons),);

        final totalWithTax = packageBasePrice + totalTaxAmount;
        totalBasePrice += packageBasePrice;
        totalPrice += totalWithTax;

        summary.add(
          _buildSummaryItem("${pkg.packageName} (Package for $totalPersons persons)", packageBasePrice,),
        );
      }
    }

    if (summary.isEmpty) {
      return [
        Text("No selections made.",
          style: TextStyle(fontSize: isTablet ? 8.sp : 12.sp, color: Colors.grey),
        ),
      ];
    }

    summary.add(SizedBox(height: 4.h));
    summary.add(const DashedDivider(color: Color(0xffE1E5E1), dashSpace: 8, dashWidth: 8),);
    summary.add(
      Padding(
        padding: EdgeInsets.symmetric(vertical: 4.h),
        child: _buildSummaryRow(
          "Subtotal",
          "₹${totalBasePrice.toStringAsFixed(2)}",
          isBold: false,
        ),
      ),
    );

    final double totalTax = totalPrice - totalBasePrice;
    if (totalTax > 0) {
      summary.addAll(
        _buildTaxSummary(
          totalTax,
              () => setState(() => _isTaxesExpanded = !_isTaxesExpanded),
          _isTaxesExpanded,
        ),
      );
    }

    summary.add(
      Padding(
        padding: EdgeInsets.only(top: 4.h, bottom: 4.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Total",
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: isTablet ? 8.sp : 13.sp),
            ),
            Text(
              "₹${totalPrice.toStringAsFixed(2)}",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF00A651),
              ),
            ),
          ],
        ),
      ),
    );
    return summary;
  }

  List<Widget> _buildTaxSummary(
      double totalTax,
      VoidCallback onTap,
      bool isExpanded,
      ) {
    final isTablet = ScreenUtil().screenWidth > 600;
    final List<Widget> taxWidgets = [];
    final Map<String, List<Map<String, dynamic>>> taxBreakdownByType = {"Add-On": [], "Service": [], "Package": [],};

    void aggregateTaxes(List<Map<String, dynamic>> taxDetails, String type) {
      for (var tax in taxDetails) {
        taxBreakdownByType[type]!.add(tax);
      }
    }

    dynamicAddOnSelection.forEach((title, selected) {
      if (selected) {
        final addon = availableAddOns.firstWhereOrNull((a) => a["title"] == title);
        if (addon != null) {
          final double finalAddOnPrice = (addon["totalPrice"] ?? addon["price"] ?? 0.0).toDouble();
          final double basePriceForTax = (addon["price"] != null)
              ? (addon["price"] as num).toDouble()
              : (() {
            final List taxesList = (addon["tax"] ?? []) as List;
            final double totalPct = taxesList.fold<double>(0.0, (s, t) => s + ((t.taxPercentage as num).toDouble()));
            return totalPct > 0 ? finalAddOnPrice / (1 + totalPct / 100) : finalAddOnPrice;
          })();
          final List<Map<String, dynamic>> taxDetails = (addon["tax"] as List<AvailableByBranchAddOnTax>?)
              ?.map<Map<String, dynamic>>((tax) {
            final taxAmount = double.parse((basePriceForTax * (tax.taxPercentage / 100)).toStringAsFixed(2));
            return {
              "taxName": tax.taxName,
              "taxPercentage": tax.taxPercentage,
              "taxAmount": taxAmount,
              "itemTitle": addon["title"],
              "itemType": "Add-On",
            };
          }).toList() ?? [];

          aggregateTaxes(taxDetails, "Add-On");
        }
      }
    });

    dynamicServiceSelection.forEach((title, selected) {
      if (selected) {
        final serviceProvider = context.read<GetAllServiceProvider>();
        final service = serviceProvider.serviceList.firstWhereOrNull((s) => s.serviceName == title);
        if (service != null) {
          final int count = serviceCountMap[title] ?? 1;
          final double unitPrice = service.serviceCost;
          final List<Map<String, dynamic>> calculatedTaxDetails = service.tax.map((t) {
            final totalBasePrice = unitPrice * count;
            final taxAmount = double.parse((totalBasePrice * (t.taxPercentage / 100)).toStringAsFixed(2),);
            return {
              'taxName': t.taxName,
              'taxPercentage': t.taxPercentage,
              'taxAmount': taxAmount,
              'itemTitle': title,
              'itemType': 'Service',
            };
          }).toList();
          aggregateTaxes(calculatedTaxDetails, "Service");
        } else {
          final fallback = _prefilledServices.firstWhereOrNull((s) => (s["title"] ?? s["serviceName"]) == title);
          if (fallback != null) {
            final int count = (fallback["count"] ?? fallback["quantity"] ?? 1) as int;
            final double unitPrice = (fallback["price"] ?? fallback["basePrice"] ?? fallback["serviceCost"] ?? 0.0).toDouble();
            final taxDetailsRaw = (fallback["taxDetails"] ?? []) as List;
            final calculated = taxDetailsRaw.map((t) {
              final pct = ((t["taxPercentage"] ?? 0) as num).toDouble();
              final taxAmount = ((unitPrice * count) * pct) / 100;
              return {
                'taxName': t["taxName"] ?? t["name"],
                'taxPercentage': pct,
                'taxAmount': taxAmount,
                'itemTitle': title,
                'itemType': 'Service',
              };
            }).toList();
            aggregateTaxes(calculated, "Service");
          }
        }
      }
    });

    if (selectedPackageIndex != null) {
      final packageProvider = context.read<TouristPackageProvider>();
      if (selectedPackageIndex! < packageProvider.touristPackageList.length) {
        final pkg = packageProvider.touristPackageList[selectedPackageIndex!];
        final int totalPersons = widget.personCount > 0 ? widget.personCount : 1;
        final double pricePerPerson = pkg.packagePricePerPerson;
        final double packageBasePrice = pricePerPerson * totalPersons;
        final List<Map<String, dynamic>> taxDetails = pkg.taxes.map((t) {
          return {
            'taxName': t.taxName,
            'taxPercentage': t.taxPercentage,
            'taxAmount': (packageBasePrice * (t.taxPercentage / 100)),
            'itemTitle': pkg.packageName,
            'itemType': 'Package',
          };
        }).toList();

        aggregateTaxes(taxDetails, "Package");
      }
    } else if (_prefilledPackage != null) {
      final pkgData = _prefilledPackage!;
      final int totalPersons = widget.personCount > 0 ? widget.personCount : (pkgData["personCount"] ?? 1);
      final double unit = (pkgData["price"] ?? pkgData["basePrice"] ?? 0.0).toDouble();
      final List taxDetails = (pkgData["taxDetails"] ?? []) as List;
      final calculated = taxDetails.map((t) {
        final pct = ((t["taxPercentage"] ?? 0) as num).toDouble();
        final taxAmount = ((unit * totalPersons) * pct) / 100;
        return {
          'taxName': t["taxName"] ?? t["name"],
          'taxPercentage': pct,
          'taxAmount': taxAmount,
          'itemTitle': pkgData["title"] ?? pkgData["packageName"],
          'itemType': 'Package',
        };
      }).toList();
      aggregateTaxes(calculated, "Package");
    }


    taxWidgets.add(
      GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Text(
                      "Taxes",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        color: const Color(0xFF000000),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      size: isTablet ? 14.sp : 18.sp,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ),
              Text(
                "₹${totalTax.toStringAsFixed(2)}",
                style: TextStyle(
                  fontSize:isTablet ? 8.sp :  12.5.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF000000),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (isExpanded) {
      taxWidgets.add(
        Padding(
          padding: EdgeInsets.only(left: 16.w, top: 2.h, bottom: 4.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: taxBreakdownByType.entries.expand((entry) {
              final type = entry.key;
              final taxes = entry.value;
              if (taxes.isEmpty) return <Widget>[];

              final Map<String, List<Map<String, dynamic>>> groupedByItem = {};
              for (var tax in taxes) {
                final itemTitle = tax['itemTitle'] ?? 'Unknown';
                groupedByItem.putIfAbsent(itemTitle, () => []).add(tax);
              }
              final isTablet = ScreenUtil().screenWidth > 600;

              return groupedByItem.entries.expand((itemEntry) {
                final itemTitle = itemEntry.key;
                final itemTaxes = itemEntry.value;
                return [
                  if (itemTitle != 'Unknown')
                    Padding(
                      padding: EdgeInsets.only(top: 4.h, bottom: 2.h),
                      child: Text(
                        itemTitle,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize:isTablet ? 8.sp :  11.5.sp,
                          color: Color(0xFF555555),
                        ),
                      ),
                    ),
                  ...itemTaxes.map((tax) {
                    final pct = tax['taxPercentage'];
                    final label = pct != null ? "${tax['taxName']} (${pct.toString()}%)" : "${tax['taxName']}";
                    return Padding(
                      padding: EdgeInsets.only(left: 8.w),
                      child: _buildSummaryTaxRow(
                        label,
                        "₹${(tax['taxAmount'] as double).toStringAsFixed(2)}",
                        isBold: false,
                      ),
                    );
                  }).toList(),

                ];
              }).toList();
            }).toList(),
          ),
        ),
      );
    }
    return taxWidgets;
  }

  Widget _buildSummaryItem(String title, double price) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  color: const Color(0xFF000000),
                ),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "₹${price.toStringAsFixed(2)}",
                textAlign: TextAlign.right,
                style: TextStyle(fontSize: isTablet ? 8.sp : 13.sp, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String title, String value, {bool isBold = true}) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  color: const Color(0xFF000000),
                ),
              ),
            ),
          ),
          Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 13.sp,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: isBold ? const Color(0xFF00A651) : const Color(0xFF000000),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryTaxRow(String title, String value, {bool isBold = true}) {
    final isTablet = ScreenUtil().screenWidth > 600;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 11.sp,
                  color: const Color(0xFF555555),
                ),
              ),
            ),
          ),
          Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: isTablet ? 8.sp : 11.sp, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
