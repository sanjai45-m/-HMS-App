import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/models/addvendor/get_vendor.dart';
import 'package:hms_backoffice/providers/addvendor/get_vendor_list_provider.dart';
import 'package:hms_backoffice/providers/food_beverage/get_food_item_provider.dart';
import 'package:hms_backoffice/views/dashboard/dashboard_screen.dart';
import 'package:hms_backoffice/views/vendor/lib/model/vendor.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/addvendordetails/addvendordetailsscreen.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/vendordetails/vendordetails.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/vendordetails/widget/headerdetails.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/widget/calendar_widget.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/widget/list.dart'
    show listfirstline;
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/widget/list_secondline.dart';
import 'package:hms_backoffice/views/vendor/lib/theme/apptheme.dart'
    show Apptheme;
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:provider/provider.dart';

import '../../../../../core/utils/helpers.dart';
import '../../../../../core/utils/permission_helper.dart';
import '../../service/vendor.dart';
import 'widget/bottomsheet.dart';

class VendorScreen extends StatefulWidget {
  const VendorScreen({Key? key}) : super(key: key);

  @override
  State<VendorScreen> createState() => _VendorScreenState();
}

class _VendorScreenState extends State<VendorScreen> {
  String? lastshowndate;
  String selectedStatus = "By Status";
  List<Vendor> filteredList = [];
  List<Vendor> _vendorlistwithdetails = [];
  bool isSearching = false;
  bool _isLoading = true;
  String? _errorMessage;
  TextEditingController searchcontroller = TextEditingController();
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadvendors();
    });
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("vendor");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  Future<void> _loadvendors() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final vendorRequest = GetVendorListModel(
        vendorFilter: VendorFilter(
          search: searchcontroller.text.trim(),
          getAll: true,
          status: selectedStatus == 'By Status'
              ? null
              : (selectedStatus == 'Active' ? true : false),
        ),
        paginationRequest: PaginationRequestVendor(page: 1, limit: 50),
      );

      final getVendorProvider = Provider.of<GetVendorListProvider>(
        context,
        listen: false,
      );

      final success = await getVendorProvider.GetVendor(vendorRequest);

      if (success && getVendorProvider.vendors != null) {
        final apiVendors = getVendorProvider.vendors!;

        // Debug print to check response
        print('Vendors loaded: ${apiVendors.length}');

        setState(() {
          _vendorlistwithdetails = apiVendors.map((vendor) {
            return Vendor(
              vendorId: vendor.vendorId ?? 0,
              firstName: vendor.firstName ?? '',
              lastName: vendor.lastName ?? '',
              companyName: vendor.companyName ?? '',
              primaryPhone: vendor.primaryPhone ?? 0,
              primaryEmail: vendor.primaryEmail ?? '',
              webSite: vendor.webSite ?? '',
              openingBalance: vendor.openingBalance ?? 0,
              panNumber: vendor.panNumber ?? '',
              paymentTerms: vendor.paymentTerms ?? '',
              isMsmeRegistered: vendor.isMsmeRegistered ?? false,
              contactPerson: vendor.contactPerson ?? '',
              contactPersonPhone: vendor.contactPersonPhone ?? 0,
              addressDetails: vendor.addressDetails ?? '',
              status: vendor.status ?? false,
              createdDate: vendor.createdDate ?? '',
              updatedDate: vendor.updatedDate ?? '',
              gstIn: vendor.gstIn??'',
            );
          }).toList();

          _vendorlistwithdetails.sort((a, b) {
            try {
              DateTime dateA = DateTime.parse(
                (a.updatedDate != null && a.updatedDate.isNotEmpty)
                    ? a.updatedDate
                    : a.createdDate,
              );
              DateTime dateB = DateTime.parse(
                (b.updatedDate != null && b.updatedDate.isNotEmpty)
                    ? b.updatedDate
                    : b.createdDate,
              );
              return dateB.compareTo(dateA);
            } catch (e) {
              return 0;
            }
          });

          // Apply current status filter after loading
          if (selectedStatus == "By Status") {
            filteredList = List.from(_vendorlistwithdetails);
          } else {
            bool statusFilter = selectedStatus == "Active";
            filteredList = _vendorlistwithdetails
                .where((v) => v.status == statusFilter)
                .toList();
          }

          _isLoading = false;
        });

        print('Filtered vendors count: ${filteredList.length}');
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage =
              getVendorProvider.errorMessage ?? "Failed to load vendors";
        });

        print('Failed to load vendors: ${getVendorProvider.errorMessage}');
        ToastService.showError(
          context,
          getVendorProvider.errorMessage ?? "Failed to load vendors",
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });

      print('Error in _loadvendors: $e');
      ToastService.showError(context, "Error loading vendors: $e");
    }
  }

  void filterSearch(String query) {
    if (query.isEmpty) {
      setState(() {
        filteredList = List.from(_vendorlistwithdetails);

        // Re-apply status filter after clearing search
        if (selectedStatus != "By Status") {
          bool statusFilter = selectedStatus == "Active";
          filteredList = filteredList
              .where((v) => v.status == statusFilter)
              .toList();
        }
      });
      return;
    }

    setState(() {
      List<Vendor> baseList = List.from(_vendorlistwithdetails);

      // Apply status filter first if needed
      if (selectedStatus != "By Status") {
        bool statusFilter = selectedStatus == "Active";
        baseList = baseList.where((v) => v.status == statusFilter).toList();
      }

      // Then apply search filter
      filteredList = baseList.where((vendor) {
        return vendor.companyName.toLowerCase().contains(query.toLowerCase()) ||
            vendor.firstName.toLowerCase().contains(query.toLowerCase()) ||
            vendor.primaryPhoneString.toLowerCase().contains(
              query.toLowerCase(),
            ) ||
            vendor.openingBalanceString.toLowerCase().contains(
              query.toLowerCase(),
            );
      }).toList();
    });
  }

  void applySorting(Map result) {
    String category = result['category'];
    String filter = result['filter'];

    setState(() {
      if (category == "vendor") {
        if (filter == "AtoZ") {
          filteredList.sort((a, b) => a.companyName.compareTo(b.companyName));
        } else if (filter == "ZtoA") {
          filteredList.sort((a, b) => b.companyName.compareTo(a.companyName));
        }
      }
      if (category == "person") {
        if (filter == "AtoZ") {
          filteredList.sort((a, b) => a.firstName.compareTo(b.firstName));
        } else if (filter == "ZtoA") {
          filteredList.sort((a, b) => b.firstName.compareTo(a.firstName));
        }
      }

      if (category == "price") {
        filteredList.sort((a, b) {
          int priceA =
              int.tryParse(
                a.openingBalanceString.replaceAll(RegExp(r'[^\d]'), ''),
              ) ??
                  0;
          int priceB =
              int.tryParse(
                b.openingBalanceString.replaceAll(RegExp(r'[^\d]'), ''),
              ) ??
                  0;

          if (filter == "lowToHigh") {
            return priceA.compareTo(priceB);
          } else if (filter == "highToLow") {
            return priceB.compareTo(priceA);
          }
          return 0;
        });
      }
      if (category == "createdDt") {
        filteredList.sort((a, b) {
          try {
            DateTime dateA = DateTime.parse(a.createdDate);
            DateTime dateB = DateTime.parse(b.createdDate);

            if (filter == "lowToHigh") {
              return dateA.compareTo(dateB);
            } else if (filter == "highToLow") {
              return dateB.compareTo(dateA);
            }
          } catch (e) {
            print('Error parsing date: $e');
          }
          return 0;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return
      PopScope(
        canPop: false,
        onPopInvoked: (didPop) async {
          if (!didPop) {
            await NavigationHelper.navigateToMasterControl(context);
          }
        },
        child: Scaffold(
        backgroundColor: Color(0xFFF4F5F4),
        resizeToAvoidBottomInset: false,
        body: Column(
          children: [
            headerdetails(
              context,
              title: 'Vendor',
              ontap: (){
               NavigationHelper.navigateToMasterControl(context);
              },
              subwidget: GestureDetector(
                onTap: () {
                  setState(() {
                    isSearching = !isSearching;
                    if (!isSearching) {
                      searchcontroller.clear();
                      filterSearch('');
                    }
                  });
                },
                child: Image.asset(
                  'assets/images/search_image.png',
                  width: isTablet ? 20.w : 26.w,
                  height: isTablet ? 20.h : 26.h,
                ),
              ),
              isSearching: isSearching,
              searchcallback: filterSearch,
              searchcontroller: searchcontroller,
            ),
            Container(
              padding: isTablet ? EdgeInsets.all(10.w) : const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          "Manage all your hotel procurement partners in one place",
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: isTablet ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () async {
                          final result = await showModalBottomSheet(
                            context: context,
                            backgroundColor: Colors.transparent,
                            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(10),
                              ),
                            ),
                            builder: (context) => const MyBottomSheet(
                              selectedcategory: '',
                              selectedfilter: '',
                            ),
                          );
                          if (result != null) {
                            applySorting(result);
                          }
                        },
                        child: Container(
                          height: isTablet ? 25.h : 36.h,
                          width: isTablet ? 25.h : 36.w,
                          decoration: BoxDecoration(
                            color: const Color(0xffF9F9F9),
                            borderRadius: BorderRadius.circular(isTablet ? 6.r : 5.r),
                            border: Border.all(
                              color: const Color(0xFFF4F4F6),
                              width: 1.2,
                            ),
                          ),
                          child: Center(
                            child: Image.asset(
                              'assets/images/sort.png',
                              height: isTablet ? 10.h : 20.h,
                              width: isTablet ? 10.w : 20.w,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 5.w),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  Row(
                    children: [
                      SizedBox(
                        width: isTablet ? 80.w : 98.w,
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton2<String>(
                            isExpanded: true,
                            value: selectedStatus,
                            hint: Text(
                              "By Status",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 13.sp,
                                color: Colors.grey,
                              ),
                            ),
                            selectedItemBuilder: (context) {
                              return ["By Status", "Active", "Inactive"]
                                  .map(
                                    (item) => Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    item,
                                    style: TextStyle(
                                      fontSize: isTablet ? 8.sp : 13.sp,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w400,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                                  .toList();
                            },
                            items: [
                              DropdownMenuItem(
                                value: "By Status",
                                child: Text(
                                  "By Status",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                              DropdownMenuItem(
                                value: "Active",
                                child: Text(
                                  "Active",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                              DropdownMenuItem(
                                value: "Inactive",
                                child: Text(
                                  "Inactive",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                selectedStatus = value!;

                                if (selectedStatus == "By Status") {
                                  filteredList = List.from(_vendorlistwithdetails);
                                } else {
                                  bool statusFilter = selectedStatus == "Active";
                                  filteredList = _vendorlistwithdetails
                                      .where((v) => v.status == statusFilter)
                                      .toList();
                                }
                              });
                            },
                            buttonStyleData: ButtonStyleData(
                              height: isTablet ? 24.h : 30.h,
                              width: isTablet ? 80.w : 98.w,
                              padding: EdgeInsets.symmetric(horizontal: 10.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFFFF),
                                borderRadius: BorderRadius.circular(5.r),
                                border: Border.all(
                                  color: const Color(0xFFF4F4F6),
                                  width: 1,
                                ),
                              ),
                            ),
                            iconStyleData: IconStyleData(
                              icon: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: isTablet ? 12.sp : 18.sp,
                                color: const Color(0xFF707070),
                              ),
                            ),
                            dropdownStyleData: DropdownStyleData(
                              maxHeight: 180.h,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: const Color(0xFFE3E3E3),
                                  width: 1,
                                ),
                              ),
                            ),
                            menuItemStyleData: MenuItemStyleData(
                              height: 36.h,
                              padding: EdgeInsets.symmetric(horizontal: 10.w),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 12.h),

            // Loading State
            if (_isLoading)
              Expanded(child: Center(child: CircularProgressIndicator()))
            // Error State
            else if (_errorMessage != null)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 50, color: Colors.red),
                      SizedBox(height: 16),
                      Text(
                        'Error loading vendors',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadvendors,
                        child: Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            // Empty State
            else if (_vendorlistwithdetails.isEmpty || filteredList.isEmpty)
                Expanded(
                  child: SizedBox(
                    height: 351.h,
                    width: 346.w,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 288.h,
                          width: 288.w,
                          child: Image.asset(
                            "assets/images/vendorimage.png",
                            height: 180,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          "No Vendor Added yet",
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          "Start by adding a vendor",
                          style: TextStyle(color: Colors.black54, fontSize: 12),
                        ),
                        SizedBox(height: 16),
                        // ElevatedButton(
                        //   onPressed: _loadvendors,
                        //   child: Text('Refresh'),
                        // ),
                      ],
                    ),
                  ),
                )
              // Data Loaded State
              else
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadvendors,
                    child: Column(
                      children: [
                        Expanded(
                          child: ListView.builder(
                            padding: EdgeInsets.only(top: 4),
                            itemCount: filteredList.length,
                            itemBuilder: (context, index) {
                              final data = filteredList[index];
                              if (index == 0) lastshowndate = null;
                              final formatteddate = formatDateWithMonthName(
                                data.updatedDate !=null && data.updatedDate.isNotEmpty?data.updatedDate:data.createdDate,
                              );
                              bool showdate = formatteddate != lastshowndate;
                              if (showdate) {
                                lastshowndate = formatteddate;
                              }
                              return Column(
                                children: [
                                  if (showdate) Padding(
                                    padding: const EdgeInsets.only(left: 18.0),
                                    child: calendarwidget(formatteddate),
                                  ),
                                  SizedBox(height: showdate ? 14.h : 0),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              MyVendorDetails(data: data, canEditAndDelete: _canCreate,),
                                        ),
                                      );
                                    },
                                    child: Center(
                                      child: Container(
                                        height: isTablet ? 105.h : 150.h,
                                        width: isTablet ? 340.w : 322.w,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            10.r,
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                          MainAxisAlignment.start,
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            listfirstline(
                                              data.companyName,
                                              data.status,
                                            ),
                                            listSecondLine(
                                              data.contactPerson ,
                                              data.contactPersonPhone.toString() ,
                                              data.openingBalanceString,
                                            ),

                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 10.h),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
        //
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: _canCreate ? Padding(
          padding: EdgeInsets.only(bottom: 10.h),
          child: SizedBox(
            height: isTablet ? 30.h :40.h,
            width: isTablet ? 110.w :131.w,
            child: FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Addvendordetailsscreen( canEditAndDelete: _canCreate,),
                  ),
                ).then((_) {
                  _loadvendors();
                });
              },
              backgroundColor: Apptheme.appbarbackgroundcolor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6.r),
              ),
              label: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    radius:isTablet ? 8.r : 10.r,
                    child: Icon(
                      Icons.add,
                      size:isTablet ? 8.sp : 15.sp,
                      color: Apptheme.appbarbackgroundcolor,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    "Add Vendor",
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ) : null
            ),
      );
  }
}
