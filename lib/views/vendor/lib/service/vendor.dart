import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:hms_backoffice/views/vendor/lib/model/vendor.dart';

Future<List<Vendor>> loadVendors() async {
  final String response = await rootBundle.loadString('assets/vendor.json');

  final data = jsonDecode(response);

  List vendorsJson = data["vendors"];

  return vendorsJson.map((e) => Vendor.fromJson(e)).toList();
}

String formatDateWithMonthName(String? dateString) {
  if (dateString == null || dateString.isEmpty) return '';

  final DateTime? date = DateTime.tryParse(dateString);
  if (date == null) return '';

  const monthNames = [
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec",
  ];

  String month = monthNames[date.month - 1];

  return "${date.day.toString().padLeft(2, '0')} $month ${date.year}";
}
