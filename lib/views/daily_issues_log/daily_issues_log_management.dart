import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/menu/menu_screen.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/widget/calendar_widget.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/utils/permission_helper.dart';
import '../../providers/daily_issue_log/daily_issue_log_list_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';
import '../../widgets/navigation_helper/navigation_helper.dart';
import '../dashboard/dashboard_screen.dart';
import 'create_daily_log_issue.dart';
import 'daily_issue_details_page.dart';
import 'daily_issue_log_card.dart';

class DailyIssuesLogManagement extends StatefulWidget {
  final bool? isNavbar;

  const DailyIssuesLogManagement({super.key, this.isNavbar});

  @override
  State<DailyIssuesLogManagement> createState() =>
      _DailyIssuesLogManagementState();
}

class _DailyIssuesLogManagementState extends State<DailyIssuesLogManagement> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'All Issues';
  bool _canCreate = false;
  final int openIssuesCount = 12;
  final int completedIssuesCount = 5;
  late final ScrollController _scrollController;


  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    _loadPermissions();
    _loadInitialData();

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  void _onScroll() {
    final provider = context.read<DailyIssueLogListProvider>();

    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    const threshold = 200.0;

    if (currentScroll >= (maxScroll - threshold)) {
      if (!provider.isLoadingMore && provider.hasMore) {
        provider.fetchDailyIssues(loadMore: true, context: context);
      }
    }
  }

  Future<void> _loadPermissions() async {
    try {
      final canWrite = await PermissionHelper.canWrite("dailyissueslog");
      if (!mounted) return;
      setState(() {
        _canCreate = canWrite;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _canCreate = false);
    }
  }

  Future<void> _loadInitialData() async {
    _searchController.text = '';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DailyIssueLogListProvider>().fetchDailyIssues();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    final provider = context.watch<DailyIssueLogListProvider>();

    final filteredIssues = provider.dailyIssues.where((issue) {
      final statusFilter = _selectedFilter.toLowerCase();
      final issueStatus = issue.dailyIssueStatus?.toLowerCase() ?? '';

      final matchesStatus =
          _selectedFilter == 'All Issues' || (issueStatus == statusFilter);

      final query = _searchQuery.toLowerCase();
      final matchesSearch =
          (issue.roomNumber?.toLowerCase() ?? '').contains(query) ||
          (issue.description?.toLowerCase() ?? '').contains(query);

      return matchesStatus && matchesSearch;
    }).toList();
    filteredIssues.sort((a, b) {
      DateTime dateA = DateTime.parse(a.updatedDate ?? a.createdDate);
      DateTime dateB = DateTime.parse(b.updatedDate ?? b.createdDate);
      return dateB.compareTo(dateA);
    });

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async{
        if (!didPop) {
          if (widget.isNavbar == true) {
            Navigator.push(context, MaterialPageRoute(builder: (context)=>DashboardScreen()));
          }
          else{
            await NavigationHelper.navigateToMasterControl(context);

          }
        }
      },

      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: const Color(0xFFF4F5F4),
        appBar: GradientAppBar(
          title: 'Daily Issues Log',
          showHelper: false,
          onBack: () async {
            if (widget.isNavbar == true) {
              Navigator.push(context, MaterialPageRoute(builder: (context)=>DashboardScreen()));
            }
            else{
              await NavigationHelper.navigateToMasterControl(context);

            }
          },
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              color: Colors.white,
              padding: EdgeInsets.fromLTRB(
                16.w,
                isTablet ? 10.h : 12.h,
                16.w,
                isTablet ? 10.h : 12.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 10.w : 10.w,
                            vertical: isTablet ? 6.h : 8.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF6F1),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Open Issues',
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 11.sp,
                                        color: const Color(0xFF666666),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      provider.openIssuesCount.toString(),
                                      style: TextStyle(
                                        fontSize: isTablet ? 14.sp : 20.sp,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Image.asset(
                                'assets/images/complete_issue.png',
                                width: isTablet ? 18.w : 20.w,
                                height: isTablet ? 18.h : 20.h,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTablet ? 10.w : 10.w,
                            vertical: isTablet ? 6.h : 8.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFAEC),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Completed',
                                      style: TextStyle(
                                        fontSize: isTablet ? 7.sp : 11.sp,
                                        color: const Color(0xFF666666),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      provider.completedIssuesCount
                                          .toString()
                                          .padLeft(2, '0'),
                                      style: TextStyle(
                                        fontSize: isTablet ? 14.sp : 20.sp,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Image.asset(
                                'assets/images/open_issue.png',
                                width: isTablet ? 18.w : 20.w,
                                height: isTablet ? 18.h : 20.h,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: isTablet ? 8.h : 10.h),

                  Container(
                    height: isTablet ? 34.h : 30.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F5F4),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 13.sp,
                        color: const Color(0xFF252020),
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search Room No',
                        hintStyle: TextStyle(
                          fontSize: isTablet ? 8.sp : 13.sp,
                          color: const Color(0xFF252020),
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          size: isTablet ? 16.sp : 20.sp,
                          color: const Color(0xFF252020),
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 5.w,
                          vertical: isTablet ? 10.h : 9.h,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: isTablet ? 8.h : 10.h),

                  Row(
                    children: [
                      Expanded(child: _buildFilterChip('All Issues', isTablet)),
                      SizedBox(width: 6.w),
                      Expanded(child: _buildFilterChip('Open', isTablet)),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: _buildFilterChip('In Progress', isTablet),
                      ),
                      SizedBox(width: 6.w),
                      Expanded(child: _buildFilterChip('Completed', isTablet)),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: isTablet ? 12.h : 5.h),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                'Issues',
                style: TextStyle(
                  fontSize: isTablet ? 9.sp : 15.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ),

            SizedBox(height: isTablet ? 12.h : 5.h),

            Expanded(
              child: filteredIssues.isEmpty
                  ? Center(
                      child: Text(
                        'No issues found',
                        style: TextStyle(
                          fontSize: isTablet ? 8.sp : 14.sp,
                          color: Colors.grey,
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                    padding: EdgeInsets.fromLTRB(
                      16.w,
                      0,
                      16.w,
                      50.h,
                    ),
                      itemCount: filteredIssues.length + (provider.isLoadingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == filteredIssues.length) {
                          return Padding(
                            padding: EdgeInsets.all(16.h),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final issue = filteredIssues[index];
                        final String currentfulldate = issue.updatedDate ?? issue.createdDate;
                        final String currentdateonly = currentfulldate.split('T')[0];

                        bool showHeader = false;
                        if (index == 0) {
                          showHeader = true;
                        } else {
                          final prevIssue = filteredIssues[index - 1];
                          final String prevDateOnly = (prevIssue.updatedDate ?? prevIssue.createdDate ?? "").split('T')[0];
                          if (currentdateonly != prevDateOnly) {
                            showHeader = true;
                          }
                        }
                        return Column(
                          children: [
                            if (showHeader) ...[
                              calendarwidget(DateFormat('dd MMM yyyy',).format(DateTime.parse(currentdateonly)),),
                              SizedBox(height: 5.h),
                            ],
                            DailyIssueLogCard(
                              roomNo: 'ROOM/AREA  ${issue.roomNumber}',
                              issue: issue.description,
                              issueType: issue.issueType ?? '',
                              time: issue.createdDate != null && issue.createdDate!.contains('T')
                                  ? () {
                                      final timePart = issue.createdDate!.split('T',)[1];
                                      final hour = int.parse(timePart.split(':')[0],);
                                      final minute = timePart.split(':')[1];
                                      final ampm = hour >= 12 ? 'PM' : 'AM';
                                      final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
                                      return "${displayHour.toString().padLeft(2, '0')}:$minute $ampm";
                              }() : '',
                              assignedTo:
                                  (issue.staffName != null && issue.staffName.isNotEmpty)
                                  ? issue.staffName
                                  : 'Not Assigned',
                              status: issue.dailyIssueStatus,
                              statusColor: issue.dailyIssueStatus == 'Completed'
                                  ? Color(0xFF4CAF50)
                                  : issue.dailyIssueStatus == 'In Progress'
                                  ? Color(0xFFFF9800)
                                  : issue.dailyIssueStatus == 'Open'
                                  ? Color(0xFFB91C1C)
                                  : Colors.grey,
                              isTablet: isTablet,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => DailyIssueDetailsPage(
                                      dailyIssueLogResponse:
                                          filteredIssues[index],
                                      canEditAndDelete: _canCreate,
                                    ),
                                  ),
                                );
                              },
                            ),

                          ],
                        );
                      },
                    ),
            ),

          ],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: _canCreate ?  GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CreateDailyLogIssue(isedited: false, canEditAndDelete: _canCreate,),
              ),
            );
          },
          child: Container(
            width: isTablet ? 100.w : 130.w,
            height: isTablet ? 28.h : 35.h,
            decoration: BoxDecoration(
              color: const Color(0xFF75985E),
              borderRadius: BorderRadius.circular(5.r),
              boxShadow: [
                BoxShadow(
                  color: const Color(0x5975985E),
                  blurRadius: 30.0,
                  offset: const Offset(0.0, 4.0),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/purplus.png',
                  width: isTablet ? 12.w : 15.w,
                  height: isTablet ? 12.h : 15.h,
                ),
                SizedBox(width: 5.w),
                Text(
                  'Log New Issue',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 7.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ) : null,
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isTablet) {
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      child: Container(
        height: isTablet ? 26.h : 34.h,

        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF75985E) : Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF75985E)
                : const Color(0xFFE5E7EB),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isTablet ? 7.sp : 12.sp,
              fontWeight: FontWeight.w500,
              color: isSelected ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}
