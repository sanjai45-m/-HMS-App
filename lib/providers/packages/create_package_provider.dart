import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:hms_backoffice/providers/packages/package_provider.dart';
import 'package:hms_backoffice/providers/packages/update_itenary_details_provider.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/package/itinerary_package_model.dart';
import '../../models/packages/package_request_models.dart';
import '../login/refresh_token_provider.dart';
import 'itenarydetailsprovider.dart';

class CreatePackageProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  Future<int?> getCreatedPackageId(String packageName) async {
    try {
      final packageProvider = PackageProvider();
      await packageProvider.fetchAllPackages();

      final package = packageProvider.packages.firstWhere((pkg)=>pkg.packageName.toLowerCase() == packageName.toLowerCase());

      if (package != null) {
        return package.packageId;
      }


    } catch (e) {
      return null;
    }
  }


  Future<bool> createPackage({
    required PackageCreationData packageData,
    required List<XFile> packageImages,
    required List<int> Day,
    required List<String> DayHeading,
    required List<String> DayDescription,
    required List<File> ItineraryImage
  }) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}TouristPackage/CreatePackage");

      // Create multipart request
      final request = http.MultipartRequest('POST', url);
      print(json.encode(packageData.toJson()));

      // Add headers
      if (accessToken != null) {
        request.headers['Authorization'] = 'Bearer $accessToken';
      }

      // --- 1. Prepare JSON Fields in the EXACT format required ---
      final inclusionsJson = packageData.inclusions
          .map(
            (i) => {
          'InclusionsId': i.inclusionsId,
          'Inclusionstext': i.inclusionsText,
        },
      )
          .toList();

      final exclusionsJson = packageData.exclusions
          .map(
            (e) => {
          'ExclusionId': e.exclusionId,
          'Exclusiontext': e.exclusionText,
        },
      )
          .toList();

      // --- 2. Add Simple Form Fields ---
      request.fields['BranchId'] = packageData.branchId.toString();
      request.fields['PackageCategoryID'] = packageData.packageCategoryId.toString();
      request.fields['PackageName'] = packageData.packageName;
      request.fields['NumberOfDays'] = packageData.numberOfDays.toString();
      request.fields['MaximumNoOfPerson'] = packageData.maximumNoOfPerson.toString();
      request.fields['QuickItinerary'] = packageData.quickItinerary;
      request.fields['PackagePricePerPerson'] = packageData.packagePricePerPerson.toString();
      request.fields['TaxJson'] = packageData.taxJson;

      // Send as JSON strings directly (not double-encoded)
      request.fields['PackageExclusionJson'] = json.encode(exclusionsJson);
      request.fields['PackageInclusionsJson'] = json.encode(inclusionsJson);

      if (packageData.packageDescription != null) {
        request.fields['PackageDescription'] = packageData.packageDescription!;
      }

      // --- 3. Add Image Files ---
      for (var image in packageImages) {
        final String? mimeType = lookupMimeType(image.path) ?? 'image/jpeg';
        final mediaType = MediaType.parse(mimeType!);

        final multipartFile = await http.MultipartFile.fromPath(
          'PackageImage',
          image.path,
          contentType: mediaType,
        );
        request.files.add(multipartFile);
      }

      request.fields.forEach((key, value) {
      });

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      final body = json.decode(response.body);


      if (response.statusCode == 200 || response.statusCode == 201) {
        _successMessage = body['message'] ?? "Package created successfully!";

        // Extract the created package ID from the response
        int? createdPackageId;
        if (body is Map) {
          // Try different possible response formats
          if (body.containsKey('packageId')) {
            createdPackageId = body['packageId'];
          } else if (body.containsKey('id')) {
            createdPackageId = body['id'];
          } else if (body.containsKey('data') && body['data'] is Map) {
            final data = body['data'] as Map;
            if (data.containsKey('packageId')) {
              createdPackageId = data['packageId'];
            } else if (data.containsKey('id')) {
              createdPackageId = data['id'];
            }
          }
        }


        if (createdPackageId == null) {
          await Future.delayed(const Duration(milliseconds: 500));

          final packageProvider = PackageProvider();
          await packageProvider.fetchAllPackages();

          final package = packageProvider.packages.firstWhere(
                (pkg) => pkg.packageName.toLowerCase() == packageData.packageName.toLowerCase(),
          );

          if (package != null) {
            createdPackageId = package.packageId;
          }
        }

        // If we have a package ID, add itinerary details
        if (createdPackageId != null && Day.isNotEmpty) {

          // Log each image file
          for (int i = 0; i < ItineraryImage.length; i++) {
            final file = ItineraryImage[i];
          }

          try {
            final itineraryProvider = ItineraryDetailsProvider();
            final success = await itineraryProvider.addItineraryDetails(
              itineraryData: ItineraryPackageModel(
                PackageId: createdPackageId,
                Day: Day,
                DayHeading: DayHeading,
                DayDescription: DayDescription,
                ItineraryImage: ItineraryImage,
              ),
            );

            if (!success) {
              _errorMessage = "Package created but itinerary details failed: ${itineraryProvider.errorMessage}";
            } else {
            }
          } catch (e) {
            _errorMessage = "Package created but itinerary details failed: $e";
          }
        } else if (Day.isNotEmpty) {
          _errorMessage = "Package created but could not add itinerary details (package ID not found)";
        }

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = (body is Map && body.containsKey('message'))
            ? body['message']
            : "Failed to create package. Status: ${response.statusCode}";
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  Future<bool> updatePackage({
    required PackageUpdateData packageData,
    required List<XFile> packageImages,
    required List<int> Day,
    required List<String> DayHeading,
    required List<String> DayDescription,
    required List<File> ItineraryImage,
    Map<int, List<int>>? RemovedItineraryImageIndices,
  }) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}TouristPackage/UpdatePackage");

      // Create multipart request
      final request = http.MultipartRequest('POST', url);
      print(json.encode(packageData.toJson()));
      // Add headers
      if (accessToken != null) {
        request.headers['Authorization'] = 'Bearer $accessToken';
      }

      // --- 1. Prepare JSON Fields in the EXACT format required ---
      // For inclusions: [{"InclusionsId": null, "Inclusionstext": "text"}]
      final inclusionsJson = packageData.inclusions
          .map(
            (i) => {
          'InclusionsId': i.inclusionsId,
          'Inclusionstext': i.inclusionsText,
        },
      )
          .toList();

      // For exclusions: [{"ExclusionId": null, "Exclusiontext": "text"}]
      final exclusionsJson = packageData.exclusions
          .map(
            (e) => {
          'ExclusionId': e.exclusionId,
          'Exclusiontext': e.exclusionText,
        },
      )
          .toList();
      request.fields['PackageId'] = packageData.PackageId.toString();

      request.fields['BranchId'] = packageData.branchId.toString();
      request.fields['PackageCategoryID'] = packageData.packageCategoryId
          .toString();
      request.fields['PackageName'] = packageData.packageName;
      request.fields['NumberOfDays'] = packageData.numberOfDays.toString();
      request.fields['MaximumNoOfPerson'] = packageData.maximumNoOfPerson
          .toString();
      request.fields['QuickItinerary'] = packageData.quickItinerary;
      request.fields['PackagePricePerPerson'] = packageData
          .packagePricePerPerson
          .toString();
      request.fields['TaxJson'] = packageData.taxJson;
      request.fields['Status'] = packageData.status.toString();

      // Send List<int> as indexed fields to work with standard model binding
      for (int i = 0; i < packageData.packageImageIdstoDelete.length; i++) {
        request.fields['PackageImageIdstoDelete[$i]'] = packageData.packageImageIdstoDelete[i].toString();
      }

      // Send as JSON strings directly (not double-encoded)
      request.fields['PackageExclusionJson'] = json.encode(exclusionsJson);
      request.fields['PackageInclusionsJson'] = json.encode(inclusionsJson);

      if (packageData.packageDescription != null) {
        request.fields['PackageDescription'] = packageData.packageDescription!;
      }

      // --- 3. Add Image Files ---
      for (var image in packageImages) {
        try {
          final file = File(image.path);
          if (await file.exists()) {
            final String? mimeType = lookupMimeType(image.path) ?? 'image/jpeg';
            final mediaType = MediaType.parse(mimeType!);

            // The key 'PackageImage' is used for each file in the collection
            final multipartFile = await http.MultipartFile.fromPath(
              'PackageImage',
              image.path,
              contentType: mediaType,
            );
            request.files.add(multipartFile);
          } else {
          }
        } catch (e) {
        }
      }

      request.fields.forEach((key, value) {
      });

      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      final body = json.decode(response.body);


      if (response.statusCode == 200 || response.statusCode == 201) {
        _successMessage = body['message'] ?? "Package updated successfully!";
        int? createdPackageId = packageData.PackageId;

        if (createdPackageId != null && Day.isNotEmpty) {

          for (int i = 0; i < ItineraryImage.length; i++) {
            final file = ItineraryImage[i];
          }

          try {
            final itineraryProvider = UpdateItenaryDetailsProvider();
            final success = await itineraryProvider.updateItineraryDetails(
              itineraryData: ItineraryPackageModel(
                PackageId: createdPackageId,
                Day: Day,
                DayHeading: DayHeading,
                DayDescription: DayDescription,
                ItineraryImage: ItineraryImage,
                RemovedImageIndices: RemovedItineraryImageIndices,
              ),
            );

            if (!success) {
              _errorMessage = "Package created but itinerary details failed: ${itineraryProvider.errorMessage}";
            } else {
            }
          } catch (e) {
            _errorMessage = "Package created but itinerary details failed: $e";
          }
        }
        return true;
      } else {
        _errorMessage = (body is Map && body.containsKey('message'))
            ? body['message']
            : "Failed to update package. Status: ${response.statusCode}";
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
