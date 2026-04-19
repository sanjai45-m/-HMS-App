// id_card_scanner_widget.dart
import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class IDCardScannerWidget extends StatefulWidget {
  final String? selectedIdProof;
  final Function(String, String, String, String, XFile?)? onScanComplete;
  final VoidCallback? onClose;
  final bool scanOnlyAddress;

  const IDCardScannerWidget({
    super.key,
    this.selectedIdProof,
    this.onScanComplete,
    this.onClose,
    this.scanOnlyAddress = false,
  });

  @override
  State<IDCardScannerWidget> createState() => _IDCardScannerWidgetState();
}

class _IDCardScannerWidgetState extends State<IDCardScannerWidget> {
  CameraController? _cameraController;
  final TextRecognizer _textRecognizer = TextRecognizer();
  bool _isCameraInitialized = false;
  bool _isProcessing = false;
  DateTime? _lastProcessTime;
  String _extractedText = '';
  XFile? _capturedImage;

  // Extracted data
  String? _extractedName;
  String? _extractedIdNumber;
  String? _extractedAddress;
  String? _extractedDOB;

  // Driving license specific
  bool _isScanningFront = true;
  String? _frontSideText;
  String? _backSideText;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _showError('No cameras available');
        return;
      }

      _cameraController = CameraController(
        cameras[0],
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await _cameraController!.initialize();
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }

      // Start image stream for scanning
      _startScanning();
    } catch (e) {
      _showError('Camera initialization error: ${e.toString()}');
    }
  }

  void _startScanning() {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    _cameraController!.startImageStream((CameraImage image) async {
      if (_isProcessing) return;

      // Process only every 500ms to reduce CPU usage
      if (_lastProcessTime != null &&
          DateTime.now().difference(_lastProcessTime!) <
              const Duration(milliseconds: 500)) {
        return;
      }

      _isProcessing = true;
      _lastProcessTime = DateTime.now();

      try {
        final inputImage = await _convertCameraImage(image);
        if (inputImage != null) {
          final RecognizedText recognizedText = await _textRecognizer
              .processImage(inputImage);

          if (mounted && recognizedText.text.isNotEmpty) {
            setState(() {
              _extractedText = recognizedText.text;
            });
            _parseAndExtractData(recognizedText.text);
          }
        }
      } catch (e) {
        print('OCR Error: $e');
      } finally {
        _isProcessing = false;
      }
    });
  }

  // Capture and save the current camera frame
  Future<XFile?> _captureImage() async {
    try {
      if (_cameraController == null ||
          !_cameraController!.value.isInitialized) {
        return null;
      }

      // Stop the image stream temporarily to capture
      _cameraController!.stopImageStream();

      final XFile capturedFile = await _cameraController!.takePicture();

      // Restart the image stream
      _startScanning();

      return capturedFile;
    } catch (e) {
      print('Image capture error: $e');
      // Restart stream even if capture fails
      _startScanning();
      return null;
    }
  }

  void _parseAndExtractData(String text) {
    if (text.isEmpty) return;

    // If scanning only address, extract ONLY address and skip everything else
    if (widget.scanOnlyAddress) {
      String? extractedAddress;
      if (widget.selectedIdProof?.toLowerCase() == 'aadhar card') {
        extractedAddress = _extractAadhaarAddress(text);
      } else if (widget.selectedIdProof?.toLowerCase() == 'driving licence') {
        extractedAddress = _extractDrivingLicenseAddress(text);
      } else {
        // For other IDs, use generic address extraction
        extractedAddress = _extractGenericAddress(text);
      }

      // Keep existing name/ID/DOB unchanged — only update address
      _extractedAddress = extractedAddress;
      return;
    }

    // Full extraction mode
    String? name, idNumber, address, dob;

    switch (widget.selectedIdProof?.toLowerCase()) {
      case 'aadhar card':
        name = _extractAadhaarName(text);
        idNumber = _extractAadhaarNumber(text);
        address = _extractAadhaarAddress(text);
        dob = _extractDOB(text);
        break;
      case 'pan card':
        name = _extractPANName(text);
        idNumber = _extractPANNumber(text);
        dob = _extractDOB(text);
        break;
      case 'passport':
        name = _extractPassportName(text);
        idNumber = _extractPassportNumber(text);
        address = _extractPassportPlaceOfBirth(text);
        dob = _extractDOB(text);
        break;
      case 'voter id':
        name = _extractVoterName(text);
        idNumber = _extractVoterNumber(text);
        address = _extractVoterAddress(text);
        break;
      case 'driving licence':
        if (_isScanningFront) {
          // Store front side text and extract basic info
          _frontSideText = text;
          name = _extractDrivingLicenseName(text);
          idNumber = _extractDrivingLicenseNumber(text);
          dob = _extractDOB(text);
        } else {
          // Store back side text and extract address
          _backSideText = text;
          address = _extractDrivingLicenseAddress(text);

          // Also try to extract any missing info from back side
          if (name == null) name = _extractDrivingLicenseName(text);
          if (idNumber == null) idNumber = _extractDrivingLicenseNumber(text);
          if (dob == null) dob = _extractDOB(text);
        }
        break;
      default:
        name = _extractName(text);
        idNumber = _extractGenericIdNumber(text);
        address = _extractGenericAddress(text);
        dob = _extractDOB(text);
    }

    // Only update fields that were successfully extracted
    if (name != null) _extractedName = name;
    if (idNumber != null) _extractedIdNumber = idNumber;
    if (address != null) _extractedAddress = address;
    if (dob != null) _extractedDOB = dob;
  }

  // DRIVING LICENSE SPECIFIC EXTRACTION METHODS

  String? _extractDrivingLicenseName(String text) {
    final lines = text.split('\n');

    // Method 1: Look for common name patterns
    for (var line in lines) {
      String cleanedLine = _cleanName(line.trim());
      if (_isValidDrivingLicenseName(cleanedLine)) {
        return cleanedLine;
      }
    }

    // Method 2: Look for name near "Name", "Full Name", "Driver Name" labels
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].toUpperCase();
      if (line.contains('NAME') ||
          line.contains('FULL NAME') ||
          line.contains('DRIVER') ||
          line.contains('LICENSE') ||
          line.contains('HOLDER')) {
        // Check current line for name after label
        String nameCandidate = _extractNameAfterLabel(lines[i]);
        if (nameCandidate.isNotEmpty &&
            _isValidDrivingLicenseName(nameCandidate)) {
          return nameCandidate;
        }

        // Check next line
        if (i + 1 < lines.length) {
          nameCandidate = _cleanName(lines[i + 1].trim());
          if (_isValidDrivingLicenseName(nameCandidate)) {
            return nameCandidate;
          }
        }

        // Check previous line
        if (i > 0) {
          nameCandidate = _cleanName(lines[i - 1].trim());
          if (_isValidDrivingLicenseName(nameCandidate)) {
            return nameCandidate;
          }
        }
      }
    }

    // Method 3: Look for lines that match name pattern (2-4 words, title case)
    for (var line in lines) {
      String cleanedLine = _cleanName(line.trim());
      if (_isValidDrivingLicenseName(cleanedLine)) {
        return cleanedLine;
      }
    }

    return null;
  }

  String? _extractDrivingLicenseNumber(String text) {
    final lines = text.split('\n');

    // Common driving license number patterns
    final patterns = [
      // US/Canada: Typically alphanumeric, 6-10 characters
      RegExp(r'\b[A-Z0-9]{6,10}\b'),
      // UK: 16 characters with specific format
      RegExp(r'\b[A-Z9]{5}\d{6}[A-Z9]{5}\b'),
      // India: Various state formats
      RegExp(r'\b[A-Z]{2}\d{2}\s?\d{11}\b'), // State code + numbers
      RegExp(r'\bDLNo?[:\s]*([A-Z0-9\s]{8,20})\b', caseSensitive: false),
      RegExp(r'\bLicense No?[:\s]*([A-Z0-9\s]{8,20})\b', caseSensitive: false),
      // Generic: Look for "DL", "LICENSE", "NO" patterns
      RegExp(r'\b[A-Z]{1,2}\d{4,12}\b'),
    ];

    // First, look for labeled numbers
    for (var line in lines) {
      final upperLine = line.toUpperCase();
      if (upperLine.contains('DL') ||
          upperLine.contains('LICENSE') ||
          upperLine.contains('LICENCE') ||
          upperLine.contains('NUMBER') ||
          upperLine.contains('NO.')) {
        for (var pattern in patterns) {
          final matches = pattern.allMatches(line);
          for (var match in matches) {
            String candidate = match.group(0)!.trim();
            if (_isValidDrivingLicenseNumber(candidate)) {
              return candidate;
            }
          }
        }

        // Try to extract number after label
        String numberCandidate = _extractNumberAfterLabel(line);
        if (numberCandidate.isNotEmpty &&
            _isValidDrivingLicenseNumber(numberCandidate)) {
          return numberCandidate;
        }
      }
    }

    // Then, scan entire text for patterns
    for (var pattern in patterns) {
      final matches = pattern.allMatches(text);
      for (var match in matches) {
        String candidate = match.group(0)!.trim();
        if (_isValidDrivingLicenseNumber(candidate)) {
          return candidate;
        }
      }
    }

    return null;
  }

  String? _extractDrivingLicenseAddress(String text) {
    final lines = text.split('\n');
    List<String> addressLines = [];
    bool foundAddressSection = false;

    // Look for address section markers
    final addressMarkers = [
      'ADDRESS',
      'RESIDENCE',
      'RESIDENTIAL',
      'ADDR',
      'LOCATION',
      'STREET',
      'ROAD',
      'AVENUE',
      'LANE',
      'DRIVE',
      'BOULEVARD',
    ];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      final upperLine = line.toUpperCase();

      // Check if this line starts the address section
      bool isAddressMarker = addressMarkers.any(
        (marker) => upperLine.contains(marker) && upperLine.length < 30,
      );

      if (isAddressMarker || foundAddressSection) {
        foundAddressSection = true;

        // Skip the marker line itself if it's just a label
        if (isAddressMarker && line.length < 15) {
          continue;
        }

        // Stop if we hit another section
        if (_isNewSection(upperLine) && addressLines.isNotEmpty) {
          break;
        }

        // Add line if it looks like address content
        if (_isAddressLine(line) && line.length > 5) {
          addressLines.add(line);
        }
      }
    }

    // If no marked section found, try to find address-like content
    if (addressLines.isEmpty) {
      for (var line in lines) {
        if (_isAddressLine(line) && line.length > 10) {
          addressLines.add(line);
          // Limit to 3-4 lines for address
          if (addressLines.length >= 4) break;
        }
      }
    }

    return addressLines.isNotEmpty ? addressLines.join(', ') : null;
  }

  // HELPER METHODS FOR DRIVING LICENSE

  String _extractNameAfterLabel(String line) {
    final patterns = [
      RegExp(r'name[:\s]*([a-zA-Z\s]+)', caseSensitive: false),
      RegExp(r'full name[:\s]*([a-zA-Z\s]+)', caseSensitive: false),
      RegExp(r'driver[:\s]*([a-zA-Z\s]+)', caseSensitive: false),
    ];

    for (var pattern in patterns) {
      final match = pattern.firstMatch(line);
      if (match != null) {
        String name = match.group(1)!.trim();
        name = _cleanName(name);
        if (name.isNotEmpty) return name;
      }
    }
    return '';
  }

  String _extractNumberAfterLabel(String line) {
    final patterns = [
      RegExp(r'DL[:\s]*([A-Z0-9\s]+)', caseSensitive: false),
      RegExp(r'license[:\s]*([A-Z0-9\s]+)', caseSensitive: false),
      RegExp(r'number[:\s]*([A-Z0-9\s]+)', caseSensitive: false),
      RegExp(r'no[.\s]*([A-Z0-9\s]+)', caseSensitive: false),
    ];

    for (var pattern in patterns) {
      final match = pattern.firstMatch(line);
      if (match != null) {
        return match.group(1)!.trim();
      }
    }
    return '';
  }

  bool _isValidDrivingLicenseName(String name) {
    if (name.length < 4 || name.length > 50) return false;

    // Should contain at least one space (first and last name)
    final words = name.split(' ').where((word) => word.length > 1).toList();
    if (words.length < 2) return false;

    // Should not contain numbers or driving license keywords
    if (RegExp(r'[0-9]').hasMatch(name) ||
        name.toUpperCase().contains('DRIVING') ||
        name.toUpperCase().contains('LICENSE') ||
        name.toUpperCase().contains('LICENCE') ||
        name.toUpperCase().contains('PERMIT') ||
        name.toUpperCase().contains('AUTHORITY') ||
        name.toUpperCase().contains('DEPARTMENT') ||
        name.toUpperCase().contains('DOB') ||
        name.toUpperCase().contains('ISSUE') ||
        name.toUpperCase().contains('EXPIR')) {
      return false;
    }

    // Should be primarily alphabetic
    final alphabeticRatio =
        name.replaceAll(RegExp(r'[^a-zA-Z]'), '').length / name.length;
    return alphabeticRatio > 0.7;
  }

  bool _isValidDrivingLicenseNumber(String number) {
    if (number.length < 6 || number.length > 20) return false;

    // Should contain both letters and numbers typically
    final hasLetters = RegExp(r'[A-Z]').hasMatch(number.toUpperCase());
    final hasNumbers = RegExp(r'[0-9]').hasMatch(number);

    return hasLetters && hasNumbers;
  }

  bool _isNewSection(String line) {
    final sectionMarkers = [
      'DOB',
      'DATE OF BIRTH',
      'ISSUE',
      'EXPIR',
      'VALID',
      'CLASS',
      'RESTRICTIONS',
      'ENDORSEMENTS',
      'SEX',
      'GENDER',
      'HEIGHT',
      'WEIGHT',
      'EYES',
      'HAIR',
      'SIGNATURE',
    ];

    return sectionMarkers.any((marker) => line.contains(marker));
  }

  bool _isAddressLine(String line) {
    // Address lines typically contain numbers (house numbers) and street-related words
    final hasNumber = RegExp(r'[0-9]').hasMatch(line);
    final hasStreetWord = RegExp(
      r'st|street|road|rd|ave|avenue|ln|lane|dr|drive|blvd|boulevard',
      caseSensitive: false,
    ).hasMatch(line);
    final hasComma = line.contains(',');

    // Should not be a label or section header
    final isLabel =
        line.length < 15 &&
        (line.toUpperCase().contains('ADDRESS') ||
            line.toUpperCase().contains('NAME') ||
            line.toUpperCase().contains('DOB') ||
            line.toUpperCase().contains('LICENSE'));

    return !isLabel &&
        (hasNumber || hasStreetWord || hasComma) &&
        line.length > 5 &&
        line.length < 100;
  }

  // UI METHODS FOR DRIVING LICENSE SCANNING

  void _switchSide() {
    setState(() {
      _isScanningFront = !_isScanningFront;
      _extractedText = '';

      // When switching to back side, capture front side
      if (!_isScanningFront && _frontSideText != null) {
        // Extract basic info from front side
        _extractedName = _extractDrivingLicenseName(_frontSideText!);
        _extractedIdNumber = _extractDrivingLicenseNumber(_frontSideText!);
        _extractedDOB = _extractDOB(_frontSideText!);
      }
    });
  }

  void _confirmAndClose() async {
    // Capture image first
    final capturedImage = await _captureImage();

    if (widget.onScanComplete != null) {
      widget.onScanComplete!(
        _extractedName ?? '',
        _extractedIdNumber ?? '',
        _extractedAddress ?? '',
        _extractedDOB ?? '',
        capturedImage, // Pass the captured image file
      );
    }
    Navigator.pop(context);
  }

  // EXISTING METHODS FOR OTHER ID TYPES (Keep all your original methods)

  String? _extractPassportPlaceOfBirth(String text) {
    final lines = text.split('\n');
    final placeOfBirthLabelRegex = RegExp(
      r'Place of Birth|जन्म स्थान',
      caseSensitive: false,
    );

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      final upperLine = line.toUpperCase();

      if (placeOfBirthLabelRegex.hasMatch(upperLine)) {
        final parts = line.split(placeOfBirthLabelRegex);
        if (parts.length > 1) {
          String candidate = parts.last.trim();
          if (candidate.isNotEmpty && candidate.length > 2) {
            candidate = candidate.replaceAll(RegExp(r'^[\s\/\:.]+'), '').trim();
            if (_isValidPlace(candidate)) return candidate;
          }
        }

        if (i + 1 < lines.length) {
          String nextLine = lines[i + 1].trim();
          if (nextLine.length > 2 &&
              !nextLine.toUpperCase().contains('ISSUE') &&
              !nextLine.toUpperCase().contains('DATE')) {
            nextLine = nextLine.replaceAll(RegExp(r'^[\s\/\:.]+'), '').trim();
            if (_isValidPlace(nextLine)) return nextLine;
          }
        }
      }
    }
    return null;
  }

  bool _isValidPlace(String text) {
    if (text.length < 3 || text.length > 50) return false;
    if (text.toUpperCase().contains('GOVERNMENT') ||
        text.toUpperCase().contains('REPUBLIC') ||
        text.toUpperCase().contains('DATE'))
      return false;

    final nonAlphaRatio =
        text.replaceAll(RegExp(r'[a-zA-Z\s,]+'), '').length / text.length;
    return nonAlphaRatio < 0.2;
  }

  String? _extractAadhaarName(String text) {
    final lines = text.split('\n');

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].toUpperCase();
      if (line.contains('GOVERNMENT OF INDIA') && i + 2 < lines.length) {
        String nameCandidate = lines[i + 2].trim();
        nameCandidate = _cleanName(nameCandidate);
        if (_isValidName(nameCandidate)) {
          return nameCandidate;
        }
      }
    }

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (_containsDOBPattern(line) && i > 0) {
        String nameCandidate = lines[i - 1].trim();
        nameCandidate = _cleanName(nameCandidate);
        if (_isValidName(nameCandidate)) {
          return nameCandidate;
        }
      }
    }

    for (var line in lines) {
      String cleanedLine = _cleanName(line.trim());
      if (_isValidName(cleanedLine)) {
        return cleanedLine;
      }
    }

    return null;
  }

  String _cleanName(String name) {
    return name
        .replaceAll(RegExp(r'[^a-zA-Z\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  bool _isValidName(String name) {
    if (name.length < 3 || name.length > 50) return false;
    if (!name.contains(' ')) return false;

    if (RegExp(r'[0-9]').hasMatch(name) ||
        name.toUpperCase().contains('GOVERNMENT') ||
        name.toUpperCase().contains('INDIA') ||
        name.toUpperCase().contains('AADHAAR') ||
        name.toUpperCase().contains('DOB') ||
        name.toUpperCase().contains('MALE') ||
        name.toUpperCase().contains('FEMALE')) {
      return false;
    }

    final alphabeticRatio =
        name.replaceAll(RegExp(r'[^a-zA-Z]'), '').length / name.length;
    return alphabeticRatio > 0.7;
  }

  bool _containsDOBPattern(String text) {
    return RegExp(
      r'DOB|Date of Birth|Birth|(\d{1,2}[\/\-\.]\d{1,2}[\/\-\.]\d{4})',
    ).hasMatch(text);
  }

  String? _extractAadhaarAddress(String text) {
    final lines = text.split('\n');
    bool foundAddress = false;
    final addressLines = <String>[];

    for (var line in lines) {
      final trimmedLine = line.trim();
      if (trimmedLine.toUpperCase().contains('ADDRESS') ||
          trimmedLine.toUpperCase().contains('ADDRES') ||
          trimmedLine.toUpperCase().contains('LOCATION')) {
        foundAddress = true;
        continue;
      }

      if (foundAddress) {
        if (trimmedLine.isEmpty ||
            trimmedLine.toUpperCase().contains('DOB') ||
            trimmedLine.toUpperCase().contains('YEAR OF BIRTH') ||
            trimmedLine.toUpperCase().contains('MALE') ||
            trimmedLine.toUpperCase().contains('FEMALE')) {
          break;
        }
        if (trimmedLine.length > 5) {
          addressLines.add(trimmedLine);
        }
      }
    }

    return addressLines.isNotEmpty ? addressLines.join(', ') : null;
  }

  String? _extractPANName(String text) {
    final lines = text.split('\n');

    String? nameFromLabel = _extractNameFromLabel(lines);
    if (nameFromLabel != null) return nameFromLabel;

    String? nameFromFathersName = _extractNameFromFathersName(lines);
    if (nameFromFathersName != null) return nameFromFathersName;

    String? nameFromStructure = _extractNameFromStructure(lines);
    if (nameFromStructure != null) return nameFromStructure;

    return _extractGenericNameFromText(lines);
  }

  String? _extractNameFromLabel(List<String> lines) {
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      final upperLine = line.toUpperCase();

      bool isNameLabel =
          upperLine.contains('NAME') ||
          upperLine.contains('नाम') ||
          upperLine.contains('NAM') ||
          upperLine.contains('NAME:') ||
          upperLine.contains('नाम :') ||
          upperLine.contains('नाम/') ||
          upperLine.contains('/NAME');

      if (isNameLabel && i + 1 < lines.length) {
        String nameCandidate = lines[i + 1].trim();
        nameCandidate = _cleanName(nameCandidate);

        if (_isValidPANName(nameCandidate)) {
          return nameCandidate;
        }

        final nameOnSameLine = _extractNameFromLabelLine(line);
        if (nameOnSameLine != null && _isValidPANName(nameOnSameLine)) {
          return nameOnSameLine;
        }
      }
    }
    return null;
  }

  String? _extractNameFromLabelLine(String line) {
    final patterns = [
      RegExp(r'name\s*[:/]?\s*([a-zA-Z\s]+)', caseSensitive: false),
      RegExp(r'नाम\s*[:/]?\s*([a-zA-Z\s]+)'),
    ];

    for (var pattern in patterns) {
      final match = pattern.firstMatch(line);
      if (match != null) {
        String name = match.group(1)!.trim();
        name = _cleanName(name);
        if (_isValidPANName(name)) {
          return name;
        }
      }
    }
    return null;
  }

  String? _extractNameFromFathersName(List<String> lines) {
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      final upperLine = line.toUpperCase();

      bool isFathersNameLabel =
          upperLine.contains('FATHER') ||
          upperLine.contains('FATHER\'S NAME') ||
          upperLine.contains('FATHERS NAME') ||
          upperLine.contains('पिता') ||
          upperLine.contains('पिता का नाम');

      if (isFathersNameLabel && i > 0) {
        String nameCandidate = lines[i - 1].trim();
        nameCandidate = _cleanName(nameCandidate);

        if (_isValidPANName(nameCandidate)) {
          return nameCandidate;
        }
      }
    }
    return null;
  }

  String? _extractNameFromStructure(List<String> lines) {
    bool foundHeader = false;
    List<String> potentialNames = [];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      final upperLine = line.toUpperCase();

      if (upperLine.contains('INCOME TAX') ||
          upperLine.contains('GOVT') ||
          upperLine.contains('GOVERNMENT')) {
        foundHeader = true;
        continue;
      }

      if (foundHeader &&
          !_isPANNumber(line) &&
          !_isDate(line) &&
          line.length > 2) {
        String cleanedLine = _cleanName(line);
        if (_isValidPANName(cleanedLine)) {
          potentialNames.add(cleanedLine);
        }
      }

      if (_isPANNumber(line)) {
        break;
      }
    }

    return potentialNames.isNotEmpty ? potentialNames.first : null;
  }

  String? _extractGenericNameFromText(List<String> lines) {
    for (var line in lines) {
      String cleanedLine = _cleanName(line.trim());
      if (_isValidPANName(cleanedLine)) {
        return cleanedLine;
      }
    }
    return null;
  }

  bool _isValidPANName(String name) {
    if (name.length < 2 || name.length > 50) return false;

    if (RegExp(r'[0-9]').hasMatch(name) ||
        name.toUpperCase().contains('INCOME TAX') ||
        name.toUpperCase().contains('DEPARTMENT') ||
        name.toUpperCase().contains('GOVT') ||
        name.toUpperCase().contains('INDIA') ||
        name.toUpperCase().contains('PAN') ||
        name.toUpperCase().contains('CARD') ||
        name.toUpperCase().contains('PERMANENT') ||
        name.toUpperCase().contains('ACCOUNT') ||
        name.toUpperCase().contains('NUMBER') ||
        name.toUpperCase().contains('FATHER') ||
        name.toUpperCase().contains('नाम') ||
        name.toUpperCase().contains('पिता')) {
      return false;
    }

    final alphabeticRatio =
        name.replaceAll(RegExp(r'[^a-zA-Z]'), '').length / name.length;
    return alphabeticRatio > 0.7;
  }

  bool _isPANNumber(String text) {
    final panRegex = RegExp(r'\b[A-Z]{5}[0-9]{4}[A-Z]{1}\b');
    return panRegex.hasMatch(text.toUpperCase().replaceAll(' ', ''));
  }

  bool _isDate(String text) {
    return RegExp(r'\b\d{1,2}[\/\-\.]\d{1,2}[\/\-\.]\d{4}\b').hasMatch(text);
  }

  String? _extractPANNumber(String text) {
    final panRegex = RegExp(r'\b[A-Z]{5}[0-9]{4}[A-Z]{1}\b');
    final match = panRegex.firstMatch(text.toUpperCase());
    return match?.group(0);
  }

  String? _extractPassportName(String text) {
    final lines = text.split('\n');
    String? surname;
    String? givenNames;

    final surnameRegex = RegExp(r'Surname|उपनाम', caseSensitive: false);
    final givenNamesRegex = RegExp(
      r'Given Name|दिया गया नाम',
      caseSensitive: false,
    );

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      final upperLine = line.toUpperCase();

      if (surnameRegex.hasMatch(upperLine) && i + 1 < lines.length) {
        String candidate = lines[i + 1].trim();
        if (!givenNamesRegex.hasMatch(candidate.toUpperCase())) {
          candidate = _cleanName(candidate);
          if (candidate.isNotEmpty && candidate.length > 1) {
            surname = candidate;
          }
        }
      }

      if (givenNamesRegex.hasMatch(upperLine) && i + 1 < lines.length) {
        String candidate = lines[i + 1].trim();
        if (!_containsDOBPattern(candidate)) {
          candidate = _cleanName(candidate);
          if (candidate.isNotEmpty && candidate.length > 1) {
            givenNames = candidate;
          }
        }
      }

      if (surname != null && givenNames != null) {
        break;
      }
    }

    if (surname != null && givenNames != null) {
      return '${givenNames} ${surname}';
    } else if (givenNames != null) {
      return givenNames;
    } else if (surname != null) {
      return surname;
    }

    return _extractName(text);
  }

  String? _extractPassportNumber(String text) {
    final passportRegex = RegExp(r'\b[A-Z]{1}[0-9]{7}\b');
    final match = passportRegex.firstMatch(text.toUpperCase());
    return match?.group(0);
  }

  String? _extractVoterName(String text) {
    return _extractName(text);
  }

  String? _extractVoterNumber(String text) {
    final voterRegex = RegExp(r'\b[A-Z]{3}[0-9]{7}\b');
    final match = voterRegex.firstMatch(text.toUpperCase());
    return match?.group(0);
  }

  String? _extractVoterAddress(String text) {
    return _extractGenericAddress(text);
  }

  String? _extractName(String text) {
    final lines = text.split('\n');
    for (var line in lines) {
      String cleanedLine = _cleanName(line.trim());
      if (_isValidName(cleanedLine)) {
        return cleanedLine;
      }
    }
    return null;
  }

  String? _extractGenericIdNumber(String text) {
    final patterns = [
      RegExp(r'\b\d{4}\s?\d{4}\s?\d{4}\b'),
      RegExp(r'\b[A-Z]{5}[0-9]{4}[A-Z]{1}\b'),
      RegExp(r'\b[A-Z]{1}[0-9]{7}\b'),
      RegExp(r'\b[A-Z]{3}[0-9]{7}\b'),
    ];

    for (var pattern in patterns) {
      final match = pattern.firstMatch(text.toUpperCase());
      if (match != null) {
        return match.group(0);
      }
    }
    return null;
  }

  String? _extractGenericAddress(String text) {
    final lines = text.split('\n');
    final addressLines = <String>[];

    for (var line in lines) {
      final trimmedLine = line.trim();
      if (trimmedLine.length > 10 &&
          !trimmedLine.toUpperCase().contains('GOVERNMENT') &&
          !trimmedLine.toUpperCase().contains('INDIA') &&
          !trimmedLine.toUpperCase().contains('CARD') &&
          !trimmedLine.toUpperCase().contains('IDENTIFICATION') &&
          RegExp(r'[0-9]').hasMatch(trimmedLine) &&
          (trimmedLine.contains(',') ||
              trimmedLine.contains('Street') ||
              trimmedLine.contains('Road') ||
              trimmedLine.contains('Area'))) {
        addressLines.add(trimmedLine);
      }
    }

    return addressLines.isNotEmpty ? addressLines.join(', ') : null;
  }

  String? _extractAadhaarNumber(String text) {
    final aadhaarWithSpacesRegex = RegExp(r'\b(\d{4})\s(\d{4})\s(\d{4})\b');
    var match = aadhaarWithSpacesRegex.firstMatch(text);
    if (match != null) {
      return match.group(0);
    }

    final aadhaarWithoutSpacesRegex = RegExp(r'\b(?<!\d)\d{12}(?!\d)\b');
    match = aadhaarWithoutSpacesRegex.firstMatch(text.replaceAll(' ', ''));
    if (match != null) {
      final num = match.group(0)!;
      return '${num.substring(0, 4)} ${num.substring(4, 8)} ${num.substring(8, 12)}';
    }

    return match?.group(0);
  }

  String? _extractDOB(String text) {
    final patterns = [
      RegExp(
        r'\b(0[1-9]|[12][0-9]|3[01])[\/\-\.](0[1-9]|1[0-2])[\/\-\.](19|20)\d{2}\b',
      ),
      RegExp(
        r'\b(0[1-9]|1[0-2])[\/\-\.](0[1-9]|[12][0-9]|3[01])[\/\-\.](19|20)\d{2}\b',
      ),
      RegExp(
        r'\b(19|20)\d{2}[\/\-\.](0[1-9]|1[0-2])[\/\-\.](0[1-9]|[12][0-9]|3[01])\b',
      ),
      RegExp(
        r'(DOB|Birth|Date of Birth)[:\s]*(\d{1,2}[\/\-\.]\d{1,2}[\/\-\.]\d{4})',
        caseSensitive: false,
      ),
    ];

    for (var pattern in patterns) {
      final matches = pattern.allMatches(text);
      for (var match in matches) {
        String dateStr = match.group(0)!;

        if (dateStr.toLowerCase().contains('dob') ||
            dateStr.toLowerCase().contains('birth')) {
          dateStr = match.group(2) ?? dateStr;
        }

        final DateTime? parsedDate = _parseDateString(dateStr);
        if (parsedDate != null && _isReasonableDate(parsedDate)) {
          return dateStr;
        }
      }
    }

    return null;
  }

  DateTime? _parseDateString(String dateStr) {
    try {
      if (dateStr.contains('/')) {
        final parts = dateStr.split('/');
        if (parts.length == 3) {
          final day = int.tryParse(parts[0]);
          final month = int.tryParse(parts[1]);
          final year = int.tryParse(parts[2]);
          if (day != null && month != null && year != null) {
            return DateTime(year, month, day);
          }
        }
      } else if (dateStr.contains('-')) {
        final parts = dateStr.split('-');
        if (parts.length == 3) {
          if (parts[0].length <= 2 && parts[2].length == 4) {
            final day = int.tryParse(parts[0]);
            final month = int.tryParse(parts[1]);
            final year = int.tryParse(parts[2]);
            if (day != null && month != null && year != null) {
              return DateTime(year, month, day);
            }
          } else if (parts[0].length == 4 && parts[2].length <= 2) {
            final year = int.tryParse(parts[0]);
            final month = int.tryParse(parts[1]);
            final day = int.tryParse(parts[2]);
            if (year != null && month != null && day != null) {
              return DateTime(year, month, day);
            }
          }
        }
      }

      return DateTime.tryParse(dateStr);
    } catch (e) {
      return null;
    }
  }

  bool _isReasonableDate(DateTime date) {
    final now = DateTime.now();
    final minDate = DateTime(1900, 1, 1);
    return date.isAfter(minDate) && date.isBefore(now);
  }

  Future<InputImage?> _convertCameraImage(CameraImage image) async {
    try {
      final format = InputImageFormatValue.fromRawValue(image.format.raw);
      if (format == null) return null;

      Uint8List bytes;
      InputImageFormat finalFormat;

      if (Platform.isAndroid) {
        if (format == InputImageFormat.yuv420 ||
            image.format.group == ImageFormatGroup.yuv420) {
          bytes = _yuv420ToNV21(image);
          finalFormat = InputImageFormat.nv21;
        } else {
          return null;
        }
      } else if (Platform.isIOS) {
        if (format == InputImageFormat.bgra8888) {
          bytes = image.planes[0].bytes;
          finalFormat = InputImageFormat.bgra8888;
        } else {
          return null;
        }
      } else {
        return null;
      }

      InputImageRotation rotation = InputImageRotation.rotation0deg;
      final cameras = await availableCameras();
      if (Platform.isAndroid && cameras.isNotEmpty) {
        final camera = cameras[0];
        switch (camera.sensorOrientation) {
          case 90:
            rotation = InputImageRotation.rotation90deg;
            break;
          case 180:
            rotation = InputImageRotation.rotation180deg;
            break;
          case 270:
            rotation = InputImageRotation.rotation270deg;
            break;
          default:
            rotation = InputImageRotation.rotation0deg;
        }
      }

      return InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: rotation,
          format: finalFormat,
          bytesPerRow: image.planes[0].bytesPerRow,
        ),
      );
    } catch (e) {
      print('Error converting camera image: $e');
      return null;
    }
  }

  Uint8List _yuv420ToNV21(CameraImage image) {
    final int width = image.width;
    final int height = image.height;
    final int ySize = width * height;
    final int uvSize = width * height ~/ 2;

    final Uint8List nv21 = Uint8List(ySize + uvSize);

    // Copy Y plane
    final Plane yPlane = image.planes[0];
    final int yRowStride = yPlane.bytesPerRow;
    final int yPixelStride = yPlane.bytesPerPixel ?? 1;

    int yIndex = 0;
    for (int row = 0; row < height; row++) {
      int yOffset = row * yRowStride;
      for (int col = 0; col < width; col++) {
        nv21[yIndex++] = yPlane.bytes[yOffset];
        yOffset += yPixelStride;
      }
    }

    // Interleave U and V planes
    final Plane uPlane = image.planes[1];
    final Plane vPlane = image.planes[2];

    final int uvRowStride = uPlane.bytesPerRow;
    final int uvPixelStride = uPlane.bytesPerPixel ?? 1;
    final int uvWidth = width ~/ 2;
    final int uvHeight = height ~/ 2;

    int uvIndex = ySize;
    for (int row = 0; row < uvHeight; row++) {
      int uvOffset = row * uvRowStride;
      for (int col = 0; col < uvWidth; col++) {
        nv21[uvIndex++] = vPlane.bytes[uvOffset]; // V
        nv21[uvIndex++] = uPlane.bytes[uvOffset]; // U
        uvOffset += uvPixelStride;
      }
    }

    return nv21;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: widget.onClose ?? () => Navigator.pop(context),
        ),
        title: Text(
          'Scan ${widget.selectedIdProof ?? 'ID Card'}${widget.selectedIdProof?.toLowerCase() == 'driving licence' ? ' - ${_isScanningFront ? 'Front Side' : 'Back Side'}' : ''}',
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          // Camera Preview
          Expanded(
            child: Stack(
              children: [
                // Full screen Camera Preview
                if (_isCameraInitialized && _cameraController != null)
                  SizedBox.expand(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: _cameraController!.value.previewSize!.height,
                        height: _cameraController!.value.previewSize!.width,
                        child: CameraPreview(_cameraController!),
                      ),
                    ),
                  ),
                if (!_isCameraInitialized)
                  const Center(child: CircularProgressIndicator()),

                // Scan area overlay
                Center(
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.8,
                    height: 200,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.green, width: 3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          color: Colors.black54,
                          child: Text(
                            widget.selectedIdProof?.toLowerCase() ==
                                    'driving licence'
                                ? 'Align ${_isScanningFront ? 'FRONT' : 'BACK'} side within frame'
                                : 'Align ID card within this frame',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Extracted data preview
          Container(
            color: Colors.black87,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Extracted Information:',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildDataRow('Name', _extractedName),
                _buildDataRow('ID Number', _extractedIdNumber),
                _buildDataRow('Address', _extractedAddress),
                _buildDataRow('Date of Birth', _extractedDOB),
                const SizedBox(height: 16),

                // Side switching button for driving license
                if (widget.selectedIdProof?.toLowerCase() == 'driving licence')
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.blue,
                        side: const BorderSide(color: Colors.blue),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: _switchSide,
                      child: Text(
                        _isScanningFront
                            ? 'Switch to Back Side (Address)'
                            : 'Switch to Front Side',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                // Confirm button
                if ((_extractedName != null ||
                        _extractedIdNumber != null ||
                        _extractedAddress != null) &&
                    (widget.selectedIdProof?.toLowerCase() !=
                            'driving licence' ||
                        (!_isScanningFront && _extractedAddress != null)))
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: _confirmAndClose,
                      child: Text(
                        widget.selectedIdProof?.toLowerCase() ==
                                    'driving licence' &&
                                _isScanningFront
                            ? 'Continue to Back Side'
                            : 'Use This Information & Capture Image',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataRow(String label, String? value) {
    final hasValue = value != null && value.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            hasValue ? Icons.check_circle : Icons.radio_button_unchecked,
            color: hasValue ? Colors.green : Colors.grey,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value ?? 'Not detected',
                  style: TextStyle(
                    color: hasValue ? Colors.green : Colors.grey,
                    fontSize: 14,
                    fontWeight: hasValue ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
