import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../models/daily_issue/daily_issue_log_response.dart';
import '../../providers/daily_issue_log/create_daily_issue_provider.dart';
import '../vendor/lib/screen/vendor/vendordetails/widget/detailsfield.dart';
import 'create_daily_log_issue.dart';
import 'daily_issues_log_management.dart';
import 'frontoffice_service.dart';

class DailyIssueDetailsPage extends StatefulWidget {
  final DailyIssueLogResponse dailyIssueLogResponse;
  final bool canEditAndDelete;

  const DailyIssueDetailsPage({super.key, required this.dailyIssueLogResponse,   required this.canEditAndDelete,});

  @override
  State<DailyIssueDetailsPage> createState() => _DailyIssueDetailsPageState();
}

class _DailyIssueDetailsPageState extends State<DailyIssueDetailsPage> {
  List<Map<String, dynamic>> _allRolesRaw = [];
  List<DailyIssueDocument> _existingDocuments = [];

  String selecteduser = '';

  @override
  void initState() {
    super.initState();
    _existingDocuments = widget.dailyIssueLogResponse?.documents != null
        ? List<DailyIssueDocument>.from(widget.dailyIssueLogResponse!.documents)
        : [];
    _loadRoles();
  }

  Future<void> _viewImage(String url, bool isTablet) async {
    final String extension = path.extension(url).toLowerCase();
    final bool isPdf =
        extension == '.pdf' || url.toLowerCase().contains('.pdf');

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(10.w),
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                height: MediaQuery.of(context).size.height * 0.7,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.all(16.w),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: isPdf
                      ? FutureBuilder<File>(
                          future: _downloadFile(url),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            } else if (snapshot.hasError || !snapshot.hasData) {
                              return const Center(
                                child: Text("Could not load PDF"),
                              );
                            }
                            return PDFView(
                              filePath: snapshot.data!.path,
                              enableSwipe: true,
                              swipeHorizontal: false,
                              autoSpacing: false,
                              pageFling: false,
                            );
                          },
                        )
                      : Image.network(
                          url,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Text(
                                'Unable to load image',
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  color: Colors.grey[600],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
              Positioned(
                top: 8.w,
                right: 8.w,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, color: Colors.white, size: 20.w),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<File> _downloadFile(String url) async {
    final response = await HttpClient().getUrl(Uri.parse(url));
    final downloaded = await response.close();
    final bytes = await consolidateHttpClientResponseBytes(downloaded);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/temp_preview.pdf');
    await file.writeAsBytes(bytes);
    return file;
  }

  Future<void> _loadRoles() async {
    try {
      final List<Map<String, dynamic>> rolesData =
          await FrontofficeService.getAllroles();

      final List<String> userNames = rolesData
          .where((user) => user['role'] == 'FrontOffice')
          .map((user) => user['userName'] as String)
          .toList();

      setState(() {
        _allRolesRaw = rolesData;

        if (widget.dailyIssueLogResponse != null) {
          final existingUser = _allRolesRaw.firstWhere(
            (u) =>
                u['userId'] ==
                widget.dailyIssueLogResponse?.dailyIssueCreatedBy,
            orElse: () => {},
          );
          if (existingUser.isNotEmpty) {
            selecteduser = existingUser['userName'];
          }
        }
      });
    } catch (e) {
      if (mounted) {
        debugPrint("Error loading roles: $e");
        ToastService.showError(context, "Failed to load roles: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => DailyIssuesLogManagement()),
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F5F4),

        appBar: GradientAppBar(
          title: 'Daily Issues Log',
          showedit: widget.canEditAndDelete,
          onBack: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => DailyIssuesLogManagement(),
              ),
            );
          },

          oneditpressed:widget.canEditAndDelete
              ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CreateDailyLogIssue(
                        isedited: true,
                        dailyIssueLogResponse: widget.dailyIssueLogResponse,
                        canEditAndDelete: widget.canEditAndDelete,
                      ),
                    ),
                  );
                } : null,
        ),

        body: Padding(
          padding: EdgeInsets.only(
            left: isTablet ? 8.w : 10.w,
            right: isTablet ? 8.w : 10.w,
          ),
          child: SizedBox(
            width: isTablet ? 330.w : 371.w,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: isTablet ? 8.h : 12.h),
                  Text(
                    'Fill out the details below to reports a facility problem',
                    style: TextStyle(
                      fontSize: isTablet ? 7.sp : 12.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF000000),
                    ),
                  ),
                  SizedBox(height: isTablet ? 8.h : 12.h),

                  Container(
                    height: isTablet ? 135.h : 180.h,
                    width: isTablet ? 330.w : 371.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(isTablet ? 6.r : 8.r),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(isTablet ? 6.0 : 8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: isTablet ? 20.h : 28.h,
                            width: isTablet ? 310.w : 341.w,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Issue Information',
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black,
                                  ),
                                ),
                                SizedBox(width: isTablet ? 8.w : 10.w),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: isTablet ? 10.w : 12.w,
                                    vertical: isTablet ? 4.h : 5.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        widget
                                                .dailyIssueLogResponse
                                                .dailyIssueStatus ==
                                            'Completed'
                                        ? Color(0xFF4CAF50).withOpacity(0.1)
                                        : widget
                                                  .dailyIssueLogResponse
                                                  .dailyIssueStatus ==
                                              'In Progress'
                                        ? Color(0xFFFF9800).withOpacity(0.1)
                                        : widget
                                                  .dailyIssueLogResponse
                                                  .dailyIssueStatus ==
                                              'Open'
                                        ? Color(0xFFB91C1C).withOpacity(0.1)
                                        : Colors.grey,
                                    borderRadius: BorderRadius.circular(
                                      isTablet ? 60.r : 100.r,
                                    ),
                                  ),
                                  child: Text(
                                    '${widget.dailyIssueLogResponse.dailyIssueStatus}',
                                    style: TextStyle(
                                      fontSize: isTablet ? 6.sp : 9.sp,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          widget
                                                  .dailyIssueLogResponse
                                                  .dailyIssueStatus ==
                                              'Completed'
                                          ? Color(0xFF4CAF50)
                                          : widget
                                                    .dailyIssueLogResponse
                                                    .dailyIssueStatus ==
                                                'In Progress'
                                          ? Color(0xFFFF9800)
                                          : widget
                                                    .dailyIssueLogResponse
                                                    .dailyIssueStatus ==
                                                'Open'
                                          ? Color(0xFFB91C1C)
                                          : Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          detailsfield(
                            'Created by',
                            '${selecteduser}',
                            image: 'assets/images/issue_person.png',
                          ),
                          SizedBox(height: isTablet ? 6.h : 10.h),
                          detailsfield(
                            'Room/Area',
                            '${widget.dailyIssueLogResponse.roomNumber}',
                            image: 'assets/images/issue_room.png',
                          ),
                          SizedBox(height: isTablet ? 6.h : 10.h),
                          detailsfield(
                            'Assigned to',
                            image: 'assets/images/issue_assigned.png',
                            widget.dailyIssueLogResponse.staffName == null
                                ? 'Not Assigned'
                                : '${widget.dailyIssueLogResponse.staffName}',
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: isTablet ? 8.h : 12.h),
                  Container(
                    width: isTablet ? 330.w : 371.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(isTablet ? 6.r : 8.r),
                    ),
                    padding: EdgeInsets.all(isTablet ? 6.0 : 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Description',
                          style: TextStyle(
                            fontSize: isTablet ? 8.sp : 14.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),

                        SizedBox(height: isTablet ? 6.h : 10.h),

                        Text(
                          (widget.dailyIssueLogResponse.description != null &&
                                  widget
                                      .dailyIssueLogResponse
                                      .description
                                      .isNotEmpty)
                              ? widget.dailyIssueLogResponse.description
                              : 'No Description',
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 12.sp,
                            fontWeight: FontWeight.w400,
                          ),
                        ),

                        SizedBox(height: isTablet ? 6.h : 10.h),

                        ..._existingDocuments.map(
                          (doc) => Padding(
                            padding: EdgeInsets.only(bottom: 4.h),
                            child: GestureDetector(
                              onTap: () {
                                _viewImage(
                                  BaseUrl.imageUrl + doc.document,
                                  isTablet,
                                );
                              },
                              child: Container(
                                height: 57.h,
                                padding: EdgeInsets.all(isTablet ? 10.w : 12.w),
                                decoration: BoxDecoration(
                                  color: const Color(0xffF9F9F9),
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(
                                    color: const Color(0xffE9E9E9),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Image.asset(
                                      'assets/images/file.png',
                                      width: isTablet ? 20.w : 24.w,
                                      height: isTablet ? 20.h : 24.h,
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            path.basename(doc.document),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            "Click to view",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 10.sp,
                                              color: Color(0xffE85829),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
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
          ),
        ),
        bottomNavigationBar: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? 12.w : 16.w,
            vertical: isTablet ? 4.h : 5.h,
          ),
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
              onPressed:
                  // (widget.dailyIssueLogResponse.staffName == null ||
                  //         widget.dailyIssueLogResponse.staffName!.isEmpty) ||
                  //     (widget.dailyIssueLogResponse.dailyIssueStatus ==
                  //             'Completed' )
                  // ? null
                  // :
                      () {
                      final _provider = Provider.of<CreateDailyIssueProvider>(
                        context,
                        listen: false,
                      );
                      _provider.changetoCompleted(
                        dailyIssueId: widget.dailyIssueLogResponse.dailyIssueId,
                        context,
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF75985E),
                disabledBackgroundColor: Colors.grey.shade400,
                foregroundColor: Colors.white,
                disabledForegroundColor: Colors.white70,
                padding: EdgeInsets.symmetric(vertical: isTablet ? 7.h : 8.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                elevation: 0,
              ),
              child: Text(
                "Mark as Completed",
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
