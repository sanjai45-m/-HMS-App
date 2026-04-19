import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;

class DailyLogFileService {
  final ImagePicker _imagePicker = ImagePicker();

  Future<List<File>> pickDocument() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
        allowMultiple: true
      );

      if (result != null && result.files.single.path != null) {
        return result.paths
            .where((path) => path != null)
            .map((path) => File(path!))
            .toList();
      }
    } catch (e) {
      throw Exception("Error picking document: $e");
    }
    return [];
  }


  Future<List<File>> pickImage(ImageSource source) async {
    try {
      if (source == ImageSource.camera) {
        final XFile? pickedFile = await _imagePicker.pickImage(
          source: ImageSource.camera,
          imageQuality: 80,
          maxWidth: 1024,
          maxHeight: 1024,
        );

        if (pickedFile != null) {
          return [File(pickedFile.path)];
        }
      } else {
        final List<XFile> pickedFiles = await _imagePicker.pickMultiImage(
          imageQuality: 80,
          maxWidth: 1024,
          maxHeight: 1024,
        );

        if (pickedFiles.isNotEmpty) {
          return pickedFiles.map((xFile) => File(xFile.path)).toList();
        }
      }
    } catch (e) {
      throw Exception("Error picking image: $e");
    }
    return [];
  }

  File _tryAlternativeImageApproach(XFile pickedFile) {
    return File(pickedFile.path);
  }

  void showImagePicker(
    BuildContext context, {
    required Function(ImageSource) onImageSourceSelected,
    required Function() onDocumentSelected,
  }) {
    showModalBottomSheet(
      context: context,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (BuildContext bc) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Photo Library'),
                onTap: () {
                  onImageSourceSelected(ImageSource.gallery);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () {
                  onImageSourceSelected(ImageSource.camera);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.picture_as_pdf),
                title: const Text('Document (PDF)'),
                onTap: () {
                  onDocumentSelected();
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildFilePreview({
    required File file,
    required bool isTablet,
    required Function() onView,
    required Function() onRemove,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Container(
        padding: EdgeInsets.all(isTablet ? 10.w : 12.w),
        decoration: BoxDecoration(
          color: const Color(0xffF9F9F9),
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: const Color(0xffE9E9E9)),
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
                onTap: onView,
                child: Text(
                  path.basename(file.path),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            GestureDetector(
              onTap: onRemove,
              child: Image.asset(
                'assets/images/trash.png',
                width: isTablet ? 20.w : 24.w,
                height: isTablet ? 20.h : 24.h,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
