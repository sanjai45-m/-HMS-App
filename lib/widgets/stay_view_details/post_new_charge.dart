import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/models/stay_view/stay_view_model.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../core/services/toaster_message/toast_service.dart';
import '../../models/service/service_model.dart';
import '../../providers/charge/charge_provider.dart';
import '../../providers/service/service_provider.dart';
import '../../providers/stay_view/stay_view_provider.dart';
import '../../views/stay_view/stay_view_ui.dart';

class PostNewCharge extends StatefulWidget {
  final RoomBookingDetail room;
  const PostNewCharge({super.key, required this.room});

  @override
  State<PostNewCharge> createState() => _PostNewChargeState();
}

class _PostNewChargeState extends State<PostNewCharge> {
  late TextEditingController _adultController;
  late TextEditingController _childController;
  late TextEditingController _roomRateController;
  ServiceModel? _selectedService; // Changed from _selectedAsset to ServiceModel
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  @override
  // ignore: must_call_super
  void initState() {
    super.initState();

    // Fetch services when the dialog opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchServices();
    });

    _quantityController.addListener(_updateAmount);
    // _amountController.addListener(_updateAmount);
  }
  bool isLoading=false;

  void _updateAmount() {
    _onServiceSelected(_selectedService);
  }

  void _fetchServices() {
    final serviceProvider = Provider.of<ServiceProvider>(
      context,
      listen: false,
    );
    if (serviceProvider.services.isEmpty) {
      serviceProvider.getAllServices();
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _quantityController.removeListener(_updateAmount);
    _amountController.dispose();
    super.dispose();
  }

  void _submitHousekeeping() async {
    if (_selectedService == null) {
      ToastService.showError(context, 'Please select a service');

      return;
    }

    if (_quantityController.text.isEmpty) {
      ToastService.showError(context, 'Please enter quantity');

      return;
    }

    final quantity = int.tryParse(_quantityController.text) ?? 1;

    if (quantity <= 0) {
      ToastService.showError(context, 'Please enter a valid quantity');

      return;
    }

    final chargeProvider = Provider.of<ChargeProvider>(context, listen: false);

    chargeProvider.resetMessages();

    try {
      setState(() {
        isLoading=true;
      });
      final success = await chargeProvider.postNewCharge(
        service: _selectedService!,
        reservation: widget.room,
        quantity: quantity,
      );

      if (success) {
        ToastService.showSuccess(
          context,
          chargeProvider.successMessage ?? 'Charge posted successfully',
        );
        final stayViewProvider = Provider.of<StayViewProvider>(
          context,
          listen: false,
        );
        await stayViewProvider.fetchStayView();
        Navigator.of(context).pop();
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const StayViewScreen()),
          (Route<dynamic> route) => route.isFirst,
        );
      } else {
        ToastService.showError(
          context,
          chargeProvider.errorMessage ?? 'Failed to post charge',
        );
      }
    } catch (e) {
      ToastService.showError(context, 'An error occurred: $e');
    }
    finally{
      isLoading=false;
    }
  }

  void _onServiceSelected(ServiceModel? service) {
    setState(() {
      _selectedService = service;
      if (service != null) {
        final quantity = int.tryParse(_quantityController.text) ?? 1;

        final totalAmount = service.serviceCost * quantity;

        _amountController.text = totalAmount.toStringAsFixed(2);
      } else if (_quantityController.text.isNotEmpty) {
        _amountController.text = '0.00';
      } else {
        _amountController.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        double width = sizingInfo.screenSize.width;
        double padding = width * 0.04;
        double titleSize = width * 0.04;
        double fontSize = isTablet ? 8.sp : 12.sp;

        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 15),
          titlePadding: const EdgeInsets.fromLTRB(10, 20, 10, 0),
          title: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/post_new_charge.png',
                          width: isTablet ? 18.h : 25.h,
                          height: isTablet ? 18.h : 25.h,
                        ),
                        const SizedBox(width: 8),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Post New Charge",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: fontSize,
                              ),
                            ),
                            Text(
                              "Add a charge to the guest's bill",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF4B5563),
                                fontSize: isTablet ? 8.sp : 10.sp,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(width: 5.w),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFDFE1EA)),
                        borderRadius: BorderRadius.circular(5.r),
                      ),
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        customBorder: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5.r),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.all(4.0),
                          child: Icon(
                            Icons.close,
                            color: Colors.black54,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Divider(height: 1, color: Color(0xFFE9E9E9)),
            ],
          ),
          content: Consumer<ServiceProvider>(
            builder: (context, serviceProvider, child) {
              if (serviceProvider.isLoading) {
                return SizedBox(
                  width: 380,
                  height: 200,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 20),
                        Text('Loading services...'),
                      ],
                    ),
                  ),
                );
              }

              // if (serviceProvider.errorMessage != null) {
              //   return SizedBox(
              //     width: 380,
              //     height: 200,
              //     child: Center(
              //       child: Column(
              //         mainAxisAlignment: MainAxisAlignment.center,
              //         children: [
              //           Icon(Icons.error, color: Colors.red, size: 40),
              //           SizedBox(height: 10),
              //           Text(
              //             'Error loading services',
              //             style: TextStyle(color: Colors.red),
              //           ),
              //           SizedBox(height: 10),
              //           Text(
              //             serviceProvider.errorMessage!,
              //             textAlign: TextAlign.center,
              //             style: TextStyle(fontSize: 12),
              //           ),
              //           SizedBox(height: 20),
              //           ElevatedButton(
              //             onPressed: _fetchServices,
              //             child: Text('Retry'),
              //           ),
              //         ],
              //       ),
              //     ),
              //   );
              // }

              return SizedBox(
                width: 380,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Service",
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: fontSize,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _buildServiceDropdown(fontSize, context, serviceProvider),

                      const SizedBox(height: 13),
                      Text(
                        "Quantity",
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: fontSize,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _quantityController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d{0,2}'),
                          ),
                        ],
                        decoration: InputDecoration(
                          hintText: '01',
                          hintStyle: TextStyle(color: Colors.grey[500]),
                          filled: true,
                          fillColor: const Color(0xFFF5F5F5),
                          border: OutlineInputBorder(
                            borderSide: BorderSide.none,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                        style: TextStyle(fontSize: fontSize),
                      ),

                      const SizedBox(height: 13),
                      Text(
                        "Amount",
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: fontSize,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _amountController,
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        readOnly: true,
                        decoration: InputDecoration(
                          hintText: '29000',
                          hintStyle: TextStyle(color: Colors.grey[500]),
                          filled: true,
                          fillColor: const Color(0xFFF5F5F5),
                          border: OutlineInputBorder(
                            borderSide: BorderSide.none,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                        style: TextStyle(fontSize: fontSize,color: Colors.grey[500]),
                      ),

                      // Display selected service details
                      if (_selectedService != null) ...[
                        const SizedBox(height: 13),
                        _buildServiceDetails(fontSize),
                      ],

                      const SizedBox(height: 13),
                    ],
                  ),
                ),
              );
            },
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          actions: [
            Consumer2<ServiceProvider, ChargeProvider>(
              builder: (context, serviceProvider, chargeProvider, child) {
                if (serviceProvider.isLoading || chargeProvider.isLoading||isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                return Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.black,
                        backgroundColor: const Color(0xFFE5E5E5),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Text(
                        "Cancel",
                        style: TextStyle(fontSize: fontSize),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _submitHousekeeping,
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: Color(0xFF75985E),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Text(
                        "Confirm",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: fontSize,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildServiceDropdown(
    double fontSize,
    BuildContext context,
    ServiceProvider serviceProvider,
  ) {
    final services = serviceProvider.filteredServices;
    final bool isEmpty = services.isEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonFormField<ServiceModel>(
        value: _selectedService,
        // Remove 'const' here to allow dynamic hintText
        decoration: InputDecoration(
          // Check if list is empty and change text
          hintText: isEmpty ? 'No Service' : 'Select service...',
          border: InputBorder.none,
        ),
        menuMaxHeight: 200,
        dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(8),
        style: TextStyle(color: Colors.grey[800], fontSize: fontSize),
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: Colors.black54,
        ),
        elevation: 2,
        onChanged: isEmpty ? null : _onServiceSelected,
        items: services.map((ServiceModel service) {
          return DropdownMenuItem<ServiceModel>(
            value: service,
            child: Text(
              service.serviceName,
              style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildServiceDetails(double fontSize) {
    if (_selectedService == null) return const SizedBox.shrink();

    final service = _selectedService!;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE9ECEF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Service Details',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: fontSize,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          _buildDetailRow('Category', service.serviceCategoryName, fontSize),
          _buildDetailRow(
            'Cost',
            '\₹${service.serviceCost.toStringAsFixed(2)}',
            fontSize,
          ),
          if (service.tax.isNotEmpty)
            _buildDetailRow('Tax', service.taxInfo, fontSize),
          if (service.description.isNotEmpty)
            _buildDetailRow('Description', service.description, fontSize),
          _buildDetailRow(
            'Free Service',
            service.isFreeService ? 'Yes' : 'No',
            fontSize,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, double fontSize) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: fontSize - 1,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(fontSize: fontSize - 1, color: Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }
}
