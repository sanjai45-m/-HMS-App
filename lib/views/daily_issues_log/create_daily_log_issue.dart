import 'dart:developer';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/views/daily_issues_log/daily_issue_log_fileservice.dart';
import 'package:hms_backoffice/views/daily_issues_log/image_viewer_dialog.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../core/utils/constant.dart';
import '../../models/daily_issue/daily_issue_log_response.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../providers/daily_issue_log/create_daily_issue_provider.dart';
import '../../widgets/daily_log_issue/_buildfieldrow.dart';
import 'daily_issue_details_page.dart';
import 'daily_issues_log_management.dart';
import 'frontoffice_service.dart';

class CreateDailyLogIssue extends StatefulWidget {
  final bool isedited;
  final DailyIssueLogResponse? dailyIssueLogResponse;
  final bool canEditAndDelete;

  final int? dailyissueid;
  final DateTime? dailyIssueTime;
  final int? createdBy;
  final String? roomNumber;
  final int? branchId;
  final String? staffName;
  final String? dailyIssueStatus;
  final String? description;
  final int? documentId;

  const CreateDailyLogIssue({
    super.key,
    required this.isedited,
    this.dailyissueid,
    this.dailyIssueTime,
    this.createdBy,
    this.roomNumber,
    this.branchId,
    this.staffName,
    this.dailyIssueStatus,
    this.description,
    this.documentId,
    this.dailyIssueLogResponse,
    required this.canEditAndDelete,
  });

  @override
  State<CreateDailyLogIssue> createState() => _CreateDailyLogIssueState();
}

class _CreateDailyLogIssueState extends State<CreateDailyLogIssue> {
  TextEditingController roomNoController = TextEditingController();
  TextEditingController staffcontroller = TextEditingController();
  TextEditingController issuetypecontroller = TextEditingController();
  final FocusNode _roomNoFocusNode = FocusNode();
  final FocusNode _staffNameFocusNode = FocusNode();
  final FocusNode _descriptionFocusNode = FocusNode();
  final FocusNode _issueTypeFocusNode = FocusNode();

  List<String> _selectedoptions = ['Open', 'In Progress', 'Completed'];
  List<String> _selecteduseroptions = [];
  String? selectedStatus;
  String? selecteduser;
  int? selecteduserid;
  late List<DailyIssueDocument> _existingDocuments;
  String? _selectedissuetype;

  List<String> hmsIssueHeadlines = [
    "Reservation & Booking Issues",
    "Check-In Issues",
    "Check-Out Issues",
    "Room Management Issues",
    "Housekeeping Issues",
    "Billing & Invoicing Issues",
    "Payment Issues",
    "POS Integration Issues",
    "Inventory & Asset Issues",
    "Staff & User Management Issues",
    "Guest Management Issues",
    "Reporting & Analytics Issues",
    "Multi-Branch / Chain Hotel Issues",
    "Pricing & Rate Issues",
    "Technical Issues",
    "Integration Issues",
    "Data & Security Issues",
    "Customization Issues",
    "Scalability Issues",
    "Guest Experience Issues",
    "Compliance & Legal Issues",
    "Mobile App Issues",
    "Real-World Production Issues",
    "Other",
  ];

  String? _selectedFileName;
  int? _selectedFileSizeBytes;
  TextEditingController descriptionController =
      TextEditingController(); // Added controller
  final ImagePicker _picker = ImagePicker();
  final bool isTablet = ScreenUtil().screenWidth > 600;
  List<File> _selectedFile = [];
  String createddatetime = '';

