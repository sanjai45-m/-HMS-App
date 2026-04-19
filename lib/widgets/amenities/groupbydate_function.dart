import 'package:intl/intl.dart';

import '../../models/amenity/amenity_model.dart';
String _formatDate(String dateString) {
  try {
    final date = DateTime.parse(dateString);
    return DateFormat('dd MMM yyyy').format(date);
  } catch (e) {
    return 'Invalid date';
  }
}

Map<String, List<AmenityModel>> _groupByDate(List<AmenityModel> amenities) {
  Map<String, List<AmenityModel>> grouped = {};

  for (var amenity in amenities) {
    final dateKey = _formatDate(amenity.createdDate ?? '');

    if (!grouped.containsKey(dateKey)) {
      grouped[dateKey] = [];
    }
    grouped[dateKey]!.add(amenity);
  }
  final sortedKeys = grouped.keys.toList()
    ..sort((a, b) {
      final da = DateFormat('dd MMM yyyy').parse(a);
      final db = DateFormat('dd MMM yyyy').parse(b);
      return db.compareTo(da); // newest first
    });

  Map<String, List<AmenityModel>> sortedMap = {};
  for (var key in sortedKeys) {
    sortedMap[key] = grouped[key]!;
  }
  return sortedMap;
}
List<dynamic> buildGroupedList(List<AmenityModel> amenities) {
  final grouped = _groupByDate(amenities);

  List<dynamic> finalList = [];

  grouped.forEach((date, items) {
    finalList.add(date); // date header
    finalList.addAll(items); // amenity items
  });

  return finalList;
}
