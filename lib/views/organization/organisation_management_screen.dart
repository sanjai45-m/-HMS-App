import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/models/organization/getall_organizations_model.dart';
import 'package:hms_backoffice/models/organization_model/organization_filter_model.dart';
import 'package:hms_backoffice/models/organization_model/organization_response_model.dart';
import 'package:hms_backoffice/providers/organization_model/organization_list_provider.dart';
import 'package:hms_backoffice/views/organization/add_organisation_screen.dart';
import 'package:hms_backoffice/widgets/navigation_helper/navigation_helper.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shimmer/shimmer.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/core/utils/error_utils.dart';
import 'package:hms_backoffice/views/organization/organisation_detail_screen.dart';
import 'package:provider/provider.dart';

import '../../core/utils/helpers.dart';
import '../../core/utils/permission_helper.dart';
import '../menu/menu_screen.dart';

class OrganisationManagementScreen extends StatefulWidget {
  const OrganisationManagementScreen({super.key});

  @override
  State<OrganisationManagementScreen> createState() =>
      _OrganisationManagementScreenState();
}

class _OrganisationManagementScreenState
    extends State<OrganisationManagementScreen> {
  String? _selectedStatus;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;

  String? _selectedOrderBy = 'createdDate';
  String? _selectedOrder = 'desc';
  bool _canCreate = false;

  @override
  void initState() {
    super.initState();
    _setupSearchListener();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchOrganizations();
      _loadPermissions();
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("organization");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }


  void _setupSearchListener() {
    _searchController.addListener(() {
      if (_searchController.text.trim().isNotEmpty) {
        _debounceSearch();
      } else {
        _debounceTimer?.cancel();
        _applyAllFilters();
      }
    });
  }

  void _debounceSearch() {
    _debounceTimer?.cancel();
    _debounceTimer =
        Timer(const Duration(milliseconds: 450), _applyAllFilters);
  }

  void _toggleSearch() {
    setState(() => _isSearching = !_isSearching);
    if (_isSearching) {
      _searchFocusNode.requestFocus();
    } else {
      _searchController.clear();
      _searchFocusNode.unfocus();
      _applyAllFilters();
    }
  }

  Future<void> _fetchOrganizations() async {
    final provider = Provider.of<OrganizationListProvider>(context, listen: false,);
    await provider.fetchOrganizations(filter: _createFilterFromUI(), refresh: true,);
  }

  void _applyAllFilters() {
    final provider = Provider.of<OrganizationListProvider>(context, listen: false,);
    provider.updateFilterAndRefresh(_createFilterFromUI());
  }

  OrganizationFilter _createFilterFromUI() {
    return OrganizationFilter(
      status: _getStatusFilter(),
      searchTerm: _searchController.text.trim().isNotEmpty ? _searchController.text.trim() : null,
      orderBy: _selectedOrderBy,
      order: _selectedOrder,
      getAll: false,
    );
  }

  bool? _getStatusFilter() {
    if (_selectedStatus == 'Active') return true;
    if (_selectedStatus == 'Inactive') return false;
    return null;
  }

  Future<void> _loadMoreData() async {
    final provider = Provider.of<OrganizationListProvider>(context, listen: false,);
    await provider.loadMoreOrganizations(filter: _createFilterFromUI());
  }

  Future<void> _refreshData() async {
    final provider = Provider.of<OrganizationListProvider>(context, listen: false,);
    await provider.refreshOrganizations(filter: _createFilterFromUI());
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizing) {
        final bool isTablet = sizing.deviceScreenType == DeviceScreenType.tablet;

        final TextStyle ddHint = TextStyle(
          fontSize: isTablet ? 7.sp : 13.sp,
          color: const Color(0xFF121319),
          height: isTablet ? 18 / 11 : 20 / 13,
          fontWeight: FontWeight.w400,
        );

        final TextStyle ddItem = TextStyle(
          fontSize: isTablet ? 7.sp : 13.sp,
          color: const Color(0xFF121319),
          fontWeight: FontWeight.w400,
          height: isTablet ? 18 / 11 : 20 / 13,
        );

        return PopScope(
            canPop: false,
            onPopInvoked: (didPop) async {
              if (!didPop) {
                await NavigationHelper.navigateToMasterControl(context);
              }
            },
            child: Scaffold(
              backgroundColor: const Color(0xFFF4F5F4),
              resizeToAvoidBottomInset: false,
              appBar: PreferredSize(
                preferredSize: Size.fromHeight(isTablet ? 120.h : 80.h),
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF75985E), Color(0xFF567A3F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  padding: isTablet
                      ? EdgeInsets.only(
                          top: 45.h,
                          left: 12.w,
                          right: 12.w,
                          bottom: 5.h,
                        )
                      : EdgeInsets.only(
                          top: MediaQuery.of(context).padding.top + 10.h,
                          left: 16.w,
                          right: 16.w,
                          bottom: 10.h,
                        ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => NavigationHelper.navigateToMasterControl(context),
                        child: Image.asset(
                          'assets/images/white_back_button.png',
                          width: isTablet ? 20.w : 26.w,
                          height: isTablet ? 20.h : 26.h,
                          fit: BoxFit.contain,
                        ),
                      ),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                          child: _isSearching
                              ? Container(
                                  key: const ValueKey('search'),
                                  height: isTablet ? 26.h : 28.h,
                                  margin: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(
                                      8.r,
                                    ),
                                  ),
                                  child: TextField(
                                    controller: _searchController,
                                    focusNode: _searchFocusNode,
                                    autofocus: true,
                                    cursorColor: Colors.white,
                                    textAlign: TextAlign.start,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: isTablet ? 8.sp : 14.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: "Search Organization",
                                      hintStyle: TextStyle(
                                        color: Colors.white70,
                                        fontSize: isTablet ? 7.sp : 11.sp,
                                      ),
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 8.h,
                                      ),
                                      suffixIcon: _searchController
                                              .text.isNotEmpty
                                          ? GestureDetector(
                                              onTap: () {
                                                _searchController.clear();
                                                _applyAllFilters();
                                              },
                                              child: Padding(
                                                padding: EdgeInsets.only(
                                                    bottom: 2.h),
                                                child: Icon(
                                                  Icons.close,
                                                  color: Colors.white,
                                                  size: isTablet ? 10 : 18,
                                                ),
                                              ),
                                            )
                                          : null,
                                    ),
                                  ),
                                )
                              : Text(
                                  "Organization Management",
                                  key: const ValueKey('title'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                  ),
                                ),
                        ),
                      ),
                      GestureDetector(
                        onTap: _toggleSearch,
                        child: Image.asset(
                          'assets/images/header_search.png',
                          width: isTablet ? 20.w : 26.w,
                          height: isTablet ? 20.h : 26.h,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              body: Consumer<OrganizationListProvider>(
                builder: (context, provider, child) {
                  return GestureDetector(
                    onTap: () {
                      if (_isSearching) {
                        _toggleSearch();
                        FocusScope.of(context).unfocus();
                      }
                    },
                    behavior: HitTestBehavior.translucent,
                    child: Stack(
                      children: [
                        RefreshIndicator(
                          onRefresh: _refreshData,
                          child: Column(
                            children: [
                              _buildFilterArea(ddHint, ddItem, isTablet),
                              Expanded(
                                child: provider.isLoading &&
                                    provider.organizations.isEmpty
                                    ? _buildShimmer(isTablet)
                                    : provider.organizations.isEmpty
                                    ? _emptyState(isTablet)
                                    : _buildOrganisationList(
                                    isTablet, provider),
                              ),
                            ],
                          ),
                        ),
                        if (_canCreate)
                        _buildAddButton(isTablet),
                      ],
                    ),
                  );
                },
              ),
            ));
      },
    );
  }



  Widget _buildFilterArea(TextStyle ddHint, TextStyle ddItem, bool isTablet) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(15.w, 12.h, 15.w, 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "Create, manage, and control all Organizations efficiently on your mobile.",
                  style: TextStyle(
                    fontSize: isTablet ? 7.sp : 13.sp,
                    color: const Color(0xFF303030),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              GestureDetector(
                onTap: _showSortBottomSheet,
                child: Container(
                  height: isTablet ? 22.h : 30.h,
                  width: isTablet ? 22.w : 30.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5.r),
                    border: Border.all(color: const Color(0xFFEDEDED)),
                  ),
                  padding: EdgeInsets.all(isTablet ? 4.w : 6.w),
                  child: Image.asset('assets/images/sort.png'),
                ),
              ),
            ],
          ),

          SizedBox(height: 10.h),

          Row(
            children: [
              SizedBox(
                height: isTablet ? 28.h : 30.h,
                width: isTablet ? 90.w : 110.w,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton2<String>(
                    isExpanded: true,
                    value: _selectedStatus,
                    hint: Text("By Status", style: ddHint),

                    selectedItemBuilder: (context) {
                      return ["By Status", "Active", "Inactive"]
                          .map(
                            (item) => Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            item,
                            overflow: TextOverflow.ellipsis,
                            style: ddItem,
                          ),
                        ),
                      )
                          .toList();
                    },

                    items: [
                      DropdownMenuItem(
                        value: "By Status",
                        child: Text("By Status", style: ddItem),
                      ),
                      DropdownMenuItem(
                        value: "Active",
                        child: Text("Active", style: ddItem),
                      ),
                      DropdownMenuItem(
                        value: "Inactive",
                        child: Text("Inactive", style: ddItem),
                      ),
                    ],

                    onChanged: (v) {
                      setState(() => _selectedStatus = v);
                      _applyAllFilters();
                    },

                    buttonStyleData: ButtonStyleData(
                      height: isTablet ? 22.h : 30.h,
                      width: isTablet ? 75.w : 110.w,
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9F9F9),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: const Color(0xFFE3E3E3),
                          width: 1,
                        ),
                      ),
                    ),

                    iconStyleData: IconStyleData(
                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: isTablet ? 14.sp : 18.sp,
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
    );
  }


  Widget _buildOrganisationList(
      bool isTablet,
      OrganizationListProvider provider,
      ) {

    Map<String, List<OrganizationResponse>> groupedOrganization = {};
    for (var org in provider.organizations) {
      final datekey = org.formattedCreatedDate;
      if (!groupedOrganization.containsKey(datekey)) {
        groupedOrganization[datekey] = [];
      }
      groupedOrganization[datekey]!.add(org);
    }

    List<MapEntry<String, List<OrganizationResponse>>> datekeys =
    groupedOrganization.entries.toList();

    int totalitems = datekeys.length;
    if (provider.hasNextPage) {
      totalitems++;
    }
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(15.w, 10.h, 15.w, 90.h),
      itemCount: totalitems,
      itemBuilder: (context, index) {
        if (provider.hasNextPage && index == datekeys.length) {
          return provider.isLoadingMore
              ? Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            child: const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Color(0xFF75985E),
                ),
              ),
            ),
          )
              : Center(
            child: ElevatedButton(
              onPressed: _loadMoreData,
              child: const Text('Load More'),
            ),
          );
        }
        final entry = datekeys[index];
        final organization = entry.value;
        final dateKey = entry.key;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: 6.h, top: 10.h),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/calender.png',
                    width: isTablet ? 12.w : 16.w,
                    height: isTablet ? 12.h : 16.h,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    dateKey,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 13.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF444444),
                    ),
                  ),
                ],
              ),
            ),
            ...organization.map((organization) {
              return _buildOrganizationCard(isTablet, organization);
            }).toList(),
          ],
        );
      },
    );
  }

  Widget _buildOrganizationCard(
      bool isTablet,
      OrganizationResponse organization,
      ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OrganisationDetailScreen(
              name: organization.organizationName,
              type: organization.organizationType,
              image: organization.hotelLogo ?? '',
              email: organization.email ?? 'N/A',
              mobile: organization.contactNo?.toString() ?? 'N/A',
              databaseName:
              "Database Name",
              startDate: organization.startDate.toString(),
              endDate: organization.endDate.toString(),
              status: organization.status,
              createdOn: organization.createdDate.toString(),
              updatedOn: organization.updatedDate.toString(),
              organizationId: organization.organizationId,
              roomCount: organization.roomCount,
              branchCount: organization.branchCount,
              userCount: organization.userCount,
              socialMediaLink: organization.socialMediaLink ?? '',
              website: organization.websiteurl ?? '',
              canEditAndDelete: _canCreate,
            ),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: isTablet
            ? EdgeInsets.fromLTRB(8.w, 5.h, 8.w, 5.h)
            : EdgeInsets.fromLTRB(11.w, 7.h, 11.w, 7.h),
        margin: EdgeInsets.only(bottom: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: const [
            BoxShadow(
              color: Color(0x11000000),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.only(top: isTablet ? 0 : 7.h),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(isTablet ? 12.r : 8.r),
                child: organization.hotelLogo != null
                    ? Image.network(
                        '${BaseUrl.imageUrl}${organization.hotelLogo!}'.trim(),
                        width: isTablet ? 40.w : 50.w,
                        height: isTablet ? 40.w : 50.h,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            "assets/images/organize_sample_hotelcard.png",
                            width: isTablet ? 40.w : 50.w,
                            height: isTablet ? 40.w : 50.h,
                            fit: BoxFit.cover,
                          );
                        },
                      )
                    : Image.asset(
                        "assets/images/organize_sample_hotelcard.png",
                        width: isTablet ? 40.w : 50.w,
                        height: isTablet ? 40.w : 50.h,
                        fit: BoxFit.cover,
                      ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 6.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                      Text(
                        organization.organizationName,
                        style: TextStyle(
                          fontSize: isTablet ? 7.sp : 13.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                          height: 1.2,
                        ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          "assets/images/organize_icon.png",
                          width: isTablet ? 11.w : 14.w,
                          height: isTablet ? 11.h : 14.h,
                          color: const Color(0xFFE85829),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          organization.organizationType,
                          style: TextStyle(
                            fontSize: isTablet ? 6.sp : 11.sp,
                            color: const Color(0xFF6B7280),
                            height: 1.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: isTablet
                  ? EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h)
                  : EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: organization.status
                    ? const Color(0xFFE8FBEA)
                    : const Color(0xFFFFEAEA),
                borderRadius: BorderRadius.circular(6.r),
                border: Border.all(
                  color: organization.status
                      ? const Color(0xFFB2E3B6)
                      : const Color(0xFFFFC0C0),
                ),
              ),
              child: Text(
                organization.status == true ? 'Active' : 'InActive',
                style: TextStyle(
                  fontSize: isTablet ? 6.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                  color: organization.status
                      ? const Color(0xFF1FA155)
                      : const Color(0xFFD32F2F),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(bool isTablet) {
    return Padding(
      padding: EdgeInsets.only(top: 60.h, bottom: 200.h),
      child: Align(
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/organize_empty_organization.png',
              width: isTablet ? 150.w : 200.w,
              height: isTablet ? 150.h : 200.h,
              fit: BoxFit.contain,
            ),
            SizedBox(height: 5.h),
            SizedBox(
              width: 320.w,
              child: Column(
                children: [
                  Text(
                    "No Organizations Found",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 11.sp,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                      height: 1.5,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    'You haven\'t added any Organizations yet. Tap below to create your first one!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 9.sp,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.3,
                      height: 1.4,
                      color: const Color(0xff606A77),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmer(bool isTablet) {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(15.w, 10.h, 15.w, 90.h),
      physics: const BouncingScrollPhysics(),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.only(bottom: isTablet ? 12.h : 10.h),
          child: Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              width: isTablet ? 480.w : 382.w,
              height: isTablet ? 100.h : 90.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAddButton(bool isTablet) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(bottom: 20.h),
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(5.r),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddOrganisationScreen(),
                    ),
                  );
                },
                child: Ink(
                  width: isTablet ? 130.w : 170.w,
                  height: isTablet ? 24.h : 40.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF75985E),
                    borderRadius: BorderRadius.circular(5.r),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF75985E).withOpacity(0.35),
                        blurRadius: 30,
                        offset: const Offset(0, 4),
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: isTablet ? 6.r : 8.r,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.add,
                          size: isTablet ? 9.sp : 12.sp,
                          color: const Color(0xFF75985E),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        "Add Organization",
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          height: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        bool isTablet = ScreenUtil().screenWidth > 600;

        String? selectedOrderBy = _selectedOrderBy;
        String? selectedOrder = _selectedOrder;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: -55.h,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22.5.r),
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: isTablet ? 32.w : 45.w,
                        height: isTablet ? 32.h : 45.h,
                        decoration: const BoxDecoration(
                          color: Color(0xFF484640),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Icon(
                            Icons.close,
                            color: Colors.white,
                            size: isTablet ? 10.sp : 16.sp,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(13.r),
                          ),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 12.w : 18.w,
                          vertical: isTablet ? 8.h : 15.h,
                        ),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Image.asset(
                                        'assets/images/sort.png',
                                        width: isTablet ? 12.w : 18.w,
                                        height: isTablet ? 12.h : 18.h,
                                      ),
                                      SizedBox(width: 6.w),
                                      Text(
                                        "Sort By",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 14.sp,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(6.r),
                                    onTap: () => Navigator.pop(context),
                                    child: Padding(
                                      padding: EdgeInsets.all(6.w),
                                      child: Icon(
                                        Icons.close,
                                        size: isTablet ? 14.w : 20.w,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: isTablet ? 12.h : 10.h),
                              _sortRow(
                                isTablet: isTablet,
                                title: "Organization Name",
                                field: "organizationName",
                                ascText: "A to Z",
                                descText: "Z to A",
                                selectedOrderBy: selectedOrderBy,
                                selectedOrder: selectedOrder,
                                onChange: (by, ord) {
                                  setModalState(() {
                                    selectedOrderBy = by;
                                    selectedOrder = ord;
                                  });
                                },
                              ),
                              SizedBox(height: isTablet ? 8.h : 12.h),
                              _sortRow(
                                isTablet: isTablet,
                                title: "Created Date",
                                field: "createdDate",
                                ascText: "Old to New",
                                descText: "New to Old",
                                selectedOrderBy: selectedOrderBy,
                                selectedOrder: selectedOrder,
                                onChange: (by, ord) {
                                  setModalState(() {
                                    selectedOrderBy = by;
                                    selectedOrder = ord;
                                  });
                                },
                              ),
                              SizedBox(height: isTablet ? 10.h : 20.h),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.fromLTRB(
                          isTablet ? 12.w : 18.w,
                          isTablet ? 6.h : 10.h,
                          isTablet ? 12.w : 18.w,
                          isTablet ? 8.h : 12.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.zero,
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x22000000),
                              offset: Offset(0, -3),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Selected Sorting",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    color: const Color(0xFF90929E),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                SizedBox(height: isTablet ? 1.h : 3.h),
                                Row(
                                  children: [
                                    Text(
                                      selectedOrderBy == 'organizationName'
                                          ? "Organization Name"
                                          : selectedOrderBy == 'createdDate'
                                              ? "Created Date"
                                              : "None",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    if (selectedOrderBy != null)
                                      Text(
                                        selectedOrder == 'asc'
                                            ? (selectedOrderBy == 'organizationName'
                                                ? "A–Z"
                                                : "Old–New")
                                            : (selectedOrderBy == 'organizationName'
                                                ? "Z–A"
                                                : "New–Old"),
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          color: Colors.black.withOpacity(0.6),
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedOrderBy = selectedOrderBy;
                                  _selectedOrder = selectedOrder;
                                });
                                _applyAllFilters();
                                Navigator.pop(context);
                              },
                              child: Container(
                                height: isTablet ? 24.h : 34.h,
                                padding: EdgeInsets.symmetric(
                                  horizontal: isTablet ? 16.w : 20.w,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF75985E),
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  "Apply",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isTablet ? 8.sp : 13.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _sortRow({
    required bool isTablet,
    required String title,
    required String field,
    required String ascText,
    required String descText,
    required String? selectedOrderBy,
    required String? selectedOrder,
    required void Function(String by, String ord) onChange,
  }) {
    final isSelected = selectedOrderBy == field;
    final nextOrder = isSelected
        ? (selectedOrder == 'asc' ? 'desc' : 'asc')
        : 'asc';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8.r),
        onTap: () => onChange(field, nextOrder),
        child: Ink(
          width: 370.w,
          height: isTablet ? 26.h : 35.h,
          padding: EdgeInsets.only(left: 10.w, right: 8.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: isSelected ? const Color(0xFF75985E) : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 12.sp,
                  color: const Color(0xFF121319),
                  fontWeight: FontWeight.w400,
                ),
              ),
              Row(
                children: [
                  Text(
                    isSelected
                        ? (selectedOrder == 'desc' ? descText : ascText)
                        : "",
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF90929E),
                      height: 1.1,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  if (isSelected)
                    Icon(
                      selectedOrder == 'desc'
                          ? Icons.arrow_downward_rounded
                          : Icons.arrow_upward_rounded,
                      size: 14.sp,
                      color: const Color(0xFF90929E),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}