import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/core/services/toaster_message/toast_service.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/models/addon/addon_model_with_pagination.dart';
import 'package:hms_backoffice/models/room_type/update_room_type_model.dart';
import 'package:hms_backoffice/providers/room_type/update_room_type_provider.dart';
import 'package:hms_backoffice/views/room_type/room_type_ui.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:open_file/open_file.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../models/room_type/room_type_response_models.dart';
import '../../models/tax/tax_model.dart';
import '../../providers/addon/addon_with_pagination_provider.dart';
import '../../providers/amenity/amenity_provider.dart';
import '../../providers/room_type/room_type_provider.dart';
import '../../providers/tax/tax_provider_with_pagination.dart';
import '../../widgets/new_label_fields.dart';

class UpdateRoomType extends StatefulWidget {
  final RoomType roomType;
  const UpdateRoomType({super.key, required this.roomType});

  @override
  State<UpdateRoomType> createState() => _UpdateRoomTypeState();
}

class _UpdateRoomTypeState extends State<UpdateRoomType> {
  final _nameController = TextEditingController();
  final _adultCountController = TextEditingController();
  final _childCountController = TextEditingController();
  final _roomSizeController = TextEditingController();
  final _basePriceController = TextEditingController();
  final _descController = TextEditingController();
  File? _selectedFile;
  String? _selectedFileName;
  List<File> _selectedImages = [];
List<int> _deleteImageIds=[];
  List<String> _selectedTaxes = [];
  List<String> _selectedRoomAmenities = [];
  List<AddOnModel> _selectedAddons = [];
  List<int> _selectedTaxIds = [];
  List<int> _selectedAmenityIds = [];
  List<int> _selectedAddonIds = [];
  bool _isActive = true;

