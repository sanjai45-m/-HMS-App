import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:intl/intl.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/employee/getall_employee_details_model.dart';
import 'create_employee_screen.dart';
import 'employee_management_screen.dart';

class EmployeeDetailScreen extends StatefulWidget {
  final EmployeeModel employee;
  final bool canEditAndDelete;

  const EmployeeDetailScreen({super.key, required this.employee, required this.canEditAndDelete,});

  @override
  State<EmployeeDetailScreen> createState() => _EmployeeDetailScreenState();
}

class _EmployeeDetailScreenState extends State<EmployeeDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final employee = widget.employee;
    const green = Color(0xFF75985E);

    final primaryAddress = employee.addresses.isNotEmpty
        ? employee.addresses.first
        : null;

    final primaryBank = employee.bankDetails.isNotEmpty
        ? employee.bankDetails.first
        : null;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => EmployeeManagementScreen()),
          );
        }
      },
      child: ResponsiveBuilder(
        builder: (context, sizingInfo) {
          final bool isTablet =
              sizingInfo.deviceScreenType == DeviceScreenType.tablet;

          return Scaffold(
            backgroundColor: const Color(0xFFF4F5F4),
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(120.h),
              child: Container(
                decoration: const BoxDecoration(color: Color(0xFF75985E)),
                padding: EdgeInsets.only(
                  top: 45.h,
                  left: 12.w,
                  right: 12.w,
                  bottom: 5.h,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () =>   Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => EmployeeManagementScreen()),
                      ),
                      child: SizedBox(
                        height: isTablet ? 20.h : 30.h,
                        width: isTablet ? 20.w : 29.w,
                        child: Image.asset('assets/images/green_back.png'),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${employee.firstName ?? ''} ${employee.lastName ?? ''}'
                            .trim(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTablet ? 8.sp : 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: isTablet ? 20.h : 30.h,
                      width: isTablet ? 20.w : 29.w,
                    ),
                  ],
                ),
              ),
            ),
            body: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ), // Reduced padding
                    children: [
                      Container(
                        padding: EdgeInsets.all(10.w), // Reduced padding
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                CircleAvatar(
                                  radius: 22.r,
                                  backgroundImage:
                                      employee.photoUrl!.isNotEmpty
                                      ?NetworkImage('${BaseUrl.imageUrl}${employee.photoUrl}')
                                          :  AssetImage(
                                              'assets/images/profile_imgg.png',
                                            )
                                            ,
                                ),
                                if(widget.canEditAndDelete)
                                Row(
                                  children: [
                                    _actionButton(
                                      text: "Edit",
                                      bgColor: const Color(0xFFEAE9FF),
                                      textColor: const Color(0xFF475CB2),
                                      icon: 'assets/images/edit_purple.png',
                                      isTablet: isTablet,
                                    ),

                                  ],
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              '${employee.firstName ?? ''} ${employee.lastName ?? ''}'
                                  .trim(),
                              style: TextStyle(
                                // Tablet: 8.sp, Mobile: 14.sp
                                fontSize: isTablet ? 8.sp : 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(height: 3.h),
                            _iconTextRow(
                              icon: Icons.verified_user_outlined,
                              label: "Designation: ",
                              value: employee.designation ?? 'Not specified',
                              color: green,
                              isTablet: isTablet,
                            ),
                            _iconTextRow(
                              icon: Icons.apartment_rounded,
                              label: "Department: ",
                              value: employee.departmentName ?? 'Not specified',
                              color: green,
                              isTablet: isTablet,
                            ),
                            SizedBox(height: 12.h), // Reduced spacing
                            // ───────── Tabs ─────────
                            Container(
                              height: 36.h, // Reduced height
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Color(0xFFE0E0E0),
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: TabBar(
                                controller: _tabController,
                                labelColor: green,
                                unselectedLabelColor: const Color(0xFF999999),
                                labelStyle: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  // Tablet: 8.sp, Mobile: 12.sp
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                ),
                                unselectedLabelStyle: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  // Tablet: 7.sp, Mobile: 12.sp
                                  fontSize: isTablet ? 7.sp : 12.sp,
                                ),
                                indicatorColor: green,
                                indicatorWeight: 2.5, // Slightly thinner
                                indicatorSize: TabBarIndicatorSize.tab,
                                dividerColor: Colors.transparent,
                                tabs: const [
                                  Tab(text: "Profile Overview"),
                                  Tab(text: "Bank Details"),
                                ],
                              ),
                            ),

                            // ───────── Tab Views ─────────
                            SizedBox(
                              height: 380.h, // SIGNIFICANTLY REDUCED HEIGHT
                              child: TabBarView(
                                controller: _tabController,
                                children: [
                                  _buildProfileOverview(
                                    employee,
                                    primaryAddress,
                                    isTablet,
                                  ),
                                  _buildBankDetails(primaryBank, isTablet),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ───────── Reusable Components ─────────
  Widget _actionButton({
    required String text,
    required Color bgColor,
    required Color textColor,
    required String icon,
    required bool isTablet,
  }) {
    return GestureDetector(
      onTap: () {
        // Smooth navigation with transition
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                CreateEmployeeScreen(employee: widget.employee,canEditAndDelete: widget.canEditAndDelete,),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  const begin = Offset(1.0, 0.0);
                  const end = Offset.zero;
                  const curve = Curves.easeInOut;
                  var tween = Tween(
                    begin: begin,
                    end: end,
                  ).chain(CurveTween(curve: curve));
                  var offsetAnimation = animation.drive(tween);

                  return SlideTransition(
                    position: offsetAnimation,
                    child: child,
                  );
                },
            transitionDuration: const Duration(milliseconds: 300),
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(5.r),
        ),
        child: Row(
          children: [
            Image.asset(icon, width: 12.w, height: 12.h),
            SizedBox(width: 3.w),
            Text(
              text,
              style: TextStyle(
                // Tablet: 7.sp, Mobile: 11.sp
                fontSize: isTablet ? 7.sp : 11.sp,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconButton({required Color bgColor, required String icon}) {
    return Container(
      width: 25.w, // Smaller
      height: 25.h,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(5.r),
      ),
      padding: EdgeInsets.all(6.w), // Reduced padding
      child: Image.asset(icon, fit: BoxFit.contain),
    );
  }

  Widget _iconTextRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required bool isTablet,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h), // Reduced spacing
      child: Row(
        children: [
          Icon(icon, color: color, size: 12.sp), // Smaller icon
          SizedBox(width: 3.w), // Reduced spacing
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w400,
              // Tablet: 7.sp, Mobile: 12.sp
              fontSize: isTablet ? 7.sp : 12.sp,
              color: Colors.black54,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              // Tablet: 7.sp, Mobile: 12.sp
              fontSize: isTablet ? 7.sp : 12.sp,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileOverview(
    EmployeeModel employee,
    AddressModel? address,
    bool isTablet,
  ) {
    return Padding(
      padding: EdgeInsets.only(top: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _rowField(
            "Employee ID",
            employee.employeeCode ?? "N/A",
            "Mobile",
            employee.mobileNumber ?? "N/A",
            isTablet,
          ),
          _rowField(
            "Email",
            employee.email ?? "N/A",
            "",
            (employee.bloodGroup == null || employee.bloodGroup!.isEmpty)
                ? ""
                : employee.bloodGroup!,
            isTablet,
          ),
          _rowField("Address", _formatAddress(address), "", "", isTablet),
          _rowField(
            "Employment Type",
            employee.employeeTypeName ?? "N/A",
            "Department",
            employee.departmentName ?? "N/A",
            isTablet,
          ),
          _rowField(
            "Salary Type",
            employee.salaryType ?? "N/A",
            "Salary",
            _formatSalary(employee.salary),
            isTablet,
          ),
          _rowField(
            "Joining Date",
            _formatDateFromString(employee.joiningDate),
            "Branch",
            employee.branchName ?? "N/A",
            isTablet,
          ),
          if (employee.documents.isNotEmpty)
            GestureDetector(
              onTap: (){
                showDialog(
                  context: context,
                  builder: (context) => Dialog(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Container(
                      width: isTablet ? 400.w : double.maxFinite,
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Attachments (${employee.documents.length})",
                                style: TextStyle(
                                  fontSize: isTablet ? 10.sp : 16.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: Icon(
                                  Icons.close,
                                  size: isTablet ? 14.sp : 20.sp,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          Divider(color: Colors.grey.shade300, height: 1),
                          SizedBox(height: 10.h),

                          // List of Documents
                          Flexible(
                            child: ListView.separated(
                              shrinkWrap: true,
                              itemCount: employee.documents.length,
                              separatorBuilder: (ctx, index) => SizedBox(height: 8.h),
                              itemBuilder: (context, index) {
                                final doc = employee.documents[index];
                                final docName = doc.filePath;

                                return Container(
                                  padding: EdgeInsets.all(8.w),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F5F5),
                                    borderRadius: BorderRadius.circular(8.r),
                                    border: Border.all(color: const Color(0xFFE0E0E0)),
                                  ),
                                  child: Row(
                                    children: [

                                      Expanded(
                                        child: Image.network('${BaseUrl.imageUrl}$docName'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );

              },
                
              child: _rowField(
                "Attachments",
                "View ${employee.documents.length} Attachment(s)",
                "",
                "",
                isTablet,
                valueColor: const Color(0xFF75985E),
              ),
            ),
          _rowField(
            "Created On",
            _formatDateFromString(employee.createdDate),
            "Last Updated On",
            _formatDateFromString(employee.updatedDate),
            isTablet,
          ),
        ],
      ),
    );
  }

  Widget _buildBankDetails(BankDetailModel? bank, bool isTablet) {
    return Padding(
      padding: EdgeInsets.only(top: 10.h), // Reduced padding
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _singleField(
            "Account Holder Name",
            bank?.accountHolderName ?? "N/A",
            isTablet,
          ),
          _singleField(
            "Account Number",
            bank?.accountNumber ?? "N/A",
            isTablet,
          ),
          _singleField("Bank Name", bank?.bankName ?? "N/A", isTablet),
          _singleField("IFSC Code", bank?.ifsc ?? "N/A", isTablet),
          _singleField("Branch Name", bank?.branchName ?? "N/A", isTablet),
          _singleField("UPI ID", bank?.upiId ?? "N/A", isTablet),
        ],
      ),
    );
  }

  String _formatAddress(AddressModel? address) {
    if (address == null) return "No address";

    final parts = [
      address.addressLine1,
      address.addressLine2,
      address.addressLine3,
      address.cityName,
      address.stateName,
      address.countryName,
    ].where((part) => part != null && part.isNotEmpty).toList();

    return parts.isEmpty ? "No address" : parts.join(", ");
  }

  String _formatSalary(num? salary) {
    return salary != null ? "₹${salary.toStringAsFixed(2)}" : "N/A";
  }

  String _formatDateFromString(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return "N/A";
    }
    try {
      return DateFormat('dd MMM yyyy').format(DateTime.parse(dateString));
    } catch (e) {
      return "N/A";
    }
  }

  Widget _rowField(
    String label1,
    String value1,
    String label2,
    String value2,
    bool isTablet, {
    Color? valueColor,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h), // Reduced spacing
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _labelValue(
              label1,
              value1,
              isTablet,
              valueColor: valueColor,
            ),
          ),
          if (label2.isNotEmpty)
            Expanded(
              child: _labelValue(
                label2,
                value2,
                isTablet,
                valueColor: valueColor,
              ),
            ),
        ],
      ),
    );
  }

  Widget _singleField(String label, String value, bool isTablet) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: _labelValue(label, value, isTablet),
    );
  }

  Widget _labelValue(
    String label,
    String value,
    bool isTablet, {
    Color? valueColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            color: Colors.black54,
            fontWeight: FontWeight.w400,
          ),
        ),
        SizedBox(height: 1.h), // Reduced spacing
        Text(
          value,
          style: TextStyle(
            fontSize: isTablet ? 7.sp : 12.sp,
            color: valueColor ?? Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
