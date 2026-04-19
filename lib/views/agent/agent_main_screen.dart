import 'dart:async';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/helpers.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/utils/permission_helper.dart';
import '../../models/travel_agent/travel_agent_response_model.dart';
import '../../providers/travel_agent/travel_agent_provider.dart';
import '../../widgets/navigation_helper/navigation_helper.dart';
import '../dashboard/dashboard_screen.dart';
import '../vendor/lib/screen/vendor/widget/calendar_widget.dart';
import 'add_agent_screen.dart';
import 'agent_details.dart';

class AgentMainScreen extends StatefulWidget {
  const AgentMainScreen({super.key});

  @override
  State<AgentMainScreen> createState() => _AgentMainScreenState();
}

class _AgentMainScreenState extends State<AgentMainScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;
  bool _isSearching = false;
  bool _canCreate = false;
  String? _selectedStatusFilter = "By Status";
  String? _selectedTypeFilter = "By Type";

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<TravelAgentProvider>();
      provider.clearFilters();
      _loadInitialData();
    });

    _setupSearchListener();
    _setupScrollListener();
    _selectedTypeFilter = "By Type";
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("agent");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _loadMoreData();
      }
    });
  }

  Future<void> _refreshData() async {
    final provider = context.read<TravelAgentProvider>();

    provider.resetData();

    final statusType = _getStatusTypeFromFilter(_selectedStatusFilter);
    await provider.fetchTravelAgents(
      statusType: statusType,
      loadMore: false,
      searchTerm: _searchController.text.trim(),
    );
  }

  void _loadInitialData() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<TravelAgentProvider>();

      provider.clearFilters();
      provider.setAllStatusSorting(orderBy: '', order: '');

      await _refreshData();
    });
  }




  void _loadMoreData() {
    final provider = context.read<TravelAgentProvider>();
    if (provider.hasMoreForFilter(_selectedStatusFilter ?? "all")) {
      provider.loadMoreForFilter(_selectedStatusFilter ?? "all");
    }
  }

  void _setupSearchListener() {
    _searchController.addListener(() {
      if (_isSearching) {
        _debounceTimer?.cancel();
        _debounceTimer = Timer(const Duration(milliseconds: 500), () {
          final provider = context.read<TravelAgentProvider>();
          provider.setSearchTerm(_searchController.text.trim());
          provider.resetData();
          _fetchDataWithCurrentFilters();
        });
      }
    });
  }

  void _fetchDataWithCurrentFilters() {
    final provider = context.read<TravelAgentProvider>();
    final statusType = _getStatusTypeFromFilter(_selectedStatusFilter);
    provider.resetData();

    provider.fetchTravelAgents(
      statusType: statusType,
      searchTerm: _searchController.text.trim(),
    );
  }

  String _getStatusTypeFromFilter(String? filter) {
    switch (filter) {
      case "Active":
        return "active";
      case "Inactive":
        return "inactive";
      default:
        return "all";
    }
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (_isSearching) {
        _searchFocusNode.requestFocus();
      } else {
        _searchFocusNode.unfocus();
        _searchController.clear();
        final provider = context.read<TravelAgentProvider>();
        provider.setSearchTerm(null);
        provider.resetData();
        _fetchDataWithCurrentFilters();
      }
    });
  }

  void _applySorting(String orderBy, String order) {
    final provider = context.read<TravelAgentProvider>();
    final statusType = _getStatusTypeFromFilter(_selectedStatusFilter);

    switch (statusType) {
      case "active":
        provider.setActiveSorting(orderBy: orderBy, order: order);
        break;
      case "inactive":
        provider.setInactiveSorting(orderBy: orderBy, order: order);
        break;
      default:
        provider.setAllStatusSorting(orderBy: orderBy, order: order);
    }

    _fetchDataWithCurrentFilters();
  }

  void _showSortBottomSheet() {
    final isTablet = MediaQuery.of(context).size.width > 600;
    final provider = context.read<TravelAgentProvider>();
    final statusType = _getStatusTypeFromFilter(_selectedStatusFilter);

    String? selectedOrderBy;
    String? selectedOrder;

    switch (statusType) {
      case "active":
        selectedOrderBy = provider.activeOrderBy ?? 'agentName';
        selectedOrder = provider.activeOrder ?? 'asc';
        break;
      case "inactive":
        selectedOrderBy = provider.inactiveOrderBy ?? 'agentName';
        selectedOrder = provider.inactiveOrder ?? 'asc';
        break;
      default:
        selectedOrderBy = provider.allStatusOrderBy ?? 'agentName';
        selectedOrder = provider.allStatusOrder ?? 'asc';
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width,
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Stack(
              alignment: Alignment.topCenter,
              clipBehavior: Clip.none,
              children: [
                // CLOSE BUTTON
                Positioned(
                  top: isTablet ? -50.h : -55.h,
                  child: GestureDetector(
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
                          size: isTablet ? 11.sp : 16.sp,
                        ),
                      ),
                    ),
                  ),
                ),

                SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // WHITE TOP CONTAINER
                      Container(
                        width: isTablet ? MediaQuery.of(context).size.width : 402.w,
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 16.w : 18.w,
                          vertical: isTablet ? 10.h : 15.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(13.r),
                          ),
                        ),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // HEADER
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Image.asset(
                                        'assets/images/sort.png',
                                        width: isTablet ? 15.w : 18.w,
                                        height: isTablet ? 15.h : 18.h,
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
                                    child: Icon(
                                      Icons.close,
                                      size: isTablet ? 14.w : 20.w,
                                    ),
                                    onTap: () => Navigator.pop(context),
                                  ),
                                ],
                              ),

                              SizedBox(height: isTablet ? 18.h : 26.h),
                              _sortOption(
                                title: "Agent Name",
                                field: "agentName",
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

                              _sortOption(
                                title: "Contact Person",
                                field: "contactPersonName",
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

                              _sortOption(
                                title: "Commission",
                                field: "commissionValue",
                                ascText: "Low to High",
                                descText: "High to Low",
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

                              _sortOption(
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

                              SizedBox(height: isTablet ? 12.h : 20.h),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        width: isTablet ? MediaQuery.of(context).size.width : 402.w,
                        padding: EdgeInsets.fromLTRB(isTablet ? 16.w : 18.w, isTablet ? 8.h : 10.h, isTablet ? 16.w : 18.w, isTablet ? 10.h : 12.h),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x22000000),
                              blurRadius: 6,
                              offset: Offset(0, -3),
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
                                    fontSize: isTablet ? 7.sp : 12.sp,
                                    color: const Color(0xFF90929E),
                                  ),
                                ),
                                SizedBox(height: 3.h),
                                Row(
                                  children: [
                                    Text(
                                      selectedOrderBy == 'agentName'
                                          ? "Agent Name"
                                          : selectedOrderBy ==
                                                'contactPersonName'
                                          ? "Contact Person"
                                          : selectedOrderBy == 'commissionValue'
                                          ? "Commission"
                                          : selectedOrderBy == 'createdDate'
                                          ? "Created Date"
                                          : "None",
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 13.sp,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    if (selectedOrderBy != null)
                                      Text(
                                        selectedOrder == 'asc'
                                            ? (selectedOrderBy == 'agentName'
                                                  ? "A–Z"
                                                  : selectedOrderBy ==
                                                        'contactPersonName'
                                                  ? "A–Z"
                                                  : selectedOrderBy ==
                                                        'commissionValue'
                                                  ? "Low–High"
                                                  : "Old–New")
                                            : (selectedOrderBy == 'agentName'
                                                  ? "Z–A"
                                                  : selectedOrderBy ==
                                                        'contactPersonName'
                                                  ? "Z–A"
                                                  : selectedOrderBy ==
                                                        'commissionValue'
                                                  ? "High–Low"
                                                  : "New–Old"),
                                        style: TextStyle(
                                          fontSize: isTablet ? 7.sp : 12.sp,
                                          color: Colors.black54,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),

                            GestureDetector(
                              onTap: () {
                                _applySorting(
                                  selectedOrderBy ?? 'agentName',
                                  selectedOrder ?? 'asc',
                                );
                                Navigator.pop(context);
                              },
                              child: Container(
                                height: isTablet ? 26.h : 34.h,
                                padding: EdgeInsets.symmetric(horizontal: isTablet ? 16.w : 20.w),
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

  Widget _sortOption({
    required String title,
    required String field,
    required String ascText,
    required String descText,
    required String? selectedOrderBy,
    required String? selectedOrder,
    required void Function(String field, String order) onChange,
  }) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    final isSelected = selectedOrderBy == field;
    final nextOrder = isSelected
        ? (selectedOrder == 'asc' ? 'desc' : 'asc')
        : 'asc';

    return GestureDetector(
      onTap: () => onChange(field, nextOrder),
      child: Container(
        width: isTablet ? MediaQuery.of(context).size.width - 32.w : 370.w,
        height: isTablet ? 28.h : 35.h,
        padding: EdgeInsets.only(left: isTablet ? 8.w : 10.w, right: isTablet ? 6.w : 8.w),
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
                    color: const Color(0xFF90929E),
                  ),
                ),
                SizedBox(width: 4.w),
                if (isSelected)
                  Icon(
                    selectedOrder == 'desc'
                        ? Icons.arrow_downward_rounded
                        : Icons.arrow_upward_rounded,
                    size: isTablet ? 11.sp : 14.sp,
                    color: const Color(0xFF90929E),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultAppBar() {
    final isTablet = MediaQuery.of(context).size.width > 600;
    return Row(
      key: const ValueKey('defaultAppBar'),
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
          child: Text(
            "Agent",
            key: const ValueKey('title'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: isTablet ? 8.sp : 13.sp,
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
    );
  }

  Widget _buildSearchAppBar() {
    final isTablet = MediaQuery.of(context).size.width > 600;

    return Row(
      key: const ValueKey('searchAppBar'),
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
          child: Container(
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
                hintText: "Search agent...",
                hintStyle: TextStyle(
                  color: Colors.white70,
                  fontSize: isTablet ? 7.sp : 11.sp,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  vertical: 8.h,
                ),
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
    );
  }

  Widget _buildErrorWidget(String error) {
    final isTablet = MediaQuery.of(context).size.width > 600;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: isTablet ? 40.w : 50.w,
              color: Colors.red,
            ),
            SizedBox(height: 16.h),
            Text(
              error,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 16.sp,
                color: Colors.red,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: _fetchDataWithCurrentFilters,
              child: Text("Retry"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingWidget() {
    final isTablet = MediaQuery.of(context).size.width > 600;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16.h),
            Text(
              "Loading agents...",
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 16.sp,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget() {
    final isTablet = MediaQuery.of(context).size.width > 600;
    return SizedBox(
      height: 351.h,
      width: 346.w,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 288.h,
              width: 288.w,
              child: Image.asset("assets/images/vendorimage.png", height: 180),
            ),
            const SizedBox(height: 20),
            const Text(
              "You haven’t added any agents yet.",
              style: TextStyle(
                color: Colors.black87,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "Create one to begin managing bookings.",
              style: TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  bool _shouldShowDateHeader(List<TravelAgentItem> agents, int index) {
    if (index == 0) {
      return true;
    }

    final currentAgentDate = DateTime.parse(
      agents[index].createdDate,
    ).toString().substring(0, 10);
    final previousAgentDate = DateTime.parse(
      agents[index - 1].createdDate,
    ).toString().substring(0, 10);

    return currentAgentDate != previousAgentDate;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          await NavigationHelper.navigateToMasterControl(context);
        }
      },
      child: Scaffold(
        backgroundColor: Color(0xFFF4F5F4),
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
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) =>
                  FadeTransition(opacity: animation, child: child),
              child: _isSearching
                  ? _buildSearchAppBar()
                  : _buildDefaultAppBar(),
            ),
          ),
        ),

        body: Consumer<TravelAgentProvider>(
          builder: (context, provider, child) {
            final displayAgents = provider.getDisplayAgents(
              _selectedStatusFilter ?? "By Status",
            );
            final isLoading = provider.isLoadingForFilter(
              _selectedStatusFilter ?? "By Status",
            );
            final hasMore = provider.hasMoreForFilter(
              _selectedStatusFilter ?? "By Status",
            );
            final errorMessage = provider.errorMessage;

            List<Widget> groupedAgentWidgets = [];
            if (displayAgents.isNotEmpty) {
              for (int i = 0; i < displayAgents.length; i++) {
                final agent = displayAgents[i];
                final formattedDate = DateFormat(
                  'dd MMM yyyy',
                ).format(DateTime.parse(agent.createdDate));

                if (_shouldShowDateHeader(displayAgents, i)) {
                  groupedAgentWidgets.add(
                    Padding(
                      padding: EdgeInsets.only(right: 18.0, top: 10.h),
                      child: calendarwidget(formattedDate),
                    ),
                  );
                  groupedAgentWidgets.add(SizedBox(height: 5.h));
                }

                groupedAgentWidgets.add(agentCard(agent));
              }
            }

            List<String> agenttypelist = ['By Type', ...provider.allAgentTypes];



            // Add a loading indicator at the end if there is more data
            if (hasMore) {
              groupedAgentWidgets.add(
                Padding(
                  padding: EdgeInsets.all(16.h),
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }
            // --- Grouping Logic End ---

            return Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 16.w : 13.w,
                        vertical: isTablet ? 6.h : 12.h,
                      ),
                      decoration: BoxDecoration(color: Colors.white),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "View and control your hotel's agents easily.",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  color: Colors.black87,
                                ),
                              ),
                              GestureDetector(
                                onTap: _showSortBottomSheet,
                                child: Container(
                                  height: isTablet ? 20.h : 30.h,
                                  width: isTablet ? 20.w : 30.w,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5.r),
                                    border: Border.all(
                                      color: const Color(0xFFEDEDED),
                                    ),
                                  ),
                                  padding: EdgeInsets.all(isTablet ? 4.w : 6.w),
                                  child: Image.asset('assets/images/sort.png'),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: isTablet ? 8.h : 10.h),
                          Row(
                            children: [
                              SizedBox(
                                width: 90.w,
                                child: _buildFilterDropdown(
                                  items: const [
                                    "By Status",
                                    "Active",
                                    "Inactive",
                                  ],
                                  currentValue: _selectedStatusFilter!,
                                  onChanged: (val) {
                                    setState(() => _selectedStatusFilter = val);
                                    final provider = context
                                        .read<TravelAgentProvider>();
                                    provider.resetData();
                                    _fetchDataWithCurrentFilters();
                                    if (val == "By Status") {
                                      provider.clearStatusFilter();
                                    }
                                  },
                                  isTablet: isTablet,
                                ),
                              ),
                              SizedBox(width: 10.w),
                              SizedBox(
                                width: 90.w,
                                child: _buildFilterDropdown(
                                  items: agenttypelist,
                                  currentValue: _selectedTypeFilter!,
                                  onChanged: (val) {
                                    setState(() => _selectedTypeFilter = val);
                                    final provider = context
                                        .read<TravelAgentProvider>();
                                    provider.setAgentTypeFilter(
                                      val == "By Type" ? null : val,
                                    );
                                    _fetchDataWithCurrentFilters();
                                  },
                                  isTablet: isTablet,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 5.h),

                    Expanded(
                      child: Center(
                        child: Container(
                          constraints: isTablet 
                              ? BoxConstraints(maxWidth: 600.w)
                              : null,
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 16.w : 13.w,
                          ),
                          child: Column(
                            children: [
                              if (errorMessage != null && displayAgents.isEmpty)
                                Expanded(child: _buildErrorWidget(errorMessage!))
                              else if (isLoading && displayAgents.isEmpty)
                                Expanded(child: _buildLoadingWidget())
                              else if (displayAgents.isEmpty)
                                Expanded(
                                  child: SingleChildScrollView(
                                    child: _buildEmptyWidget(),
                                  ),
                                )
                              else
                                Expanded(
                                  // Use ListView.builder with the pre-built list of widgets
                                  child: ListView.builder(
                                    controller: _scrollController,
                                    itemCount: groupedAgentWidgets.length,
                                    itemBuilder: (context, index) {
                                      return groupedAgentWidgets[index];
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_canCreate)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: isTablet ? 15.h : 20.h,
                    child: Center(
                      child: SizedBox(
                        width: isTablet ? 0.25.sw : 0.35.sw,
                        child: ElevatedButton.icon(
                          icon: Image.asset(
                            "assets/images/add.png",
                            color: Colors.white,
                            height: isTablet ? 10.r : 16.r,
                          ),
                          onPressed: () =>
                              pushFast(context, AddAgentScreen(), ms: 100),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF7EA56C),
                            padding: EdgeInsets.symmetric(
                              vertical: isTablet ? 7.h : 11.h,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            elevation: 4.r,
                          ),
                          label: Text(
                            "Add Agent",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

              ],
            );
          },
        ),
      ),
    );
  }

  // Removed unused _getMonthName method

  Widget agentCard(TravelAgentItem agent) {
    final isTablet = 1.sw > 600;

    // ************************************************
    // FIX: Removed the outer Column and date logic from
    // the agentCard, as the date header is now handled
    // in the ListView.builder for grouping.
    // ************************************************

    return GestureDetector(
      onTap: () =>
          pushFast(context, AgentDetailScreen(agentData: agent, canEditAndDelete: _canCreate,), ms: 100),
      child: Padding(
        padding: EdgeInsets.only(left: 10.w, right: 10.w),
        child: Container(
          margin: EdgeInsets.only(bottom: isTablet ? 6.h : 10.h),
          padding: EdgeInsets.all(isTablet ? 10.r : 12.r),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(isTablet ? 8.r : 12.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ICON
                  Container(
                    height: isTablet ? 30.h : 45.h,
                    width: isTablet ? 30.w : 45.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5FF),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Image.asset(
                          "assets/images/agent_icon.png",
                          height: isTablet ? 16.h : 20.h,
                          width: isTablet ? 16.w : 20.w,
                        ),
                    ),
                  ),

                  SizedBox(width: isTablet ? 8.w : 12.w),

                  // TEXTS
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // NAME + ACTIVE TAG
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                agent.agentName,
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: isTablet ? 6.w : 10.w,
                                vertical: isTablet ? 2.h : 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: agent.status
                                    ? Colors.green.withOpacity(0.1)
                                    : Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: agent.status
                                      ? const Color(0xFFBEEBC8)
                                      : Colors.red.shade200,
                                ),
                              ),
                              child: Text(
                                agent.status ? "Active" : "Inactive",
                                style: TextStyle(
                                  color: agent.status
                                      ? const Color(0xFF1FA155)
                                      : Colors.red,
                                  fontSize: isTablet ? 7.sp : 10.sp,
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: isTablet ? 2.h : 3.h),

                        Text(
                          agent.agentType,
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 11.sp,
                            color: const Color(0xFF6B7280),
                          ),
                        ),

                        SizedBox(height: isTablet ? 6.h : 10.h),

                        // Contact + Phone
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // CONTACT
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Contact",
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 11.sp,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  agent.contactPersonName,
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),

                            // PHONE
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Phone",
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 11.sp,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  agent.contactNumber,
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        SizedBox(height: isTablet ? 6.h : 10.h),

                        // COMMISSION
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Commission",
                              style: TextStyle(
                                fontSize: isTablet ? 7.sp : 11.sp,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              '${agent.commissionValue}${agent.commissionType == 'Fixed Amount' ? '' : '%'}',
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ],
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
    );
  }
}

Widget _buildFilterDropdown({
  required List<String> items,
  required String currentValue,
  required Function(String) onChanged,
  required bool isTablet,
}) {
  // Create a list of unique items
  final uniqueItems = items.toSet().toList();

  // Ensure the current value is in the list, otherwise use the first item
  final String safeCurrentValue = uniqueItems.contains(currentValue)
      ? currentValue
      : (uniqueItems.isNotEmpty ? uniqueItems[0] : "By Type");

  return Container(
    height: 25.h,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(5.r),
      border: Border.all(color: const Color(0xFFD0D5DD)),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton2<String>(
        value: safeCurrentValue,
        isExpanded: true,
        dropdownStyleData: DropdownStyleData(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            color: Colors.white,
            border: Border.all(color: const Color(0xFFD0D5DD)),
          ),
          elevation: 2,
          offset: const Offset(0, -2),
        ),
        buttonStyleData: ButtonStyleData(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          height: 25.h,
          width: double.infinity,
        ),
        iconStyleData: IconStyleData(
          icon: Icon(
            Icons.keyboard_arrow_down_outlined,
            size: isTablet ? 13.sp : 20.sp,
            color: const Color(0xFF667085),
          ),
        ),
        items: uniqueItems.map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(
              value,
              style: TextStyle(
                fontSize: isTablet ? 8.sp : 10.sp,
                color: Colors.black,
              ),
            ),
          );
        }).toList(),
        onChanged: (String? newValue) {
          if (newValue != null) {
            onChanged(newValue);
          }
        },
      ),
    ),
  );
}
