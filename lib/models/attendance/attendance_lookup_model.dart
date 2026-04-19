class AttendanceLookupResponse {
  final List<AttendanceLookup> attendanceLookUps;

  AttendanceLookupResponse({required this.attendanceLookUps});

  factory AttendanceLookupResponse.fromJson(Map<String, dynamic> json) {
    return AttendanceLookupResponse(
      attendanceLookUps: (json['attendanceLookUps'] as List)
          .map((e) => AttendanceLookup.fromJson(e))
          .toList(),
    );
  }
}

class AttendanceLookup {
  final int id;
  final String name;

  AttendanceLookup({required this.id, required this.name});

  factory AttendanceLookup.fromJson(Map<String, dynamic> json) {
    return AttendanceLookup(id: json['id'], name: json['name']);
  }

  // Helper method to get the short code for buttons
  String get shortCode {
    switch (name.toLowerCase()) {
      case 'present':
        return 'P';
      case 'absent':
        return 'A';
      case 'paid leave':
        return 'L';
      case 'half day':
        return 'H';
      case 'holiday':
        return 'HD';
      default:
        return name.substring(0, 1).toUpperCase();
    }
  }
}
