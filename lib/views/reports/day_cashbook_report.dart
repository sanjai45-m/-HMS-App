import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/utils/helpers.dart';
import '../../models/reports_model/day_cashbook_model.dart';
import '../../providers/account/account_list_provider.dart';
import '../../providers/reports/cashbook_transaction_report.dart';
import '../../providers/reports/day_cashbook_pdf_provider.dart';
import '../../widgets/custom/gradient_app_bar.dart';

class DayCashBookReport extends StatefulWidget {
  const DayCashBookReport({super.key});

  @override
  State<DayCashBookReport> createState() => _DayCashBookReportState();
}

class _DayCashBookReportState extends State<DayCashBookReport> {
  late DayCashBookPdfProvider _provider;
  late String _fromDate;
  late String _toDate;

  String _selectedDateRange = "Today";
  String? _selectedTransactionType;
  String? _selectedSource;
  int? _selectedAccountId;

  final List<String> _dateRangeOptions = [
    "Today",
    "Yesterday",
    "Last 7 Days",
    "This Month",
    "Last Month",
    "This Year",
    "Custom Date",
  ];

  final List<String> _transactionTypes = ["All", "Credit", "Debit"];

  @override
  void initState() {
    super.initState();
_selectedSource = "All";

    final range = getDateRange(_selectedDateRange);
    _fromDate = range["fromDate"]!;
    _toDate = range["toDate"]!;

    _provider = DayCashBookPdfProvider();

    Future.microtask(() => _refetchPdf());
  }

  Map<String, String> getDateRange(String category) {
    final now = DateTime.now();
    late DateTime start;
    late DateTime end;

    switch (category) {
      case "Today":
        start = DateTime(now.year, now.month, now.day);
        end = start;
        break;
      case "Yesterday":
        final yesterday = now.subtract(const Duration(days: 1));
        start = DateTime(yesterday.year, yesterday.month, yesterday.day);
        end = start;
        break;
      case "Last 7 Days":
        start = now.subtract(const Duration(days: 6));
        end = now;
        break;
      case "This Month":
        start = DateTime(now.year, now.month, 1);
        end = now;
        break;
      case "Last Month":
        final lastMonth = DateTime(now.year, now.month - 1, 1);
        start = lastMonth;
        end = DateTime(lastMonth.year, lastMonth.month + 1, 0);
        break;
      case "This Year":
        start = DateTime(now.year, 1, 1);
        end = now;
        break;
      default:
        start = now;
        end = now;
    }

    String formatDate(DateTime date) =>
        DateFormat("yyyy-MM-dd").format(date);

    return {"fromDate": formatDate(start), "toDate": formatDate(end)};
  }

  Future<void> _onDateRangeChanged(String? value) async {
    if (value == null) return;

    setState(() => _selectedDateRange = value);

    if (value == "Custom Date") {
      final result = await showDateRangeFilterSheet(
        context,
        currentFromDate: _fromDate,
        currentToDate: _toDate,
      );

      if (result == null) return;

      setState(() {
        _fromDate = result["fromDate"]!;
        _toDate = result["toDate"]!;
      });
    } else {
      final range = getDateRange(value);
      setState(() {
        _fromDate = range["fromDate"]!;
        _toDate = range["toDate"]!;
      });
    }

    await _refetchPdf();
  }

  Future<void> _refetchPdf() async {
    final filter = DayCashBookFilter(
      source: _selectedSource == "All"
          ? null
          : _selectedSource == "Cash"
          ? "Cash"
          : null,
      fromDate: _fromDate,
      toDate: _toDate,
      accountId:
        _selectedAccountId,
      transactionType: _selectedTransactionType == "All"
          ? null
          : _selectedTransactionType,
      getAll: true,
    );
print(filter.toJson());
    final request = DayCashBookRequest(
      filter: filter,
      pagination: PaginationRequest(page: 1,    limit: 10000,),
    );

    await _provider.fetchDayCashBookPdf(request);
  }

