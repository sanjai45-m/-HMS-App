import 'dart:io';
import 'package:camera/camera.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/services/toaster_message/toast_service.dart';
import '../../../providers/booking/get_booking_invoice_provider.dart';
import '../../../widgets/dashboard/dashboard_card.dart';
import '../../../widgets/custom/gradient_app_bar.dart';
import 'dart:typed_data';
import 'package:printing/printing.dart';

class BookingInvoiceScreen extends StatefulWidget {
  final int bookingRoomMapId;

  const BookingInvoiceScreen({super.key, required this.bookingRoomMapId});

  @override
  State<BookingInvoiceScreen> createState() => _BookingInvoiceScreenState();
}

class _BookingInvoiceScreenState extends State<BookingInvoiceScreen> {
  late GetBookingInvoiceProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = GetBookingInvoiceProvider();
    Future.microtask(() async {
      await _provider.fetchBookingInvoice(widget.bookingRoomMapId);
    });
  }

  Future<int?> _getSdkInt() async {
    try {
      final info = await DeviceInfoPlugin().androidInfo;
      return info.version.sdkInt;
    } catch (_) {
      return null;
    }
  }

  Future<void> _downloadInvoice(Uint8List bytes) async {
    const docsChannel = MethodChannel('app.channel.documents');
    final fileName = 'Booking_Invoice_${widget.bookingRoomMapId}.pdf';
    if (Platform.isAndroid) {
      final sdkInt = await _getSdkInt() ?? 0;
      if (sdkInt < 29) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          if (!mounted) return;
          ToastService.showError(context, 'Storage permission denied');
          return;
        }
      }
      try {
        final result = await docsChannel.invokeMethod('saveFileToDownloads', {
          'fileName': fileName,
          'bytes': bytes,
        });
        if (!mounted) return;
        if (result is String && result.isNotEmpty) {
          ToastService.showSuccess(context, 'Saved to your files');
        } else {
          ToastService.showError(context, 'Failed to save file');
        }
      } on PlatformException catch (e) {
        if (!mounted) return;
        ToastService.showError(context, 'Save failed: ${e.code} ${e.message}');
      }
    } else if (Platform.isIOS) {
      try {
        final dir = await getApplicationDocumentsDirectory();
        final filePath =
            '${dir.path}/Booking_Invoice_${widget.bookingRoomMapId}.pdf';
        final file = File(filePath);
        await file.writeAsBytes(bytes);

        if (!mounted) return;
        ToastService.showSuccess(context, "Invoice saved to app documents");
      } catch (e) {
        if (!mounted) return;
        ToastService.showError(context, "Failed to save file");
      }
    }
  }

  Future<void> _printInvoice(Uint8List bytes) async {
    await Printing.layoutPdf(onLayout: (format) async => bytes);
  }

  Future<void> _shareInvoice(Uint8List bytes) async {
    final tempDir = await getTemporaryDirectory();
    final tempFile = File(
      '${tempDir.path}/Booking_Invoice_${widget.bookingRoomMapId}.pdf',
    );
    await tempFile.writeAsBytes(bytes);
    await Share.shareXFiles([XFile(tempFile.path)], text: 'Booking Invoice');
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Consumer<GetBookingInvoiceProvider>(
        builder: (context, provider, child) {
          return ResponsiveBuilder(
            builder: (context, sizingInfo) {
              final isTablet =
                  sizingInfo.deviceScreenType == DeviceScreenType.tablet;

              return GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: Scaffold(
                  backgroundColor: const Color(0xffF9F9F9),
                  appBar: const GradientAppBar(
                    title: "Booking Invoice",
                    showHelper: false,
                  ),
                  body: SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Color(0xffF9F9F9),
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(12.0),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xffF9F9F9),
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(12.0),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(3.r),
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Padding(
                                                padding: EdgeInsets.fromLTRB(
                                                  24.w,
                                                  10.h,
                                                  16.w,
                                                  8.h,
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      'Booking Invoice',
                                                      style: TextStyle(
                                                        color: Colors.black,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: isTablet
                                                            ? 8.sp
                                                            : 14.sp,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              if (provider.pdfBytes != null)
                                                Padding(
                                                  padding: EdgeInsets.fromLTRB(
                                                    20.w,
                                                    0,
                                                    16.w,
                                                    10.h,
                                                  ),
                                                  child: Align(
                                                    alignment:
                                                        Alignment.centerRight,
                                                    child: Wrap(
                                                      spacing: 8.w,
                                                      runSpacing: 4.h,
                                                      alignment:
                                                          WrapAlignment.end,
                                                      children: [
                                                        ElevatedButton.icon(
                                                          onPressed: () async {
                                                            await _downloadInvoice(
                                                              provider
                                                                  .pdfBytes!,
                                                            );
                                                          },
                                                          icon: Icon(
                                                            Icons.download,
                                                            color: Colors.white,
                                                            size: isTablet
                                                                ? 10.sp
                                                                : 16.sp,
                                                          ),
                                                          label: Text(
                                                            "Download",
                                                            style: TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontSize: isTablet
                                                                  ? 8.sp
                                                                  : 12.sp,
                                                            ),
                                                          ),
                                                          style: ElevatedButton.styleFrom(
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
                                                                      6.w,
                                                                  vertical:
                                                                      isTablet
                                                                      ? 3.h
                                                                      : 4.h,
                                                                ),
                                                            minimumSize: Size(
                                                              isTablet
                                                                  ? 50.w
                                                                  : 80.w,
                                                              isTablet
                                                                  ? 24.h
                                                                  : 28.h,
                                                            ),
                                                          ),
                                                        ),
                                                        ElevatedButton.icon(
                                                          onPressed: () async {
                                                            await _shareInvoice(
                                                              provider
                                                                  .pdfBytes!,
                                                            );
                                                          },
                                                          icon: Icon(
                                                            Icons.share,
                                                            color: Colors.white,
                                                            size: isTablet
                                                                ? 10.sp
                                                                : 16.sp,
                                                          ),
                                                          label: Text(
                                                            "Share",
                                                            style: TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontSize: isTablet
                                                                  ? 8.sp
                                                                  : 12.sp,
                                                            ),
                                                          ),
                                                          style: ElevatedButton.styleFrom(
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
                                                                      6.w,
                                                                  vertical:
                                                                      isTablet
                                                                      ? 3.h
                                                                      : 6.h,
                                                                ),
                                                            minimumSize: Size(
                                                              isTablet
                                                                  ? 50.w
                                                                  : 80.w,
                                                              isTablet
                                                                  ? 24.h
                                                                  : 28.h,
                                                            ),
                                                          ),
                                                        ),
                                                        ElevatedButton.icon(
                                                          onPressed: () async {
                                                            await _printInvoice(
                                                              provider
                                                                  .pdfBytes!,
                                                            );
                                                          },
                                                          icon: Icon(
                                                            Icons.print,
                                                            color: Colors.white,
                                                            size: isTablet
                                                                ? 10.sp
                                                                : 16.sp,
                                                          ),
                                                          label: Text(
                                                            "Print",
                                                            style: TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontSize: isTablet
                                                                  ? 8.sp
                                                                  : 12.sp,
                                                            ),
                                                          ),
                                                          style: ElevatedButton.styleFrom(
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
                                                                      8.w,
                                                                  vertical:
                                                                      isTablet
                                                                      ? 3.h
                                                                      : 6.h,
                                                                ),
                                                            minimumSize: Size(
                                                              isTablet
                                                                  ? 50.w
                                                                  : 80.w,
                                                              isTablet
                                                                  ? 24.h
                                                                  : 28.h,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: Padding(
                                            padding: EdgeInsets.only(
                                              bottom: 22.h,
                                              top: 22.h,
                                            ),
                                            child: provider.isLoading
                                                ? const Center(
                                                    child:
                                                        CircularProgressIndicator(
                                                          color: Color(
                                                            0xff75985E,
                                                          ),
                                                        ),
                                                  )
                                                : provider.errorMessage != null
                                                ? Center(
                                                    child: Text(
                                                      provider.errorMessage!,
                                                      style: const TextStyle(
                                                        color: Colors.red,
                                                      ),
                                                    ),
                                                  )
                                                : provider.pdfBytes != null
                                                ? PDFView(
                                                    pdfData: provider.pdfBytes!,
                                                    backgroundColor:
                                                        Colors.transparent,
                                                    fitPolicy: FitPolicy.BOTH,
                                                    autoSpacing: false,
                                                    pageFling: true,
                                                    enableSwipe: true,
                                                  )
                                                : buildEmptyState(
                                                    title: "No Invoice",
                                                    description:
                                                        'No invoice could be loaded for this booking. Please try again later.',
                                                    imagePath:
                                                        "assets/images/noraw.png",
                                                  ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
