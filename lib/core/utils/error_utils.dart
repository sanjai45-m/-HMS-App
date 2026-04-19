import 'dart:io';

class ErrorUtils {
  static String extractErrorMessage(dynamic error) {
    if (error is SocketException) {
      return 'No internet connection. Please check your network.';
    }

    if (error is FormatException) {
      return 'Unexpected server response. Please try again later.';
    }

    if (error.toString().toLowerCase().contains('timeout')) {
      return 'The request timed out. Please try again.';
    }

    if (error.toString().toLowerCase().contains('unauthorized') ||
        error.toString().contains('401')) {
      return 'You are not authorized. Please login again.';
    }

    return 'Something went wrong. Please try again.';
  }
}
