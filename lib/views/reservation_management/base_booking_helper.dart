
import 'package:intl/intl.dart';

class BookingFilterHelper {
  static List<dynamic> filterBookingsByType(
      List<dynamic> allBookings,
      int typeIndex, // 0: Reservation, 1: Check-In, 2: Check-Out
      ) {
    switch (typeIndex) {
      case 0:
        return allBookings.where((booking) {
          return booking.roomDetails.any((room) =>
          room.bookingStatus?.toString().toLowerCase() == 'reserved');
        }).toList();
      case 1:
        final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
        return allBookings.where((booking) {
          return booking.roomDetails.any((room) {
            final status = room.bookingStatus?.toString().toLowerCase() ?? '';
            final checkInDate = room.checkInDate != null
                ? DateFormat('yyyy-MM-dd').format(room.checkInDate!)
                : null;
            return status == 'checkedin' ||
                (status == 'reserved' && checkInDate == today);
          });
        }).toList();
      case 2:
        return allBookings.where((booking) {
          return booking.roomDetails.any((room) =>
          room.bookingStatus?.toString().toLowerCase() == 'checkedout');
        }).toList();
      default:
        return allBookings;
    }
  }

  static List<dynamic> applySearchFilter(
      List<dynamic> allBookings,
      String searchQuery,
      ) {
    if (searchQuery.isEmpty) return allBookings;
    return allBookings.where((booking) {
      final guestName = booking.primaryGuest?.name?.toLowerCase() ?? '';
      final bookingCode = booking.bookingCode?.toLowerCase() ?? '';
      return guestName.contains(searchQuery.toLowerCase()) ||
          bookingCode.contains(searchQuery.toLowerCase());
    }).toList();
  }
}
