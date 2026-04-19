import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hms_backoffice/models/addon/addon_model_with_pagination.dart';
import 'package:hms_backoffice/widgets/custom/gradient_app_bar.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:open_file/open_file.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:responsive_builder/responsive_builder.dart';
import '../../models/room_type/create_room_type_model.dart';
import '../../models/tax/tax_model.dart';
import '../../providers/addon/addon_with_pagination_provider.dart';
import '../../providers/amenity/amenity_provider.dart';
import '../../providers/branch/selected_branch_provider.dart';
import '../../providers/room_type/create_room_type_provider.dart';
import '../../providers/room_type/room_type_provider.dart';
import '../../providers/tax/tax_provider_with_pagination.dart';
import '../../widgets/new_label_fields.dart';

class CreateRoomType extends StatefulWidget {
  const CreateRoomType({super.key});

  @override
  State<CreateRoomType> createState() => _CreateRoomTypeState();
}

class _CreateRoomTypeState extends State<CreateRoomType> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _adultCountController = TextEditingController();
  final _childCountController = TextEditingController();
  final _roomSizeController = TextEditingController();
  final _basePriceController = TextEditingController();
  final _descController = TextEditingController();
  File? _selectedFile;
  String? _selectedFileName;
  List<File> _selectedImages = [];

  // selected taxes
  List<String> _selectedTaxes = [];
  List<String> _selectedRoomAmenities = [];
  List<AddOnModel> _selectedAddons = [];
  List<int> _selectedTaxIds = [];
  List<int> _selectedAmenityIds = [];
  List<int> _selectedAddonIds = [];
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final amenityProvider = Provider.of<AmenityProvider>(context, listen: false,);
      amenityProvider.fetchAmenities(context: context);

      final taxProvider = Provider.of<TaxProvider>(context, listen: false);
      taxProvider.fetchTaxes();

      final addOnProvider = Provider.of<AddonWithPaginationProvider>(context, listen: false,);
      addOnProvider.fetchAddOns(context: context);
    });
  }

  Widget _buildImagePreview() {
    bool isTablet = ScreenUtil().screenWidth > 600;
    if (_selectedImages.isEmpty) {
      return Container();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 12.h),
        Text(
          "Selected Images:",
          style: TextStyle(
            fontSize: isTablet ? 8.sp :12.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF2D2D2D),
          ),
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: _selectedImages.asMap().entries.map((entry) {
            final index = entry.key;
            final file = entry.value;
            return Stack(
              children: [
                Container(
                  width: isTablet ? 60.w : 80.w,
                  height: isTablet ? 60.h : 80.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: const Color(0xFFEAECF0)),
                  ),
                  child: Image.file(
                    file,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[200],
                        child: const Icon(Icons.error),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () => _removeImage(index),
                    child: Container(
                      width: isTablet ? 14.w : 20.w,
                      height: isTablet ? 14.h : 20.h,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child:  Icon(
                        Icons.close,
                        size: isTablet ? 8 : 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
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

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Images added successfully.'),
        backgroundColor: Color(0xFF1FA155),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Widget _buildAddonCard(AddOnModel addon) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Container(
      margin: EdgeInsets.only(bottom: isTablet ? 8.h : 12.h),
      padding: EdgeInsets.symmetric(
        horizontal: 12.w,
        vertical: isTablet ? 8.h : 12.h,
      ),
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
                    fontSize: isTablet ? 7.sp : 11.sp,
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
                  fontSize: isTablet ? 7.sp : 11.sp,
                  color: const Color(0xFF667085),
                ),
              ),
            ],
          ),
          SizedBox(width: 12.w),
          // Right side: Delete Button
          InkWell(
            onTap: () {
              setState(() {
                _selectedAddons.remove(addon);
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

  Future<void> _handleAddReceipt() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowMultiple: false,
      allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
    );

    if (result == null) return;

    final file = result.files.single;
    if (file.path == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selected file path is not available.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    setState(() {
      _selectedFile = File(file.path!);
      _selectedFileName = file.name;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Attachment added.'),
        backgroundColor: Color(0xFF1FA155),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }


  void _saveRoomType() async {
    final createRoomTypeProvider = Provider.of<CreateRoomTypeProvider>(context, listen: false,);
    final selectedBranchProvider = Provider.of<SelectedBranchProvider>(context, listen: false,);

    if (!selectedBranchProvider.hasSelectedBranch) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a branch first.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final selectedBranchId = selectedBranchProvider.selectedBranchId;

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

    final int? parsedBranchId = int.tryParse(selectedBranchId ?? '');

    if (parsedBranchId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid branch selected.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final roomType = CreateRoomTypeModel(
      branchId: parsedBranchId,
      roomTypeName: _nameController.text,
      description: _descController.text.isEmpty ? null : _descController.text,
      squareFeet: _roomSizeController.text,
      adultCount: int.tryParse(_adultCountController.text) ?? 0,
      childCount: int.tryParse(_childCountController.text) ?? 0,
      basePrice: double.tryParse(_basePriceController.text) ?? 0.0,
      taxIds: _selectedTaxIds,
      amenityIds: _selectedAmenityIds,
      addOnIds: _selectedAddonIds,
      images: _selectedImages.isNotEmpty ? _selectedImages : null,
    );

    final success = await createRoomTypeProvider.createRoomType(roomType);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(createRoomTypeProvider.successMessage ?? "Room type created successfully",),
          backgroundColor: const Color(0xFF75985E),
        ),
      );
      final itemListProvider = Provider.of<RoomTypeWithPaginationProvider>(context, listen: false,);
      await itemListProvider.fetchAllRoomTypes();
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(createRoomTypeProvider.errorMessage ?? "Failed to create room type",),
          backgroundColor: Colors.red,
        ),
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
    final isTablet = ScreenUtil().screenWidth > 600;
    const double fieldGap = 8.0;
    return ResponsiveBuilder(
      builder: (context, sizingInfo) {
        return GestureDetector(
          onTap: (){
            FocusScope.of(context).unfocus();
          },
          child: Scaffold(
            backgroundColor: const Color(0xFFF4F5F4),
            appBar: GradientAppBar(title: "Add Room Type"),
            body: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                    horizontal: 18.w, vertical: isTablet ? 10.h : 18.h),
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
                    SizedBox(height: isTablet ? 10.h : 16.h),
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
                            label: "Room Type Name",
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
                            label: "Room Size(sq. ft.)",
                            hint: "--Enter sq.ft--",
                            controller: _roomSizeController,
                            iconPath: 'assets/images/room_size.png',
                            isRequired: false,
                          ),
                          SizedBox(height: fieldGap.h),
                          buildLabelFieldWithIcon(
                            label: "Base Rate(per night)",
                            hint: "--Enter Price--",
                            controller: _basePriceController,
                            keyboardType: TextInputType.number,
                            iconPath: 'assets/images/base_rate.png',
                            isRequired: true,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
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

                          SizedBox(height: fieldGap.h),
                          GestureDetector(
                            onTap: _handleAddImages,
                            child: Container(
                              width: double.infinity,
                              height: isTablet ? 30.h : 36.h,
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
                                      height: isTablet ? 12.h : 15.h,
                                      width: isTablet ? 12.w : 15.w,
                                    ),
                                    SizedBox(width: 5.w),
                                    Text(
                                      "Add Images",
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
                          _buildImagePreview(),
                          if (_selectedFile != null) ...[
                            SizedBox(height: 12.h),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 1.w),
                              child: Container(
                                padding: EdgeInsets.all(12.w),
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
                                    Row(
                                      children: [
                                        Image.asset(
                                          'assets/images/file.png',
                                          width: isTablet ? 18.w : 24.w,
                                          height: isTablet ? 18.h : 24.h,
                                        ),
                                        SizedBox(width: 12.w),
                                        Expanded(
                                          child: Text(
                                            _selectedFileName ?? "Selected File",
                                            style: TextStyle(
                                              fontSize: isTablet ? 8.sp : 13.sp,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: _removeSelectedFile,
                                          child: Image.asset(
                                            'assets/images/trash.png',
                                            width: isTablet ? 18.w : 24.w,
                                            height: isTablet ? 18.h : 24.h,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 4.h),
                                    Padding(
                                      padding: EdgeInsets.only(left: 36.w),
                                      child: GestureDetector(
                                        onTap: () async {
                                          try {
                                            await OpenFile.open(
                                              _selectedFile!.path,
                                            );
                                          } catch (e) {
                                            ScaffoldMessenger.of(context,).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  "Could not open the file.",
                                                ),
                                                backgroundColor: Colors.red,
                                              ),
                                            );
                                          }
                                        },
                                        child: Text(
                                          "Click to view",
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            color: const Color(0xffE85829),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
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
                        vertical: isTablet ? 10.h : 14.h,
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
                                  width: isTablet ? 16.w : 20.w,
                                  height: isTablet ? 16.h : 20.h,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFD43C3C),
                                    shape: BoxShape.circle,
                                  ),
                                  child:  Icon(
                                    Icons.add,
                                    size: isTablet ? 12 : 12,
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
                                                borderRadius: BorderRadius.circular(8.r),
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
                                                        if (index < _selectedAmenityIds.length) {_selectedAmenityIds.removeAt(index);}
                                                        _selectedRoomAmenities.removeAt(index);
                                                      });
                                                    },
                                                    child: CircleAvatar(
                                                      radius: isTablet ? 6.r : 8.r,
                                                      backgroundColor: Color(0xFF96894B,),
                                                      child:  Icon(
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
                        ],
                      ),
                    ),

                    SizedBox(height: 10.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: isTablet ? 10.h : 14.h,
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
                                  width: isTablet ? 16.w : 20.w,
                                  height: isTablet ? 16.h : 20.h,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFD43C3C),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.add,
                                    size: isTablet ? 12 : 12,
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
                                              fontSize: isTablet ? 7.sp : 12.sp,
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
                        vertical: isTablet ? 10.h : 16.h,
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
                                  width: isTablet ? 16.w : 20.w,
                                  height: isTablet ? 16.h : 20.h,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFD43C3C),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.add,
                                    size: isTablet ? 12 : 12,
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

  Widget _buildSaveBar(BuildContext context) {
    bool isTablet = ScreenUtil().screenWidth > 600;
    return Consumer<CreateRoomTypeProvider>(
      builder: (context, createRoomTypeProvider, child) {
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
              child: createRoomTypeProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : GestureDetector(
                      onTap: _saveRoomType,
                      child: Container(
                        height:isTablet ? 30.h : 38.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFF75985E),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "Save Room Type",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: isTablet ? 8.sp :14.sp,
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
                final amenities = amenityProvider.amenities
                    .where((amenity) => amenity.status)
                    .toList();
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
                              .where((amenity) => amenity.amenityName
                              .toLowerCase()
                              .contains(query.toLowerCase()))
                              .toList();
                        }
                      });
                    }

                    final media = MediaQuery.of(context);
                    bool isTablet = ScreenUtil().screenWidth > 600;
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
                                    "Select Room Amenities",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: isTablet ? 8.sp : 12.sp,
                                      color: const Color(0xFF2D2D2D),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => Navigator.pop(context),
                                    child: const Icon(Icons.close, size: 20),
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
                                            fontSize: isTablet ? 8.sp : 13.sp,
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
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 12.w,
                                          vertical: isTablet ? 4.h : 8.h,
                                        ),
                                      decoration: BoxDecoration(
                                        color: tempSelectedIds.length == amenities.length
                                            ? const Color(0xFF75985E)
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(5.r),
                                        border: Border.all(
                                          color: tempSelectedIds.length == amenities.length
                                              ? const Color(0xFF75985E)
                                              : Colors.black,
                                        ),
                                      ),
                                      child: Text(
                                        "Select All",
                                        style: TextStyle(
                                          fontSize: isTablet ? 8.sp : 12.sp,
                                          fontWeight: FontWeight.w600,
                                          color: tempSelectedIds.length == amenities.length
                                              ? Colors.white
                                              : Colors.black,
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
                                child: const CircularProgressIndicator(
                                  color: Color(0xFF75985E),
                                ),
                              )
                            else
                              Expanded(
                                child: ListView.separated(
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  physics: const ClampingScrollPhysics(),
                                  itemCount: filteredAmenities.length,
                                  separatorBuilder: (_, __) => Divider(
                                    height: 1,
                                    color: Colors.grey.shade200,
                                  ),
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
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16.w,
                                          vertical: isTablet ? 8.h : 12.h,
                                        ),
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
                                              child: isSelected
                                                  ? const Icon(
                                                Icons.check,
                                                size: 14,
                                                color: Colors.white,
                                              )
                                                  : null,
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
                final taxes = taxProvider.taxes.where((tax) => tax.status).toList();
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

                    // Compute a constrained sheet height so it DOES NOT cover the entire screen.
                    final media = MediaQuery.of(context);
                    bool isTablet = ScreenUtil().screenWidth > 600;
                    final available = media.size.height - media.viewInsets.bottom;
                    const double heightFactor = 0.6; // <-- change this (0.6 = 60% of available) if you want taller/shorter sheet
                    final double sheetHeight = (available * heightFactor).clamp(220.h, available);

                    return Padding(
                      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
                      child: SizedBox(
                        height: sheetHeight, // <-- prevents full-screen coverage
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
                                    child: const Icon(Icons.close, size: 20),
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
                                            fontSize: isTablet ? 8.sp : 12.sp,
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
                                                      fontSize: isTablet ? 7.sp : 11.sp,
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

    final addonProvider = Provider.of<AddonWithPaginationProvider>(
      context,
      listen: false,
    );
    final availableAddons = addonProvider.addOns
        .where((addon) => addon.status)
        .toList();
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
                                .where(
                                  (addon) => addon.addOnName
                                  .toLowerCase()
                                  .contains(query.toLowerCase()),
                            )
                                .toList();
                          }
                        });
                      }

                      final media = MediaQuery.of(context);
                      bool isTablet = ScreenUtil().screenWidth > 600;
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
                                      child: const Icon(Icons.close, size: 20),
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
                                          color: tempSelectedIds.length == availableAddons.length
                                              ? const Color(0xFF75985E)
                                              : Colors.white,
                                          borderRadius: BorderRadius.circular(5.r),
                                          border: Border.all(
                                            color: tempSelectedIds.length == availableAddons.length
                                                ? const Color(0xFF75985E)
                                                : Colors.black,
                                          ),
                                        ),
                                        child: Text(
                                          "Select All",
                                          style: TextStyle(
                                            fontSize: isTablet ? 8.sp : 12.sp,
                                            fontWeight: FontWeight.w600,
                                            color: tempSelectedIds.length == availableAddons.length
                                                ? Colors.white
                                                : Colors.black,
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
                                                child: isSelected
                                                    ? const Icon(
                                                  Icons.check,
                                                  size: 14,
                                                  color: Colors.white,
                                                )
                                                    : null,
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
                                                        fontSize: isTablet ? 7.sp : 11.sp,
                                                        color: const Color(0xFF0FAB76),
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                    if (item.description != null && item.description!.isNotEmpty)
                                                      Text(
                                                        item.description!,
                                                        style: TextStyle(
                                                          fontSize: isTablet ? 6.sp : 10.sp,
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
                ) );
            },
        );
      },
    );
  }
}