  String _getFormattedCustomRange() {
    try {
      final from = DateTime.parse(_fromDate);
      final to = DateTime.parse(_toDate);
      return "${DateFormat('MMM d').format(from)} - ${DateFormat('MMM d').format(to)}";
    } catch (_) {
      return "Custom Date";
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AccountsListProvider>();
    final activeAccounts = provider.accounts
        .where((a) => a.status == true)
        .toList();
    final bankNameToId = {
      for (var acc in activeAccounts) acc.bankName!: acc.accountId,
    };

    final filterOptions = [
      "All",
      "Cash",
      // "Bank",
      ...activeAccounts.map((e) => e.bankName),
    ];

    return ChangeNotifierProvider.value(
      value: _provider,
      child: Consumer<DayCashBookPdfProvider>(
        builder: (context, provider, _) {
          return ResponsiveBuilder(
            builder: (context, sizingInfo) {
              final isTablet =
                  sizingInfo.deviceScreenType == DeviceScreenType.tablet;

              return Scaffold(
                backgroundColor: Colors.white,
                appBar: GradientAppBar(title: "Day CashBook Report"),
                body: Column(
                  children: [
                    /// FILTER SECTION
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 16.w : 12.w,
                        vertical: 8.h,
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Day CashBook Report',
                                  style: TextStyle(
                                    fontSize: isTablet ? 9.sp : 14.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (provider.pdfBytes != null)
                                ElevatedButton.icon(
                                  onPressed: () async {
                                    final tempDir =
                                    await getTemporaryDirectory();
                                    final tempFile = File(
                                      "${tempDir.path}/Day_CashBook_Report_${DateTime.now().millisecondsSinceEpoch}.pdf",
                                    );
                                    await tempFile
                                        .writeAsBytes(
                                      provider
                                          .pdfBytes!,
                                    );
                                    await Share.shareXFiles(
                                      [
                                        XFile(
                                          tempFile
                                              .path,
                                        ),
                                      ],
                                      text:
                                      'AccountBook Transaction Report',
                                    );
                                  },
                                  icon: Icon(
                                    Icons.share,
                                    color:
                                    Colors.white,
                                    size: isTablet
                                        ? 10.sp
                                        : 16.sp,
                                  ),
                                  label: Text(
                                    "Share",
                                    style: TextStyle(
                                      color: Colors
                                          .white,
                                      fontSize:
                                      isTablet
                                          ? 9.sp
                                          : 12.sp,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    elevation: 0,
                                    backgroundColor:
                                    const Color(
                                      0xff75985E,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(
                                        6,
                                      ),
                                    ),
                                    padding:
                                    EdgeInsets.symmetric(
                                      horizontal:
                                      20.w,
                                      vertical:
                                      isTablet
                                          ? 3.h
                                          : 6.h,
                                    ),
                                  ),
                                ),
                                // IconButton(
                                //   icon: const Icon(Icons.share),
                                //   color: const Color(0xff75985E),
                                //   onPressed: () async {
                                //     final dir = await getTemporaryDirectory();
                                //     final file = File(
                                //       "${dir.path}/Day_CashBook_Report_${DateTime.now().millisecondsSinceEpoch}.pdf",
                                //     );
                                //     await file.writeAsBytes(provider.pdfBytes!);
                                //     await Share.shareXFiles([XFile(file.path)]);
                                //   },
                                // ),
                            ],
                          ),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              CustomDropdown(
                                label: 'Date Range',
                                value: _selectedDateRange,
                                items: _dateRangeOptions,
                                customLabel: _selectedDateRange == "Custom Date"
                                    ? _getFormattedCustomRange()
                                    : null,
                                onChanged: _onDateRangeChanged,
                                isRequired: false,
                              ),

                              SizedBox(width: 8.h),

                              CustomDropdown(
                                label: 'Payment Type',
                                value: _selectedTransactionType ?? "All",
                                items: _transactionTypes,
                                onChanged: (value) {
                                  setState(() {
                                    _selectedTransactionType = value;
                                  });
                                  _refetchPdf();
                                },
                                isRequired: false,
                              ),
                              // SizedBox(width: 8.h),
                              // CustomDropdown(
                              //   label: 'Source',
                              //   value: _selectedSource,
                              //   items: filterOptions,
                              //   onChanged: (value) {
                              //     setState(() {
                              //       _selectedSource = value;
                              //
                              //       if (value != null && value != 'All' && value != 'Cash')  {
                              //         _selectedAccountId = bankNameToId[value];
                              //       } else {
                              //         _selectedAccountId = null;
                              //       }
                              //     });
                              //     _refetchPdf();
                              //   },
                              //   isRequired: false,
                              // ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    /// PDF VIEWER
                    Expanded(
                      child: provider.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : provider.errorMessage != null
                          ? Center(
                              child: Text(
                                provider.errorMessage!,
                                style: const TextStyle(color: Colors.red),
                              ),
                            )
                          : provider.pdfBytes != null
                          ? PDFView(
                              pdfData: provider.pdfBytes!,
                              fitPolicy: FitPolicy.BOTH,
                            )
                          : const Center(child: Text("No Data Available")),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class CustomDropdown extends StatelessWidget {
  final String label;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final String? customLabel;
  final bool isRequired;

  const CustomDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.customLabel,
    this.isRequired = true,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ScreenUtil().screenWidth > 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTablet ? 8.sp : 12.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 4.h),
        Container(
          height: isTablet ? 24.h : 30.h,
          width: isTablet ? 80.w : 100.w,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            dropdownColor: Colors.white,
            style: TextStyle(
              fontSize: isTablet ? 8.sp : 12.sp,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
            underline: const SizedBox(),
            items: items.map((item) {
              final text = item == "Custom Date" && customLabel != null
                  ? customLabel!
                  : item;
              return DropdownMenuItem(value: item, child: Text(text));
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