  @override
  void initState() {
    super.initState();
    _loadRoles();
    if (widget.isedited == true) {
      roomNoController.text = widget.dailyIssueLogResponse?.roomNumber ?? '';
      staffcontroller.text = widget.dailyIssueLogResponse?.staffName ?? '';
      final String? apiStatus = widget.dailyIssueLogResponse?.dailyIssueStatus;

      if (_selectedoptions.contains(apiStatus)) {
        selectedStatus = apiStatus;
      } else {
        selectedStatus = null;
      }

      descriptionController.text =
          widget.dailyIssueLogResponse?.description ?? '';
      final String? existingIssueType = widget.dailyIssueLogResponse?.issueType;
      if (existingIssueType != null &&
          existingIssueType.isNotEmpty &&
          !hmsIssueHeadlines.contains(existingIssueType)) {
        hmsIssueHeadlines.insert(
          hmsIssueHeadlines.length - 1,
          existingIssueType,
        );
      }
      if (hmsIssueHeadlines.contains(existingIssueType)) {
        _selectedissuetype = existingIssueType;
      } else {
        _selectedissuetype = null;
      }

      createddatetime =
          widget.dailyIssueLogResponse?.createdDate != null &&
              widget.dailyIssueLogResponse!.createdDate.contains('T')
          ? () {
              final DateTime parsedDate = DateTime.parse(
                widget.dailyIssueLogResponse!.createdDate,
              );

              final String dateFormatted = DateFormat(
                'dd MMM yyyy',
              ).format(parsedDate);

              final String timeFormatted = DateFormat(
                'hh:mm a',
              ).format(parsedDate);

              return "$dateFormatted $timeFormatted";
            }()
          : '';
      _existingDocuments = widget.dailyIssueLogResponse?.documents != null
          ? List<DailyIssueDocument>.from(
              widget.dailyIssueLogResponse!.documents,
            )
          : [];
    } else {
      _existingDocuments = [];
      createddatetime = DateFormat(
        'MMM dd, yyyy - HH:mm a',
      ).format(DateTime.now());
    }
  }

  @override
  void dispose() {
    roomNoController.dispose();
    staffcontroller.dispose();
    descriptionController.dispose();
    _roomNoFocusNode.dispose();
    _staffNameFocusNode.dispose();
    _descriptionFocusNode.dispose();
    super.dispose();
  }

  final List<int> _docIdsToDelete = [];

  List<Map<String, dynamic>> _allRolesRaw = [];

  void _removeExistingDocument(DailyIssueDocument doc) {
    setState(() {
      _existingDocuments.remove(doc);
      if (doc.docId != null) {
        _docIdsToDelete.add(doc.docId!);
      }
    });
  }