  @override
  void initState() {
    super.initState();

    _nameController.text = widget.roomType.roomTypeName;
    _adultCountController.text = widget.roomType.adultCount.toString();
    _childCountController.text = widget.roomType.childCount.toString();
    _roomSizeController.text = widget.roomType.squareFeet;
    _basePriceController.text = widget.roomType.basePrice.toString();
    _descController.text = widget.roomType.description;
    _isActive = widget.roomType.status;

    _selectedTaxes = widget.roomType.taxes
        .map((t) => '${t.taxName} (${t.taxPercentage}%)')
        .toList();
    _selectedTaxIds = widget.roomType.taxes.map((t) => t.taxId).toList();

    _selectedRoomAmenities = widget.roomType.roomTypeAmenity
        .where((a) => a.amenityStatus)
        .map((a) => a.amenityName)
        .toList();
    _selectedAmenityIds = widget.roomType.roomTypeAmenity
        .where((a) => a.amenityStatus)
        .map((a) => a.amenityId)
        .toList();

    // Pre-select addons
    _selectedAddons = widget.roomType.addon.map((a) {
      return AddOnModel(
        addOnId: a.addOnId,
        addOnName: a.addOnName,
        description: a.description,
        price: a.price,
        branchId: widget.roomType.branchId,
        branchName: '',
        status: false,
        totalPrice: 0,
        tax: [],
        createdDate: '',
        mappedAddons: [],
      );
    }).toList();
    _selectedAddonIds = widget.roomType.addon.map((a) => a.addOnId).toList();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final amenityProvider = Provider.of<AmenityProvider>(
        context,
        listen: false,
      );
      amenityProvider.fetchAmenities(context: context);

      final taxProvider = Provider.of<TaxProvider>(context, listen: false);
      taxProvider.fetchTaxes(context: context);

      final addOnProvider = Provider.of<AddonWithPaginationProvider>(
        context,
        listen: false,
      );
      addOnProvider.fetchAddOns(context: context);
    });
  }

  Future<void> _handleAddImages() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );

    if (result == null) return;

    setState(() {
      _selectedImages.addAll(
        result.files
            .where((file) => file.path != null)
            .map((file) => File(file.path!))
            .toList(),
      );
    });

    ToastService.showSuccess(context, "Images added successfully.");
  }

  Widget _buildAddonCard(AddOnModel addon) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      margin: EdgeInsets.only(bottom: isTablet ? 8.h : 12.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: isTablet ? 8.h : 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFEAECF0)),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  addon.addOnName,
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2D2D2D),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  addon.description ?? "No description available",
                  style: TextStyle(
                    fontSize: isTablet ? 8.sp : 11.sp,
                    color: const Color(0xFF667085),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "₹${addon.price}",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 11.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0FAB76),
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                "per service",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 11.sp,
                  color: const Color(0xFF667085),
                ),
              ),
            ],
          ),
          SizedBox(width: 12.w),
          InkWell(
            onTap: () {
              setState(() {
                _selectedAddons.remove(addon);
                _selectedAddonIds.remove(addon.addOnId);
              });
            },
            borderRadius: BorderRadius.circular(8.r),
            child: Container(
              height: isTablet ? 20.h : 30.h,
              width: isTablet ? 20.w : 30.w,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1F1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Center(
                child: Image.asset(
                  "assets/images/trash.png",
                  height: isTablet ? 12.h : 16.h,
                  width: isTablet ? 12.w : 16.w,
                  color: Colors.red,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  void _removeExistingImage(RoomTypeImage image) {
    setState(() {
      widget.roomType.images.remove(image);
      _deleteImageIds.add(image.imageId);

    });
  }

  void _previewImage(String imageUrl) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(child: Image.network(imageUrl));
      },
    );
  }

  void _saveRoomType() async {
    final updateRoomTypeProvider = Provider.of<UpdateRoomTypeProvider>(context, listen: false,);
    print(widget.roomType.images.map((e) => e.imagePath).toList());

    if (_nameController.text.isEmpty ||
        _adultCountController.text.isEmpty ||
        _basePriceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final roomType = UpdateRoomTypeModel(
      RoomTypeID: widget.roomType.roomTypeId,
      branchId: widget.roomType.branchId,
      roomTypeName: _nameController.text,
      description: _descController.text.isEmpty ? null : _descController.text,
      squareFeet: _roomSizeController.text,
      adultCount: int.tryParse(_adultCountController.text) ?? 0,
      childCount: int.tryParse(_childCountController.text) ?? 0,
      basePrice: double.tryParse(_basePriceController.text) ?? 0.0,
      taxIds: _selectedTaxIds ?? [],
      amenityIds: _selectedAmenityIds,
      addOnIds: _selectedAddonIds,
      RoomImageIdstoDelete: _deleteImageIds,
      status: _isActive,
      images: _selectedImages.isNotEmpty ? _selectedImages : null,
    );

    final success = await updateRoomTypeProvider.updateRoomType(roomType);
    if (success) {
      ToastService.showSuccess(
        context,
        updateRoomTypeProvider.successMessage ?? "Room type updated successfully",);

      final expenseCategoryProvider = Provider.of<RoomTypeWithPaginationProvider>(context, listen: false);
      await expenseCategoryProvider.fetchAllRoomTypes(context: context);

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const RoomTypeManagement()),
            (Route<dynamic> route) => route.isFirst,
      );
    } else {
      ToastService.showError(
        context,
        updateRoomTypeProvider.errorMessage ?? "Failed to update room type",
      );
    }
  }

  void _removeSelectedFile() {
    setState(() {
      _selectedFile = null;
      _selectedFileName = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    const double fieldGap = 8.0;
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        return GestureDetector(
          onTap: (){
            FocusScope.of(context).unfocus();
          },
          child: Scaffold(
            backgroundColor: const Color(0xFFF4F5F4),
            appBar: GradientAppBar(title: "Update Room Type"),
            body: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: isTablet ? 10.h : 18.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Define and categorize rooms based on their type, size, and amenities.",
                      style: TextStyle(
                        fontSize: isTablet ? 8.sp : 12.sp,
                        color: const Color(0xFF4A4A4A),
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: isTablet ? 10.h : 18.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          buildLabelFieldWithIcon(
                            label: "Room TYpe Name",
                            hint: "--Enter Room Name--",
                            controller: _nameController,
                            iconPath: 'assets/images/room.png',
                            isRequired: true,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp("[a-zA-Z ]"),
                              ),
                            ],
                          ),
                          SizedBox(height: fieldGap.h),
                          buildLabelFieldWithIcon(
                            label: "Max Adults",
                            hint: "----Adult Count----",
                            controller: _adultCountController,
                            iconPath: 'assets/images/max-adults.png',
                            isRequired: true,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                          ),
                          SizedBox(height: fieldGap.h),
                          buildLabelFieldWithIcon(
                            label: "Max Children",
                            hint: "--Children Count--",
                            controller: _childCountController,
                            iconPath: 'assets/images/max-adults.png',
                            isRequired: false,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                          ),
                          SizedBox(height: fieldGap.h),
                          buildLabelFieldWithIcon(
                            label: "Room Size (sq. ft.)",
                            hint: "--Enter sq.ft--",
                            controller: _roomSizeController,
                            iconPath: 'assets/images/room_size.png',
                            isRequired: false,
                          ),
                          SizedBox(height: fieldGap.h),
                          buildLabelFieldWithIcon(
                            label: "Base Rate (per night)",
                            hint: "--Enter Price--",
                            controller: _basePriceController,
                            keyboardType: TextInputType.number,
                            iconPath: 'assets/images/base_rate.png',
                            isRequired: true,
                          ),
                          SizedBox(height: fieldGap.h),

                          buildCommonDescriptionField(
                            controller: _descController,
                            label: "Description",
                            hint: "Eg: Includes an additional foldable bed setup with linens.",
                            isRequired: false,
                          ),
                          SizedBox(height: fieldGap.h),

                          Text(
                            "Upload Multiple Images",
                            style: TextStyle(
                              color: Color(0xFF3A3C43),
                              fontWeight: FontWeight.w600,
                              fontSize: isTablet ? 8.sp : 12.sp,
                            ),
                          ),
                          if (widget.roomType.images.isNotEmpty) ...[
                            SizedBox(height: 12.h),
                            Text(
                              "Existing Images:",
                              style: TextStyle(
                                fontSize: isTablet ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF2D2D2D),
                              ),
                            ),
                            SizedBox(height: 8.h),
                            ...widget.roomType.images.asMap().entries.map((
                                entry,
                                ) {
                              return Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(isTablet ? 10.w : 16.w),
                                decoration: BoxDecoration(
                                  color: const Color(0xffF9F9F9),
                                  borderRadius: BorderRadius.circular(5.r),
                                  border: Border.all(
                                    color: const Color(0xffE9E9E9),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 60.w,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4.r),
                                        image: DecorationImage(
                                          image: NetworkImage(
                                            entry.value.imagePath,
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 6.h),
                                    // File info
                                    Tooltip(
                                      message: 'Image ${entry.key + 1}',
                                      child: Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              entry.value.imagePath,
                                              style: TextStyle(
                                                fontSize: isTablet ? 8.sp : 10.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: () =>
                                                _removeExistingImage(entry.value),
                                            child: Image.asset(
                                              'assets/images/trash.png',
                                              width: isTablet ? 8.sp : 16.w,
                                              height: isTablet ? 8.sp : 16.h,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    // Actions
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            _previewImage(
                                              '${BaseUrl.imageUrl}${entry.value.imagePath}',
                                            );
                                          },
                                          child: Text(
                                            "Click to View",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 10.sp,
                                              color: const Color(0xffE85829),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ],
                          SizedBox(height: fieldGap.h),
                          GestureDetector(
                            onTap: _handleAddImages,
                            child: Container(
                              width: double.infinity,
                              height: isTablet ? 30.h : 40.h,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: Color(0xFFEAECF0)),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Image.asset(
                                      "assets/images/add_addtachment.png",
                                      height: isTablet ? 10.h : 15.h,
                                      width: isTablet ? 10.w : 15.w,
                                    ),
                                    SizedBox(width: 5.w),
                                    Text(
                                      "Add Images", // Changed text
                                      style: TextStyle(
                                        color: const Color(0xFF75985E),
                                        fontWeight: FontWeight.w600,
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          if (_selectedImages.isNotEmpty) ...[
                            SizedBox(height: 12.h),
                            Wrap(
                              spacing: 8.w,
                              runSpacing: 8.h,
                              children: _selectedImages.asMap().entries.map((
                                  entry,
                                  ) {
                                final index = entry.key;
                                final file = entry.value;

                                return Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(8.w),
                                  decoration: BoxDecoration(
                                    color: const Color(0xffF9F9F9),
                                    borderRadius: BorderRadius.circular(8.r),
                                    border: Border.all(
                                      color: const Color(0xffE9E9E9),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // File info
                                      Text(
                                        file.path.split('/').last,
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 10.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                      SizedBox(height: 4.h),
                                      // Actions
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          GestureDetector(
                                            onTap: () async {
                                              try {
                                                await OpenFile.open(file.path);
                                              } catch (e) {}
                                            },
                                            child: Text(
                                              "Click to View",
                                              style: TextStyle(
                                                fontSize: isTablet ? 8.sp : 10.sp,
                                                color: const Color(0xffE85829),
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: () => _removeImage(index),
                                            child: Image.asset(
                                              'assets/images/trash.png',
                                              width: isTablet ? 13.w : 16.w,
                                              height: isTablet ? 13.h : 16.h,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                          if (_selectedFile != null) ...[
                            SizedBox(height: 12.h),
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: const Color(0xffF9F9F9),
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: const Color(0xffE9E9E9),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    SizedBox(height: 10.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Room Amenities",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF2D2D2D),
                                ),
                              ),
                              GestureDetector(
                                onTap: _openRoomAmenitiesSheet,
                                child: Container(
                                  width: isTablet ? 14.w : 20.w,
                                  height: isTablet ? 14.h : 20.h,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFD43C3C),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.add,
                                    size: isTablet ? 10 : 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          _selectedRoomAmenities.isEmpty
                              ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "No Room Amenities have been applied",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  color: const Color(0xFF6B6B6B),
                                ),
                              ),
                            ],
                          )
                              : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 10.w,
                                runSpacing: 8.h,
                                children: _selectedRoomAmenities.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final amenityName = entry.value;
                                  return Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10.w,
                                      vertical: isTablet ? 4.h : 6.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFFCEF),
                                      borderRadius:
                                      BorderRadius.circular(8.r),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          amenityName,
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            color: const Color(0xFF2D2D2D,),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        SizedBox(width: 6.w),
                                        GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              if (index < _selectedAmenityIds.length) {
                                                _selectedAmenityIds.removeAt(index);
                                              }
                                              _selectedRoomAmenities.removeAt(index);
                                            });
                                          },
                                          child: CircleAvatar(
                                            radius: isTablet ? 6.r : 8.r,
                                            backgroundColor: Color(
                                              0xFF96894B,
                                            ),
                                            child: Icon(
                                              Icons.close,
                                              size: isTablet
                                                  ? 8
                                                  : 12,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                })
                                    .toList(),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 10.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 14.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Applicable Taxes",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF2D2D2D),
                                ),
                              ),
                              GestureDetector(
                                onTap: _openTaxSheet,
                                child: Container(
                                  width: isTablet ? 14.w : 20.w,
                                  height: isTablet ? 14.h : 20.h,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFD43C3C),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.add,
                                    size: isTablet ? 10 : 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          _selectedTaxes.isEmpty
                              ? Text(
                            "No taxes have been applied",
                            style: TextStyle(
                              fontSize: isTablet ? 8.sp : 12.sp,
                              color: const Color(0xFF6B6B6B),
                            ),
                          )
                              : Wrap(
                            spacing: 10.w,
                            runSpacing: 8.h,
                            children: _selectedTaxes.asMap().entries.map((tax) {
                              final index = tax.key;
                              final taxname = tax.value;
                              return Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: isTablet ? 4.h : 6.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEAF8FA),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      taxname,
                                      style: TextStyle(
                                        fontSize: isTablet ? 8.sp : 12.sp,
                                        color: const Color(0xFF2D2D2D),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          if (index < _selectedTaxIds.length) {
                                            _selectedTaxIds.removeAt(index);
                                          }
                                          _selectedTaxes.removeAt(index);
                                        });
                                      },
                                      child: CircleAvatar(
                                        radius: isTablet ? 6.r : 8.r,
                                        backgroundColor: Color(0xFF4B8C96),
                                        child: Icon(
                                          Icons.close,
                                          size: isTablet ? 8 : 12,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 10.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 16.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header Row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Add On's",
                                style: TextStyle(
                                  fontSize: isTablet ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF2D2D2D),
                                ),
                              ),
                              GestureDetector(
                                onTap: _openAddonSheet,
                                child: Container(
                                  width: isTablet ? 14.w : 20.w,
                                  height: isTablet ? 14.h : 20.h,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFD43C3C), // Red add button
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.add,
                                    size: isTablet ? 10 : 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          _selectedAddons.isEmpty
                              ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: 1.h,
                                ),
                                child: Text(
                                  "No Add-ons have been applied",
                                  style: TextStyle(
                                    fontSize: isTablet ? 8.sp : 12.sp,
                                    color: const Color(0xFF98A2B3),
                                  ),
                                ),
                              ),
                            ],
                          )
                              : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ListView.builder(
                                shrinkWrap: true,
                                physics:
                                const NeverScrollableScrollPhysics(),
                                itemCount: _selectedAddons.length,
                                itemBuilder: (context, index) {
                                  return _buildAddonCard(
                                    _selectedAddons[index],
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    _buildStatusToggleRow(),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: _buildSaveBar(context),
          ),
        );
      },
    );
  }

  Widget _buildStatusToggleRow() {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Row(
      children: [
        Image.asset(
          'assets/images/status.png',
          width: isTablet ? 18.w : 22.w,
          height: isTablet ? 18.h : 22.h,
          fit: BoxFit.contain,
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Status",
                style: TextStyle(
                  fontSize: isTablet ? 8.sp : 13.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Switch(
                    value: _isActive,
                    onChanged: (value) {
                      setState(() {
                        _isActive = value;
                      });
                    },
                    activeTrackColor: const Color(0xFF2563EB),
                    activeColor: const Color(0xFFFFFFFF),
                    inactiveTrackColor: const Color(0xFFFDEAEA),
                    inactiveThumbColor: const Color(0xFFEB5757),
                    trackOutlineColor: MaterialStateProperty.all(
                      Colors.transparent,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSaveBar(BuildContext context) {
    final bool isTablet = ScreenUtil().screenWidth > 600;
    return Consumer<UpdateRoomTypeProvider>(
      builder: (context, updateRoomTypeProvider, child) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 10.h),
              child: updateRoomTypeProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : GestureDetector(
                onTap: _saveRoomType,
                child: Container(
                  height: isTablet ? 30.h : 38.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF75985E),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    "Update Room Type",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: isTablet ? 8.sp : 14.sp,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _openRoomAmenitiesSheet() {
    final Set<int> tempSelectedIds = _selectedAmenityIds.toSet();
    final Set<String> tempSelectedNames = _selectedRoomAmenities.toSet();
    final _searchController = TextEditingController();
    final bool isTablet = ScreenUtil().screenWidth > 600;

    showMaterialModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      expand: false,
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
            ),
            child: Consumer<AmenityProvider>(
              builder: (context, amenityProvider, child) {
                final amenities = amenityProvider.amenities;
                List<dynamic> filteredAmenities = List.from(amenities);
                final isLoading = amenityProvider.isLoading;

                return StatefulBuilder(
                  builder: (context, setSheetState) {
                    void filterAmenities(String query) {
                      setSheetState(() {
                        if (query.isEmpty) {
                          filteredAmenities = List.from(amenities);
                        } else {
                          filteredAmenities = amenities
                              .where((amenity) => amenity.amenityName.toLowerCase().contains(query.toLowerCase()))
                              .toList();
                        }
                      });
                    }

                    final media = MediaQuery.of(context);
                    final available = media.size.height - media.viewInsets.bottom;
                    const double heightFactor = 0.6;
                    final double sheetHeight = (available * heightFactor).clamp(220.h, available);

                    return Padding(
                      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
                      child: SizedBox(
                        height: sheetHeight,
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Container(
                              margin: EdgeInsets.symmetric(vertical: 10.h),
                              width: 45.w,
                              height: 5.h,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(3.r),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Select Room Amenities",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: const Color(0xFF2D2D2D),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => Navigator.pop(context),
                                    child: Icon(
                                      Icons.close,
                                      size: isTablet ? 13.sp : 20,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Divider(height: 1.h, color: Colors.grey.shade200),
                            Padding(
                              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 6.h),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: SizedBox(
                                      height: isTablet ? 30.h : 35.h,
                                      child: TextField(
                                        controller: _searchController,
                                        onChanged: filterAmenities,
                                        decoration: InputDecoration(
                                          hintText: 'Search for amenities...',
                                          hintStyle: TextStyle(
                                            fontSize: isTablet ? 7.sp : 13.sp,
                                            color: Colors.grey.shade500,
                                          ),
                                          prefixIcon: Icon(
                                            Icons.search,
                                            size: isTablet ? 14.w : 20.w,
                                            color: Colors.grey.shade600,
                                          ),
                                          contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 12.w),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(8.r),
                                            borderSide: BorderSide(color: Colors.grey.shade300),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(8.r),
                                            borderSide: BorderSide(color: Colors.grey.shade300),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(8.r),
                                            borderSide: const BorderSide(color: Color(0xFF75985E), width: 1.5),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  GestureDetector(
                                    onTap: () {
                                      bool allSelected = tempSelectedIds.length == amenities.length;
                                      setSheetState(() {
                                        if (allSelected) {
                                          tempSelectedIds.clear();
                                          tempSelectedNames.clear();
                                        } else {
                                          tempSelectedIds.addAll(amenities.map((a) => a.amenityId));
                                          tempSelectedNames.addAll(amenities.map((a) => a.amenityName));
                                        }
                                      });
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: isTablet ? 4.h : 8.h),
                                      decoration: BoxDecoration(
                                        color: tempSelectedIds.length == amenities.length ? const Color(0xFF75985E) : Colors.white,
                                        borderRadius: BorderRadius.circular(5.r),
                                        border: Border.all(
                                          color: tempSelectedIds.length == amenities.length ? const Color(0xFF75985E) : Colors.black,
                                        ),
                                      ),
                                      child: Text(
                                        "Select All",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          fontWeight: FontWeight.w600,
                                          color: tempSelectedIds.length == amenities.length ? Colors.white : Colors.black,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isLoading)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 20.h),
                                child: const CircularProgressIndicator(color: Color(0xFF75985E)),
                              )
                            else
                              Expanded(
                                child: ListView.separated(
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  physics: const ClampingScrollPhysics(),
                                  itemCount: filteredAmenities.length,
                                  separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade200),
                                  itemBuilder: (context, index) {
                                    final amenity = filteredAmenities[index];
                                    final isSelected = tempSelectedIds.contains(amenity.amenityId);
                                    return InkWell(
                                      onTap: () {
                                        setSheetState(() {
                                          if (isSelected) {
                                            tempSelectedIds.remove(amenity.amenityId);
                                            tempSelectedNames.remove(amenity.amenityName);
                                          } else {
                                            tempSelectedIds.add(amenity.amenityId);
                                            tempSelectedNames.add(amenity.amenityName);
                                          }
                                        });
                                      },
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: isTablet ? 8.h : 12.h),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: isTablet ? 14.w : 20.w,
                                              height: isTablet ? 14.h : 20.h,
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(4.r),
                                                border: Border.all(
                                                  color: isSelected ? const Color(0xFF75985E) : const Color(0xFFCBD5E1),
                                                  width: 1.4,
                                                ),
                                                color: isSelected ? const Color(0xFF75985E) : Colors.white,
                                              ),
                                              child: isSelected ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                                            ),
                                            SizedBox(width: 12.w),
                                            Expanded(
                                              child: Text(
                                                amenity.amenityName,
                                                style: TextStyle(
                                                  fontSize: isTablet ? 8.sp : 12.sp,
                                                  color: const Color(0xFF2D2D2D),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            Divider(height: 1.h, color: Colors.grey.shade200),
                            Padding(
                              padding: EdgeInsets.all(16.w),
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedAmenityIds = tempSelectedIds.toList();
                                    _selectedRoomAmenities = tempSelectedNames.toList();
                                  });
                                  Navigator.pop(context);
                                },
                                child: Container(
                                  height: isTablet ? 28.h : 40.h,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF75985E),
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    "Done",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _openTaxSheet() {
    final Set<int> tempSelectedIds = _selectedTaxIds.toSet();
    final Set<String> tempSelectedNames = _selectedTaxes.toSet();
    final _searchController = TextEditingController();
    final bool isTablet = ScreenUtil().screenWidth > 600;

    showMaterialModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      expand: false,
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
            ),
            child: Consumer<TaxProvider>(
              builder: (context, taxProvider, child) {
                final taxes = taxProvider.taxes;
                List<TaxModel> filteredTaxes = List.from(taxes);
                final isLoading = taxProvider.isLoading;

                return StatefulBuilder(
                  builder: (context, setSheetState) {
                    void filterTaxes(String query) {
                      setSheetState(() {
                        if (query.isEmpty) {
                          filteredTaxes = List.from(taxes);
                        } else {
                          filteredTaxes = taxes
                              .where((tax) => tax.taxName.toLowerCase().contains(query.toLowerCase()))
                              .toList();
                        }
                      });
                    }

                    final media = MediaQuery.of(context);
                    final available = media.size.height - media.viewInsets.bottom;
                    const double heightFactor = 0.6;
                    final double sheetHeight = (available * heightFactor).clamp(220.h, available);

                    return Padding(
                      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
                      child: SizedBox(
                        height: sheetHeight,
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Container(
                              margin: EdgeInsets.symmetric(vertical: 10.h),
                              width: 45.w,
                              height: 5.h,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(3.r),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Select Applicable Taxes",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: const Color(0xFF2D2D2D),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => Navigator.pop(context),
                                    child: Icon(
                                      Icons.close,
                                      size: isTablet ? 13.sp : 20,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Divider(height: 1.h, color: Colors.grey.shade200),
                            Padding(
                              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 6.h),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: SizedBox(
                                      height: isTablet ? 30.h : 34.h,
                                      child: TextField(
                                        controller: _searchController,
                                        onChanged: filterTaxes,
                                        decoration: InputDecoration(
                                          hintText: 'Search for taxes...',
                                          hintStyle: TextStyle(
                                            fontSize: isTablet ? 7.sp : 12.sp,
                                            color: Colors.grey.shade500,
                                          ),
                                          prefixIcon: Icon(
                                            Icons.search,
                                            size: isTablet ? 14.w : 18.w,
                                            color: Colors.grey.shade600,
                                          ),
                                          contentPadding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(6.r),
                                            borderSide: BorderSide(color: Colors.grey.shade300),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(6.r),
                                            borderSide: BorderSide(color: Colors.grey.shade300),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(6.r),
                                            borderSide: const BorderSide(color: Color(0xFF75985E), width: 1.5),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  GestureDetector(
                                    onTap: () => setSheetState(() {
                                      bool allSelected = tempSelectedIds.length == taxes.length;
                                      if (allSelected) {
                                        tempSelectedIds.clear();
                                        tempSelectedNames.clear();
                                      } else {
                                        tempSelectedIds.addAll(taxes.map((tax) => tax.taxId));
                                        tempSelectedNames.addAll(taxes.map((tax) => tax.taxName));
                                      }
                                    }),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: isTablet ? 4.h : 8.h),
                                      decoration: BoxDecoration(
                                        color: tempSelectedIds.length == taxes.length ? const Color(0xFF75985E) : Colors.white,
                                        borderRadius: BorderRadius.circular(5.r),
                                        border: Border.all(
                                          color: tempSelectedIds.length == taxes.length ? const Color(0xFF75985E) : Colors.black,
                                        ),
                                      ),
                                      child: Text(
                                        "Select All",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          fontWeight: FontWeight.w600,
                                          color: tempSelectedIds.length == taxes.length ? Colors.white : Colors.black,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isLoading)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 12.h),
                                child: CircularProgressIndicator(
                                  color: const Color(0xFF75985E),
                                  strokeWidth: 2.w,
                                ),
                              )
                            else
                              Expanded(
                                child: ListView.separated(
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  physics: const ClampingScrollPhysics(),
                                  itemCount: filteredTaxes.length,
                                  separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade200),
                                  itemBuilder: (context, index) {
                                    final tax = filteredTaxes[index];
                                    final isSelected = tempSelectedIds.contains(tax.taxId);
                                    return InkWell(
                                      onTap: () {
                                        setSheetState(() {
                                          if (isSelected) {
                                            tempSelectedIds.remove(tax.taxId);
                                            tempSelectedNames.remove(tax.taxName);
                                          } else {
                                            tempSelectedIds.add(tax.taxId);
                                            tempSelectedNames.add(tax.taxName);
                                          }
                                        });
                                      },
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: isTablet ? 8.h : 10.h),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: isTablet ? 14.w : 20.w,
                                              height: isTablet ? 14.h : 20.h,
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(4.r),
                                                border: Border.all(
                                                  color: isSelected ? const Color(0xFF75985E) : const Color(0xFFCBD5E1),
                                                  width: 1.4,
                                                ),
                                                color: isSelected ? const Color(0xFF75985E) : Colors.white,
                                              ),
                                              child: isSelected ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                                            ),
                                            SizedBox(width: 12.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    tax.taxName,
                                                    style: TextStyle(
                                                      fontSize: isTablet ? 8.sp : 12.sp,
                                                      color: const Color(0xFF2D2D2D),
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                  ),
                                                  SizedBox(height: 2.h),
                                                  Text(
                                                    "${tax.percentage}%",
                                                    style: TextStyle(
                                                      fontSize: isTablet ? 8.sp : 11.sp,
                                                      color: const Color(0xFF667085),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            Divider(height: 1.h, color: Colors.grey.shade200),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedTaxIds = tempSelectedIds.toList();
                                    _selectedTaxes = tempSelectedNames.toList();
                                  });
                                  Navigator.pop(context);
                                },
                                child: Container(
                                  height: isTablet ? 28.h : 40.h,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF75985E),
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    "Done",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _openAddonSheet() {
    final Set<int> tempSelectedIds = _selectedAddonIds.toSet();
    final Set<AddOnModel> tempSelectedAddons = _selectedAddons.toSet();
    final _searchController = TextEditingController();
    final bool isTablet = ScreenUtil().screenWidth > 600;

    final addonProvider = Provider.of<AddonWithPaginationProvider>(
      context,
      listen: false,
    );
    final availableAddons = addonProvider.addOns;
    List<AddOnModel> filteredAddons = List.from(availableAddons);

    showMaterialModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      expand: false,
      builder: (ctx) {
        return Consumer<AddonWithPaginationProvider>(
          builder: (context, provider, child) {
            return SafeArea(
              top: false,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(16.r),
                  ),
                ),
                child: StatefulBuilder(
                  builder: (context, setSheetState) {
                    void filterAddons(String query) {
                      setSheetState(() {
                        if (query.isEmpty) {
                          filteredAddons = List.from(availableAddons);
                        } else {
                          filteredAddons = availableAddons
                              .where((addon) => addon.addOnName.toLowerCase().contains(query.toLowerCase()))
                              .toList();
                        }
                      });
                    }

                    final media = MediaQuery.of(context);
                    final available = media.size.height - media.viewInsets.bottom;
                    const double heightFactor = 0.6;
                    final double sheetHeight = (available * heightFactor).clamp(220.h, available);

                    return Padding(
                      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
                      child: SizedBox(
                        height: sheetHeight,
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Container(
                              margin: EdgeInsets.symmetric(vertical: 10.h),
                              width: 45.w,
                              height: 5.h,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(3.r),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 6.h,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Select Add-ons",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: const Color(0xFF2D2D2D),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => Navigator.pop(context),
                                    child: Icon(
                                      Icons.close,
                                      size: isTablet ? 13.sp : 20,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Divider(height: 1.h, color: Colors.grey.shade200),
                            Padding(
                              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 6.h),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: SizedBox(
                                      height: isTablet ? 30.h : 35.h,
                                      child: TextField(
                                        controller: _searchController,
                                        onChanged: filterAddons,
                                        decoration: InputDecoration(
                                          hintText: 'Search for add-ons...',
                                          hintStyle: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            color: Colors.grey.shade500,
                                          ),
                                          prefixIcon: Icon(
                                            Icons.search,
                                            size: isTablet ? 14.w : 20.w,
                                            color: Colors.grey.shade600,
                                          ),
                                          contentPadding: EdgeInsets.symmetric(
                                            vertical: 0,
                                            horizontal: 12.w,
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(8.r),
                                            borderSide: BorderSide(
                                              color: Colors.grey.shade300,
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(8.r),
                                            borderSide: BorderSide(
                                              color: Colors.grey.shade300,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(8.r),
                                            borderSide: const BorderSide(
                                              color: Color(0xFF75985E),
                                              width: 1.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  GestureDetector(
                                    onTap: () => setSheetState(() {
                                      bool allSelected = tempSelectedIds.length == availableAddons.length;
                                      if (allSelected) {
                                        tempSelectedIds.clear();
                                        tempSelectedAddons.clear();
                                      } else {
                                        tempSelectedIds.addAll(availableAddons.map((addon) => addon.addOnId));
                                        tempSelectedAddons.addAll(availableAddons);
                                      }
                                    }),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12.w,
                                        vertical: isTablet ? 4.h : 8.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: tempSelectedIds.length == availableAddons.length ? const Color(0xFF75985E) : Colors.white,
                                        borderRadius: BorderRadius.circular(5.r),
                                        border: Border.all(
                                          color: tempSelectedIds.length == availableAddons.length ? const Color(0xFF75985E) : Colors.black,
                                        ),
                                      ),
                                      child: Text(
                                        "Select All",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          fontWeight: FontWeight.w600,
                                          color: tempSelectedIds.length == availableAddons.length ? Colors.white : Colors.black,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (provider.isLoading)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 20.h),
                                child: const CircularProgressIndicator(
                                  color: Color(0xFF75985E),
                                ),
                              )
                            else
                              Expanded(
                                child: ListView.separated(
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  itemCount: filteredAddons.length,
                                  separatorBuilder: (_, __) => Divider(
                                    height: 1,
                                    color: Colors.grey.shade200,
                                  ),
                                  itemBuilder: (context, index) {
                                    final item = filteredAddons[index];
                                    final isSelected = tempSelectedIds.contains(item.addOnId);
                                    return InkWell(
                                      onTap: () => setSheetState(() {
                                        if (isSelected) {
                                          tempSelectedIds.remove(item.addOnId);
                                          tempSelectedAddons.remove(item);
                                        } else {
                                          tempSelectedIds.add(item.addOnId);
                                          tempSelectedAddons.add(item);
                                        }
                                      }),
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16.w,
                                          vertical: isTablet ? 8.h : 12.h,
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: isTablet ? 16.w : 20.w,
                                              height: isTablet ? 16.h : 20.h,
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(4.r),
                                                border: Border.all(
                                                  color: isSelected ? const Color(0xFF75985E) : const Color(0xFFCBD5E1),
                                                  width: 1.4,
                                                ),
                                                color: isSelected ? const Color(0xFF75985E) : Colors.white,
                                              ),
                                              child: isSelected ? const Icon(
                                                Icons.check,
                                                size: 14,
                                                color: Colors.white,
                                              ) : null,
                                            ),
                                            SizedBox(width: 12.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item.addOnName,
                                                    style: TextStyle(
                                                      fontSize: isTablet ? 8.sp : 12.sp,
                                                      color: const Color(0xFF2D2D2D),
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                  ),
                                                  SizedBox(height: 2.h),
                                                  Text(
                                                    "₹${item.price}",
                                                    style: TextStyle(
                                                      fontSize: isTablet ? 8.sp : 11.sp,
                                                      color: const Color(0xFF0FAB76),
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                  if (item.description != null && item.description!.isNotEmpty)
                                                    Text(
                                                      item.description!,
                                                      style: TextStyle(
                                                        fontSize: isTablet ? 8.sp : 10.sp,
                                                        color: const Color(0xFF667085),
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                      maxLines: 1,
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            Padding(
                              padding: EdgeInsets.all(16.w),
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedAddonIds = tempSelectedIds.toList();
                                    _selectedAddons = tempSelectedAddons.toList();
                                  });
                                  Navigator.pop(context);
                                },
                                child: Container(
                                  height: isTablet ? 28.h : 40.h,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF75985E),
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    "Done",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

}