  Future<void> _loadRoles() async {
    try {
      final List<Map<String, dynamic>> rolesData =
          await FrontofficeService.getAllroles();

      final List<String> userNames = rolesData
          .map((user) => user['userName'] as String)
          .toList();

      setState(() {
        _allRolesRaw = rolesData;
        _selecteduseroptions = userNames;

        if (widget.isedited && widget.dailyIssueLogResponse != null) {
          final existingUser = _allRolesRaw.firstWhere(
            (u) =>
                u['userId'] ==
                widget.dailyIssueLogResponse?.dailyIssueCreatedBy,
            orElse: () => {},
          );
          if (existingUser.isNotEmpty) {
            final String name = existingUser['userName'];

            if (_selecteduseroptions.contains(name)) {
              selecteduser = name;
              selecteduserid = widget.dailyIssueLogResponse?.dailyIssueCreatedBy;
            } else {
              selecteduser = null;
              selecteduserid = null;
            }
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
                height:
                    MediaQuery.of(context).size.height * (isTablet ? 0.5 : 0.7),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.all(isTablet ? 12.w : 16.w),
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
                    padding: EdgeInsets.all(isTablet ? 3.w : 4.w),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: isTablet ? 12.w : 20.w,
                    ),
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

  void _removeSelectedFile(File fileToRemove) {
    setState(() {
      _selectedFile.removeWhere((file) => file.path == fileToRemove.path);
    });
  }

  final DailyLogFileService _fileservice = DailyLogFileService();

  void _showImagePicker(BuildContext context) {
    _fileservice.showImagePicker(
      context,
      onImageSourceSelected: (source) => _pickImage(source),
      onDocumentSelected: _pickDocument,
    );
  }

  Future<void> _pickDocument() async {
    try {
      final file = await _fileservice.pickDocument();
      if (file != null) {
        setState(() {
          _selectedFile.addAll(file);
        });
      }
    } catch (e) {
      ToastService.showError(context, "Error picking document: $e");
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final List<File> files = await _fileservice.pickImage(source);
      if (files.isNotEmpty) {
        setState(() {
          _selectedFile.addAll(files);
        });
      }
    } catch (e) {
      ToastService.showError(context, "Error picking image: $e");
    }
  }

  void handlelogissue() async {
    if (selecteduserid == null) {
      ToastService.showError(context, "Please select a user");
      return;
    }

    if (roomNoController.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter a room number or area");
      return;
    }
    if (selectedStatus == null) {
      ToastService.showError(context, "Please select a status");
      return;
    }

    if (descriptionController.text.trim().isEmpty) {
      ToastService.showError(context, "Please enter a description");
      return;
    }

    if (_selectedissuetype == null) {
      ToastService.showError(context, "Please select an issue type");
      return;
    }

    final dailylogissueProvider = Provider.of<CreateDailyIssueProvider>(
      context,
      listen: false,
    );
    final branchProvider = context.read<SelectedBranchProvider>();

    final List<File> documentFiles = _selectedFile;

    int branchId = (int.tryParse(branchProvider.selectedBranchId ?? '0') ?? 0);
    String issueType = '';
    if (_selectedissuetype != null && _selectedissuetype == 'Other') {
      issueType = issuetypecontroller.text.trim();
      if (issueType.isNotEmpty && !hmsIssueHeadlines.contains(issueType)) {
        setState(() {
          hmsIssueHeadlines.insert(hmsIssueHeadlines.length - 1, issueType);
          _selectedissuetype = issueType;
        });
      }
    } else {
      issueType = _selectedissuetype ?? '';
    }
    final success = !widget.isedited
        ? await dailylogissueProvider.createDailyIssue(
            dailyIssueTime: DateTime.now(),
            createdBy: selecteduserid ?? 0,
            roomNumber: roomNoController.text.trim(),
            branchId: branchId,
            staffName: staffcontroller.text.trim(),
            dailyIssueStatus: selectedStatus ?? 'Open',
            description: descriptionController.text.trim(),
            documentFiles: documentFiles,
            issueType: issueType,
          )
        : await dailylogissueProvider.updateDailyIssue(
            dailyIssueId: widget.dailyIssueLogResponse?.dailyIssueId ?? 0,
            dailyIssueTime: widget.dailyIssueTime ?? DateTime.now(),
            createdBy: selecteduserid!,
            roomNumber: roomNoController.text.trim(),
            branchId: branchId,
            staffName: staffcontroller.text.trim(),
            dailyIssueStatus: selectedStatus ?? 'Open',
            description: descriptionController.text.trim(),
            documentFiles: documentFiles,
            docIdsToDelete: _docIdsToDelete,
            issueType: issueType,
          );
    if (success && mounted) {
      ToastService.showSuccess(
        context,
        widget.isedited ? "Updated successfully!" : "Created successfully!",
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const DailyIssuesLogManagement(),
        ),
      );
    } else if (mounted) {
      ToastService.showError(
        context,
        dailylogissueProvider.errorMessage ?? "Operation failed",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          widget.isedited == false
              ? Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DailyIssuesLogManagement(),
                  ),
                )
              : Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DailyIssueDetailsPage(
                      dailyIssueLogResponse: widget.dailyIssueLogResponse!,
                      canEditAndDelete: widget.canEditAndDelete,
                    ),
                  ),
                );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F5F4),
        appBar: GradientAppBar(
          title: 'Daily Issues Log',
          onBack: () {
            widget.isedited == false
                ? Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DailyIssuesLogManagement(),
                    ),
                  )
                : Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DailyIssueDetailsPage(
                        dailyIssueLogResponse: widget.dailyIssueLogResponse!,
                        canEditAndDelete: widget.canEditAndDelete,
                      ),
                    ),
                  );
          },
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(left: 10.w, right: 10.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 12.h),
                SizedBox(
                  height: 16.h,
                  width: 314.w,
                  child: Text(
                    'Fill out the details below to reports a facility problem',
                    style: TextStyle(
                      fontSize: isTablet ? 8.sp : 12.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF000000),
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: 15.w,
                      right: 15.w,
                      bottom: 15.h,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 5.h),
                        buildRowItem(
                          'Time (Read-Only)',
                          isTablet: isTablet,
                          iseditable: false,
                          createdtime: createddatetime,
                        ),
                        buildRowItem(
                          isRequired: true,
                          'Created by ',
                          isTablet: isTablet,
                          hint: 'Select User',
                          iseditable: true,
                          isDropdown: true,
                          items: _selecteduseroptions,
                          dropdownValue: selecteduser,
                          onChanged: (newValue) {
                            setState(() {
                              selecteduser = newValue!;
                              selecteduserid = _allRolesRaw.firstWhere(
                                (user) => user['userName'] == newValue,
                              )['userId'];
                            });
                          },
                        ),
                        if (_selectedissuetype != null &&
                            _selectedissuetype == 'Other') ...[
                          buildRowItem(
                            isRequired: true,
                            'Issue Type',
                            isTablet: isTablet,
                            iseditable: true,
                            controller: issuetypecontroller,
                            focusNode: _issueTypeFocusNode,
                            maxheight: 30.h,
                          ),
                        ] else
                          buildRowItem(
                            isRequired: true,
                            'Issue Type',
                            isTablet: isTablet,
                            hint: 'Select Issue Type',
                            iseditable: true,
                            isDropdown: true,
                            items: hmsIssueHeadlines,
                            dropdownValue: _selectedissuetype,
                            onChanged: (newValue) {
                              setState(() {
                                _selectedissuetype = newValue!;
                              });
                            },
                          ),
                        buildRowItem(
                          isRequired: true,
                          'Room / Area',
                          isTablet: isTablet,
                          iseditable: true,
                          controller: roomNoController,
                          focusNode: _roomNoFocusNode,
                          maxheight: 30.h,
                        ),
                        buildRowItem(
                          'Staff',
                          isTablet: isTablet,
                          iseditable: true,
                          controller: staffcontroller,
                          focusNode: _staffNameFocusNode,
                          maxheight: 30.h,
                        ),
                        buildRowItem(
                          isRequired: true,
                          'Status',
                          isTablet: isTablet,
                          iseditable: true,
                          isDropdown: true,
                          items: _selectedoptions,
                          dropdownValue: selectedStatus,
                          onChanged: (newValue) {
                            setState(() {
                              selectedStatus = newValue!;
                            });
                          },
                        ),
                        // Updated Description item
                        buildRowItem(
                          isRequired: true,
                          'Description',
                          isTablet: isTablet,
                          iseditable: true,
                          controller: descriptionController,
                          focusNode: _descriptionFocusNode,
                          maxLines: 3,
                          hint: 'Enter description here...',
                        ),
                        Text(
                          "Upload Multiple Images",
                          style: TextStyle(
                            fontSize: isTablet ? 7.sp : 12.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF303030),
                          ),
                        ),
                        SizedBox(height: 6.h),
                        GestureDetector(
                          onTap: () => _showImagePicker(context),
                          child: Container(
                            height: isTablet ? 24.h : 30.h,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6.r),
                              border: Border.all(
                                color: const Color(0xFFE8E8E8),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  "assets/images/add_addtachment.png",
                                  width: isTablet ? 10.w : 15.w,
                                  height: isTablet ? 10.w : 15.w,
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  "Add Attachments",
                                  style: TextStyle(
                                    fontSize: isTablet ? 7.sp : 12.sp,
                                    color: const Color(0xFF75985E),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        if (_existingDocuments.isNotEmpty ||
                            _selectedFile != null) ...[
                          SizedBox(height: 12.h),

                          ..._existingDocuments.map((doc) {
                            return Padding(
                              padding: EdgeInsets.only(bottom: 8.h),
                              child: GestureDetector(
                                onTap: () {
                                  _viewImage(
                                    BaseUrl.imageUrl + doc.document,
                                    isTablet,
                                  );
                                },
                                child: Container(
                                  padding: EdgeInsets.all(
                                    isTablet ? 10.w : 12.w,
                                  ),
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
                                          children: [
                                            Text(
                                              path.basename(doc.document),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              "Click to view",
                                              style: TextStyle(
                                                fontSize: isTablet
                                                    ? 8.sp
                                                    : 10.sp,
                                                color: Color(0xffE85829),
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () =>
                                            _removeExistingDocument(doc),
                                        child: Image.asset(
                                          'assets/images/trash.png',
                                          width: isTablet ? 20.w : 24.w,
                                          height: isTablet ? 20.h : 24.h,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                          if (_selectedFile.isNotEmpty)
                            ..._selectedFile.map(
                              (file) => Padding(
                                padding: EdgeInsets.only(bottom: 8.h),
                                child: Container(
                                  padding: EdgeInsets.all(
                                    isTablet ? 10.w : 12.w,
                                  ),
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
                                        child: GestureDetector(
                                          onTap: () => ImageViewerDialog.show(
                                            context: context,
                                            imageFile: file,
                                          ),

                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,

                                            children: [
                                              Text(
                                                path.basename(file.path),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              Text(
                                                "Click to view",
                                                style: TextStyle(
                                                  fontSize: isTablet
                                                      ? 8.sp
                                                      : 10.sp,
                                                  color: Color(0xffE85829),
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => _removeSelectedFile(file),
                                        child: Image.asset(
                                          'assets/images/trash.png',
                                          width: isTablet ? 20.w : 24.w,
                                          height: isTablet ? 20.h : 24.h,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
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
              onPressed: handlelogissue,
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
                widget.isedited == false ? "Create Issue" : "Update Issue",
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
